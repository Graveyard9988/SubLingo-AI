import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:record/record.dart';
import 'package:flutter_soloud/flutter_soloud.dart' as sound;

Map<String, dynamic> setup(String language) => {
  'setup': {
    'model': 'models/gemini-4-live-translate',
    'inputAudioTranscription': {},
    'outputAudioTranscription': {},
    'generationConfig': {
      'responseModalities': ['AUDIO'],
      'translationConfig': {
        'targetLanguageCode': language,
        'echoTargetLanguage': false,
      },
    },
  },
};
String appendCaption(String old, String? chunk) {
  final text = old + (chunk ?? '');
  if (text.length <= 4000) return text;
  int start = text.length - 4000;
  if (text.codeUnitAt(start) & 0xfc00 == 0xdc00) start++;
  return text.substring(start);
}

class Live extends StatefulWidget {
  final List<String> keys;
  const Live(this.keys, {super.key});
  @override
  State<Live> createState() => _Live();
}

class _Live extends State<Live> with WidgetsBindingObserver {
  final mic = AudioRecorder();
  final audio = sound.SoLoud.instance;
  WebSocket? ws;
  StreamSubscription? input;
  Timer? timer;
  int keyIndex = 0, epoch = 0;
  bool disposed = false;
  bool active = false, speak = true, starting = false, closing = false;
  String target = 'fa', source = '', translation = '', status = 'آماده';
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached)
      end();
  }

  @override
  void dispose() {
    disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    end().whenComplete(mic.dispose);
    super.dispose();
  }

  void update() {
    if (!disposed && mounted) setState(() {});
  }

  Future<void>? shutdown;
  Future<void> end([String message = 'متوقف شد']) =>
      shutdown ??= closeSession(message).whenComplete(() {
        shutdown = null;
      });
  Future<void> closeSession(String message) async {
    closing = true;
    epoch++;
    active = false;
    timer?.cancel();
    final socket = ws;
    ws = null;
    if (socket != null) {
      unawaited(socket.close().then<void>((_) {}, onError: (_) {}));
    }
    status = message;
    update();
    try {
      await input?.cancel();
    } catch (_) {}
    input = null;
    try {
      await mic.stop();
    } catch (_) {}
    try {
      if (audio.isInitialized) audio.deinit();
    } catch (_) {}
    closing = false;
    update();
  }

  Future<void> begin() async {
    if (active || starting || closing) return;
    final run = ++epoch;
    bool current() => !disposed && mounted && epoch == run;
    starting = true;
    active = true;
    source = translation = '';
    status = 'در حال اتصال…';
    update();
    try {
      if (!await mic.hasPermission()) {
        if (current()) await end('اجازه میکروفون لازم است');
        return;
      }
      if (!current()) return;
      sound.AudioSource? sink;
      if (speak) {
        await audio.init();
        if (!current()) {
          audio.deinit();
          return;
        }
        sink = audio.setBufferStream(
          bufferingType: sound.BufferingType.released,
          maxBufferSizeDuration: Duration(seconds: 45),
          bufferingTimeNeeds: 0.2,
          sampleRate: 24000,
        );
      }
      final connection = WebSocket.connect(
        'wss://generativelanguage.googleapis.com/ws/google.ai.generativelanguage.v1beta.GenerativeService.BidiGenerateContent',
        headers: {'x-goog-api-key': widget.keys[keyIndex]},
      );
      final socket = await connection.timeout(
        Duration(seconds: 20),
        onTimeout: () {
          connection.then((lateSocket) {
            lateSocket.close();
          }, onError: (_) {});
          throw TimeoutException('Live connection');
        },
      );
      if (!current()) {
        socket.close();
        return;
      }
      ws = socket;
      socket.pingInterval = Duration(seconds: 20);
      socket.add(jsonEncode(setup(target)));
      timer = Timer(Duration(seconds: 20), () {
        if (current()) end('پاسخ راه‌اندازی دریافت نشد');
      });
      bool playing = false;
      await for (final frame in socket) {
        if (!current()) break;
        final packet = jsonDecode(
          frame is String ? frame : utf8.decode(frame as List<int>),
        );
        if (packet['error'] != null) throw FormatException();
        if (packet['setupComplete'] != null && input == null) {
          timer?.cancel();
          final stream = await mic.startStream(
            const RecordConfig(
              encoder: AudioEncoder.pcm16bits,
              sampleRate: 16000,
              numChannels: 1,
              echoCancel: true,
            ),
          );
          if (!current()) {
            await mic.stop();
            return;
          }
          input = stream.listen(
            (bytes) {
              if (current() && socket.readyState == WebSocket.open) {
                try {
                  socket.add(
                    jsonEncode({
                      'realtimeInput': {
                        'audio': {
                          'mimeType': 'audio/pcm;rate=16000',
                          'data': base64Encode(bytes),
                        },
                      },
                    }),
                  );
                } catch (_) {
                  end('اتصال قطع شد');
                }
              }
            },
            onError: (_) {
              if (current()) end('خطای میکروفون');
            },
            onDone: () {
              if (current()) end();
            },
          );
          status = 'میکروفون روشن است • در حال ترجمه';
          update();
        }
        final c = packet['serverContent'];
        if (c == null) continue;
        source = appendCaption(source, c['inputTranscription']?['text']);
        translation = appendCaption(
          translation,
          c['outputTranscription']?['text'],
        );
        if (c['turnComplete'] == true) {
          source = appendCaption(source, '\n');
          translation = appendCaption(translation, '\n');
        }
        if (sink != null) {
          for (final p in c['modelTurn']?['parts'] ?? []) {
            final data = p['inlineData']?['data'];
            if (data != null) {
              audio.addAudioDataStream(sink, base64Decode(data));
              if (!playing) {
                audio.play(sink);
                playing = true;
              }
            }
          }
        }
        update();
      }
      if (current())
        await end('ارتباط پایان یافت. دسترسی مدل و سهمیه را بررسی کنید.');
    } catch (_) {
      if (current())
        await end(
          'اتصال یا پخش ناموفق بود. کلید، اینترنت و مجوز میکروفون را بررسی کنید.',
        );
    } finally {
      starting = false;
      update();
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: Text('ترجمه زنده صوت')),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    Text(
                      'با شروع، صدای میکروفون برای ترجمه به Google فرستاده می‌شود و ممکن است هزینه داشته باشد. صدا و متن در تاریخچه ذخیره نمی‌شوند. از هدفون استفاده کنید.',
                    ),
                    DropdownButton<int>(
                      value: keyIndex,
                      isExpanded: true,
                      items: [
                        for (int i = 0; i < widget.keys.length; i++)
                          DropdownMenuItem(
                            value: i,
                            child: Text('کلید ' + (i + 1).toString()),
                          ),
                      ],
                      onChanged: active
                          ? null
                          : (v) {
                              keyIndex = v!;
                              update();
                            },
                    ),
                    DropdownButton<String>(
                      value: target,
                      isExpanded: true,
                      items: [
                        for (var e in {
                          'fa': 'فارسی',
                          'en': 'انگلیسی',
                          'ar': 'عربی',
                          'ru': 'روسی',
                          'uk': 'اوکراینی',
                          'de': 'آلمانی',
                          'tr': 'ترکی',
                          'fr': 'فرانسوی',
                          'es': 'اسپانیایی',
                        }.entries)
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                      ],
                      onChanged: active
                          ? null
                          : (v) {
                              target = v!;
                              update();
                            },
                    ),
                    SwitchListTile(
                      title: Text('پخش صدای ترجمه'),
                      value: speak,
                      onChanged: active
                          ? null
                          : (v) {
                              speak = v;
                              update();
                            },
                    ),
                    for (var entry in {
                      'گفتار': source,
                      'ترجمه': translation,
                    }.entries)
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(entry.key),
                              SizedBox(height: 8),
                              SizedBox(
                                height: 125,
                                child: SingleChildScrollView(
                                  reverse: true,
                                  child: SelectableText(
                                    entry.value,
                                    style: TextStyle(fontSize: 18),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Text(status),
              FilledButton.icon(
                onPressed: active
                    ? () => end()
                    : starting || closing
                    ? null
                    : begin,
                icon: Icon(active ? Icons.stop : Icons.mic),
                label: Text(active ? 'توقف' : 'شروع ترجمه'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
