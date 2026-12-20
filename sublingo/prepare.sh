set -eu
flutter create --no-pub --project-name sublingo --org ai.sublingo --platforms android,windows ../generated
cp -R ../generated/android ../generated/windows .
sed -i 's/android:label="sublingo"/android:label="SubLingo AI"/; /<manifest /a\    <uses-permission android:name="android.permission.INTERNET" />' android/app/src/main/AndroidManifest.xml
sed -i 's/L"sublingo"/L"SubLingo AI"/' windows/runner/main.cpp
cp MainActivity.kt android/app/src/main/kotlin/ai/sublingo/sublingo/MainActivity.kt
sed -i '/<application$/i\    <uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>\n    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_DATA_SYNC"/>
/<activity$/i\        <service android:name=".TranslationService" android:exported="false" android:stopWithTask="true" android:foregroundServiceType="dataSync"/>
/<\/activity>/i\            <intent-filter><action android:name="android.intent.action.SEND"/><category android:name="android.intent.category.DEFAULT"/><data android:mimeType="text/*"/><data android:mimeType="application/x-subrip"/><data android:mimeType="application/octet-stream"/></intent-filter>' android/app/src/main/AndroidManifest.xml
sed -i '/<application$/a\        android:allowBackup="false"
 /<manifest /a\    <uses-permission android:name="android.permission.RECORD_AUDIO"/>' android/app/src/main/AndroidManifest.xml
