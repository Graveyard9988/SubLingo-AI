package ai.sublingo.sublingo

import android.app.*
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private lateinit var bridge: MethodChannel
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        bridge = MethodChannel(engine.dartExecutor.binaryMessenger, "sublingo/files")
        bridge.setMethodCallHandler { call, result ->
            when (call.method) {
                "open" -> { receive(intent); result.success(null) }
                "start" -> {
                    val service = Intent(this, TranslationService::class.java)
                    try {
                        if (Build.VERSION.SDK_INT >= 26) startForegroundService(service)
                        else startService(service)
                        result.success(null)
                    } catch (e: Exception) { result.error("service", "Foreground unavailable", null) }
                }
                "stop" -> { stopService(Intent(this,TranslationService::class.java)); result.success(null) }
                else -> result.notImplemented()
            }
        }
    }
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        receive(intent)
    }
    @Suppress("DEPRECATION")
    private fun receive(data: Intent?) {
        if (data?.action != Intent.ACTION_SEND) return
        val uri = data.getParcelableExtra<Uri>(Intent.EXTRA_STREAM) ?: return
        if (uri.scheme != "content") return
        Thread {
            try {
                val name = contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use {
                    if (it.moveToFirst()) it.getString(0) else null
                } ?: "shared.srt"
                val bytes = contentResolver.openInputStream(uri)?.use { input ->
                    val out = java.io.ByteArrayOutputStream()
                    val buffer = ByteArray(8192)
                    while (true) {
                        val count = input.read(buffer)
                        if (count < 0) break
                        require(out.size() + count <= 16 * 1024 * 1024)
                        out.write(buffer,0,count)
                    }
                    out.toByteArray()
                } ?: return@Thread
                runOnUiThread { bridge.invokeMethod("shared", listOf(name, bytes)) }
            } catch (e: Exception) { runOnUiThread { bridge.invokeMethod("invalid", null) } }
        }.start()
    }
}
class TranslationService : Service() {
    override fun onBind(intent: Intent?) = null
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val channel = "translation"
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel(channel,"Translation", NotificationManager.IMPORTANCE_LOW))
            Notification.Builder(this,channel)
        } else Notification.Builder(this)
        startForeground(17,builder.setSmallIcon(android.R.drawable.stat_sys_download)
            .setContentTitle("SubLingo AI").setContentText("در حال ترجمه زیرنویس").setOngoing(true).build())
        return START_NOT_STICKY
    }
}
