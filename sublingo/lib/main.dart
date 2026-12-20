import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'extract.dart';
import 'live.dart';
import 'vault.dart';
import 'package:flutter/services.dart';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:path_provider/path_provider.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:crypto/crypto.dart';

import 'subtitles.dart';
import 'gemini.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: Studio(),
    ),
  );
}

class Studio extends StatefulWidget {
  @override
  State<Studio> createState() => _Studio();
}

const formats = ['srt', 'vtt', 'ass', 'ssa', 'lrc'];

class _Studio extends State<Studio> {
  final values = <String, TextEditingController>{};
  TextEditingController field(String label, [String value = '']) =>
      values.putIfAbsent(label, () => TextEditingController(text: value));
  String val(String l) => field(l).text.trim();
  final vault = KeyVault();
  final keys = <String>[],
      models = <String>{'gemini-4-neon', 'gemini-4-carbon', 'gemini-helium'};
  final selected = <int>{}, undo = <String>[], redo = <String>[];
  late Directory dir;
  Doc doc = Doc('srt');
  List<Cue> rows = [];
  String id = '',
      name = '',
      style = 'سینمایی',
      digits = 'اصلی',
      out = 'srt',
      status = 'یک فایل زیرنویس باز کنید';
  bool busy = false, stop = false, dual = false, ready = false;
  int revision = 0;
  Player? player;
  VideoController? video;
  Future<void> pending = Future.value();
  @override
  void initState() {
    super.initState();
    field('مدل', 'gemini-4-neon');
    init();
  }

  static const bridge = MethodChannel('sublingo/files');
  Future<void> init() async {
    dir = await (await getApplicationSupportDirectory()).create(
      recursive: true,
    );
    try {
      await vault.restore();
      keys.addAll(vault.saved);
    } catch (_) {
      status = 'دسترسی به مخزن کلید ممکن نشد. فقط کلید موقت فعال است.';
    }
    if (!mounted) return;
    setState(() => ready = true);
    if (Platform.isAndroid) {
      bridge.setMethodCallHandler((call) async {
        if (call.method == 'shared' && !busy) {
          await guard(() => open(call.arguments[0], call.arguments[1]));
        } else {
          refresh(
            busy
                ? 'در حال پردازش، بعداً دوباره ارسال کنید'
                : 'خواندن فایل ممکن نشد',
          );
        }
      });
      await bridge.invokeMethod('open');
    }
  }

  @override
  void dispose() {
    stop = true;
    if (Platform.isAndroid) {
      bridge.setMethodCallHandler(null);
      bridge.invokeMethod('stop');
    }
    player?.dispose();
    for (final c in values.values) {
      c.dispose();
    }
    super.dispose();
  }

  void refresh([String? msg]) {
    if (mounted)
      setState(() {
        if (msg != null) status = msg;
      });
  }

  Future<void> guard(Future<void> Function() task) async {
    if (busy) return;
    busy = true;
    stop = false;
    refresh();
    try {
      await task();
    } catch (e) {
      refresh(
        stop
            ? 'متوقف شد'
            : e is HttpException
            ? e.message
            : e is FormatException
            ? 'قالب، کدگذاری یا پاسخ نامعتبر'
            : 'خطا در خواندن، ذخیره یا اتصال',
      );
    } finally {
      busy = false;
      refresh();
    }
  }

  File file(String key) => File(dir.path + '/$key.json');
  Future<void> save() {
    if (id.isEmpty) return Future.value();
    final f = file(id), data = jsonEncode({'name': name, 'doc': doc});
    pending = pending.then((_) async {
      final tmp = File(f.path + '.tmp');
      await tmp.writeAsString(data, flush: true);
      await tmp.rename(f.path);
    });
    final writing = pending;
    pending = writing.catchError((_) {});
    return writing;
  }

  void load(Doc d) {
    doc = d;
    rows = d.cues;
    selected.clear();
    revision++;
  }

  Future<void> open(String title, List<int> bytes) async {
    await pending;
    final ext = title.split('.').last.toLowerCase();
    final key = sha256.convert([...utf8.encode(ext), ...bytes]).toString();
    final f = file(key);
    final d = await f.exists()
        ? Doc.load(jsonDecode(await f.readAsString())['doc'])
        : Doc.parse(decode(bytes), ext);
    id = key;
    name = title;
    out = d.format;
    load(d);
    undo.clear();
    redo.clear();
    field('جست‌وجو').clear();
    await save();
    refresh(title);
  }

  Future<void> history() async {
    await pending;
    final files =
        dir
            .listSync()
            .whereType<File>()
            .where((f) => RegExp(r'[0-9a-f]{64}\.json$').hasMatch(f.path))
            .toList()
          ..sort(
            (a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()),
          );
    final labels = <File, String>{};
    for (final item in files) {
      try {
        final data = jsonDecode(await item.readAsString());
        if (data['name'] is String && Doc.load(data['doc']).cues.isNotEmpty)
          labels[item] = data['name'];
      } catch (_) {
        continue;
      }
    }
    if (!mounted) return;
    if (labels.isEmpty) {
      refresh('پروژه قابل خواندن پیدا نشد');
      return;
    }
    final f = await showDialog<File>(
      context: context,
      builder: (c) => SimpleDialog(
        title: Text('پروژه‌های ذخیره‌شده'),
        children: [
          for (var f in labels.keys)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(c, f),
              child: Text(labels[f]!),
            ),
        ],
      ),
    );
    if (f == null) return;
    var data = jsonDecode(await f.readAsString());
    load(Doc.load(data['doc']));
    id = f.uri.pathSegments.last.split('.').first;
    name = data['name'];
    out = doc.format;
    undo.clear();
    redo.clear();
    field('جست‌وجو').clear();
    refresh(name);
  }

  void checkpoint() {
    undo.add(jsonEncode(doc));
    if (undo.length > 25) undo.removeAt(0);
    redo.clear();
  }

  void change(void Function() action) {
    checkpoint();
    action();
    rows = doc.cues;
    revision++;
    save().catchError((_) => refresh('ذخیره نشد'));
    refresh();
  }

  void restore(List<String> from, List<String> to) {
    if (from.isEmpty) return;
    to.add(jsonEncode(doc));
    load(Doc.load(jsonDecode(from.removeLast())));
    save().catchError((_) => refresh('ذخیره نشد'));
    refresh();
  }

  Future<void> pick(bool folder) async {
    if (folder) {
      if (keys.isEmpty) {
        refresh('ابتدا کلید را اضافه کنید');
        return;
      }
      final path = await FilePicker.platform.getDirectoryPath();
      if (path == null) return;
      int count = 0, skipped = 0;
      await for (final f in Directory(path).list(followLinks: false)) {
        if (f is! File) continue;
        if (stop) break;
        if (!formats.contains(f.path.split('.').last.toLowerCase())) continue;
        try {
          await open(f.uri.pathSegments.last, await f.readAsBytes());
        } on FormatException {
          skipped++;
          continue;
        }
        await translate();
        if (!stop) count++;
      }
      if (!stop) refresh('پروژه‌ها: $count • فایل نامعتبر: $skipped');
    } else {
      var f = (await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: formats,
        withData: true,
      ))?.files.single;
      if (f != null) await open(f.name, f.bytes!);
    }
  }

  Future<void> export() async {
    if (rows.isEmpty) {
      refresh('ابتدا یک زیرنویس باز کنید');
      return;
    }
    final data = utf8.encode(
      doc.export(
        out,
        dual: dual,
        shift: int.tryParse(val('تأخیر ms')) ?? 0,
        width: int.tryParse(val('طول خط')) ?? 0,
      ),
    );
    var path = await FilePicker.platform.saveFile(
      fileName: name.replaceFirst(RegExp(r'\.[^.]+$'), '') + '.fa.$out',
      bytes: Platform.isWindows ? null : data,
    );
    if (path == null) return;
    if (Platform.isWindows) {
      final f = File(path);
      if (await f.exists()) {
        refresh('برای حفظ فایل قبلی نام دیگری انتخاب کنید');
        return;
      }
      await f.create(exclusive: true);
      await f.writeAsBytes(data, flush: true);
    }
    refresh('خروجی ذخیره شد');
  }

  double cost(int a, int b) =>
      (a * (double.tryParse(val('ورودی')) ?? 0) +
          b * (double.tryParse(val('خروجی')) ?? 0)) /
      1000000;
  Future<void> translate() async {
    if (keys.isEmpty) {
      refresh('ابتدا کلید را آزمایش و اضافه کنید');
      stop = true;
      return;
    }
    final reviewer = val('بازبین');
    final temperature = double.tryParse(val('Temperature'));
    if (val('مدل').isEmpty) {
      refresh('مدل ترجمه را انتخاب کنید');
      stop = true;
      return;
    }
    if (val('Temperature').isNotEmpty &&
        (temperature == null ||
            !temperature.isFinite ||
            temperature < 0 ||
            temperature > 2)) {
      refresh('Temperature باید بین صفر و دو باشد');
      stop = true;
      return;
    }
    final todo = [
      for (int i = 0; i < rows.length; i++)
        if ((selected.isEmpty ? rows[i].pending : selected.contains(i)) &&
            rows[i].source.trim().isNotEmpty)
          i,
    ];
    if (todo.isEmpty) {
      refresh('همه خطوط ترجمه شده‌اند');
      return;
    }
    if (reviewer.isEmpty &&
        todo.any((i) => rows[i].needsReview && !selected.contains(i))) {
      refresh('برای ادامهٔ پیش‌نویس، مدل بازبین را وارد کنید');
      stop = true;
      return;
    }
    final api = Gemini(keys);
    final clock = Stopwatch()..start();
    if (todo.isNotEmpty) checkpoint();
    if (Platform.isAndroid) {
      try {
        await bridge.invokeMethod('start');
      } on PlatformException {
        refresh('ترجمه فقط در پیش‌زمینه');
      }
    }
    try {
      for (int i = 0; i < todo.length && !stop; i += 16) {
        var batch = todo.skip(i).take(16);
        final src = {for (final j in batch) '$j': rows[j].source};
        final prompt =
            'Style: $style. Keep these names unchanged: ' +
            val('نام‌های ثابت') +
            '. ' +
            val('دستور دلخواه');
        refresh('ترجمه $i / ' + todo.length.toString());
        final fresh = {
          for (final j in batch)
            if (!rows[j].needsReview ||
                selected.contains(j) ||
                reviewer.isEmpty)
              '$j': rows[j].source,
        };
        final result = {for (final j in batch) '$j': rows[j].answer};
        if (fresh.isNotEmpty) {
          result.addAll(
            await api.call(
              val('مدل'),
              val('جایگزین'),
              fresh,
              prompt,
              temp: temperature,
              stopped: () => stop,
            ),
          );
          if (reviewer.isNotEmpty) {
            for (final j in batch) {
              rows[j].answer = result['$j']!;
              rows[j].needsReview = true;
              selected.remove(j);
            }
            revision++;
            await save();
            refresh('پیش‌نویس ذخیره شد');
          }
        }
        if (reviewer.isNotEmpty) {
          if (stop) break;
          result.addAll(
            await api.call(
              reviewer,
              val('جایگزین'),
              src,
              prompt,
              draft: result,
              stopped: () => stop,
            ),
          );
        }
        for (final j in batch) {
          rows[j].edit(polish(result['$j']!, digits));
          selected.remove(j);
        }
        revision++;
        await save();
        final done = i + batch.length,
            secs = max(1, clock.elapsedMilliseconds) / 1000,
            eta = ((todo.length - done) * secs / done).ceil();
        refresh(
          '$done / ' +
              todo.length.toString() +
              ' • ' +
              api.used +
              ' • ' +
              (done / secs).toStringAsFixed(1) +
              ' خط/ثانیه • $eta ثانیه • ' +
              (api.input + api.output).toString() +
              ' توکن' +
              (val('ورودی').isEmpty
                  ? ''
                  : ' • ≈ \$' + cost(api.input, api.output).toStringAsFixed(5)),
        );
      }
      if (stop) refresh('متوقف شد');
    } finally {
      api.client.close();
      if (Platform.isAndroid) {
        try {
          await bridge.invokeMethod('stop');
        } on PlatformException {
          refresh('توقف سرویس ناموفق بود');
        }
      }
    }
  }

  Future<void> manageKey(String k, {bool remove = false}) async {
    final stored = vault.saved.contains(k);
    if (remove && stored) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text('حذف کلید از دستگاه؟'),
          content: Text(
            'کلید از برنامه و حافظه امن این دستگاه حذف می‌شود. کلید نزد گوگل همچنان معتبر است.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text('انصراف'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text('حذف'),
            ),
          ],
        ),
      );
      if (yes != true) return;
    }
    if (stored || !remove) {
      try {
        await vault.persist(k, !remove && !stored);
      } catch (_) {
        refresh('تغییر حافظه امن انجام نشد');
        return;
      }
    }
    if (remove) {
      keys.remove(k);
      if (val('API Key') == k) field('API Key').clear();
    }
    refresh(
      remove
          ? 'کلید حذف شد'
          : stored
          ? 'ذخیره حذف شد. کلید تا پایان این نشست فعال است.'
          : 'کلید روی این دستگاه ذخیره شد',
    );
  }

  Future<void> showLive() async {
    if (keys.isEmpty) {
      refresh('ابتدا در بخش Gemini یک کلید اضافه کنید');
      return;
    }
    await player?.pause();
    if (mounted)
      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => Live(List.unmodifiable(keys))));
  }

  Future<void> addKey() async {
    final k = val('API Key');
    if (k.isEmpty) return;
    final g = Gemini([k]);
    try {
      final list = await g.models(k);
      if (!mounted) return;
      if (!keys.contains(k)) keys.add(k);
      field('API Key').clear();
      models.addAll(list);
      refresh('تعداد مدل‌های سازگار با تولید محتوا: ' + list.length.toString());
    } finally {
      g.client.close();
    }
  }

  Future<void> extractMovie() async {
    final f = (await FilePicker.platform.pickFiles(
      type: FileType.video,
    ))?.files.single;
    if (f == null || f.path == null) return;
    final path = f.path!;
    refresh('استخراج اولین زیرنویس متنی');
    final data = await Isolate.run(() => extract(path));
    if (!stop) await open(f.name + '.srt', utf8.encode(data));
  }

  Future<void> movie() async {
    final path = (await FilePicker.platform.pickFiles(
      type: FileType.video,
    ))?.files.single.path;
    if (path == null) return;
    player ??= Player();
    video ??= VideoController(player!);
    await player!.open(Media(path));
    refresh();
  }

  Widget input(String l, {bool secret = false, double w = 175}) => SizedBox(
    width: w,
    child: TextField(
      controller: field(l),
      obscureText: secret,
      autocorrect: !secret,
      enableSuggestions: !secret,
      enableIMEPersonalizedLearning: !secret,
      enabled: !busy,
      onChanged: (_) => refresh(),
      decoration: InputDecoration(
        labelText: l,
        border: OutlineInputBorder(),
        isDense: true,
      ),
    ),
  );
  Widget button(String label, VoidCallback action) => OutlinedButton(
    onPressed: busy || !ready ? null : action,
    child: Text(label),
  );
  Widget menu(
    String value,
    Iterable<String> items,
    void Function(String) update,
  ) => DropdownButton<String>(
    value: value,
    items: [for (var x in items) DropdownMenuItem(value: x, child: Text(x))],
    onChanged: busy
        ? null
        : (x) {
            update(x!);
            refresh();
          },
  );
  Widget group(List<Widget> children) => Wrap(
    spacing: 8,
    runSpacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );
  @override
  Widget build(BuildContext context) {
    final done = rows.where((r) => !r.pending).length;
    final estimate =
        rows.fold<int>(0, (n, r) => n + (r.pending ? r.source.length : 0)) ~/ 3;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text('SubLingo AI'),
          actions: [
            IconButton(
              tooltip: 'ترجمه زنده صوت',
              icon: Icon(Icons.mic),
              onPressed: busy || !ready ? null : () => guard(showLive),
            ),
            button('تاریخچه', () => guard(history)),
            SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: DropTarget(
            onDragDone: (d) {
              if (d.files.isNotEmpty && ready)
                guard(() async {
                  var f = d.files.first;
                  await open(f.name, await f.readAsBytes());
                });
            },
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                children: [
                  group([
                    button('باز کردن', () => guard(() => pick(false))),
                    button('خروجی', () => guard(export)),
                    FilledButton(
                      onPressed: busy
                          ? () {
                              stop = true;
                              refresh('توقف پس از درخواست جاری');
                            }
                          : rows.isEmpty
                          ? null
                          : () => guard(translate),
                      child: Text(
                        busy
                            ? 'توقف'
                            : selected.isEmpty
                            ? 'ترجمه / ادامه'
                            : 'ترجمه انتخابی',
                      ),
                    ),
                  ]),
                  Text(status, maxLines: 2, overflow: TextOverflow.ellipsis),
                  if (rows.isNotEmpty)
                    LinearProgressIndicator(value: done / rows.length),
                  Expanded(
                    child: CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: Column(
                            children: [
                              ExpansionTile(
                                title: Text(
                                  'Gemini • ' +
                                      keys.length.toString() +
                                      ' کلید',
                                ),
                                initiallyExpanded: rows.isEmpty,
                                children: [
                                  group([
                                    Text(
                                      'کلیدها موقت‌اند مگر «ذخیره» را بزنید. متن برای Google ارسال می‌شود. سوابق روی دستگاه ذخیره می‌شوند.',
                                    ),
                                    input('API Key', secret: true),
                                    button(
                                      'بررسی و افزودن',
                                      () => guard(addKey),
                                    ),
                                    for (int i = 0; i < keys.length; i++)
                                      Wrap(
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Text(
                                            'کلید ' +
                                                (i + 1).toString() +
                                                (vault.saved.contains(keys[i])
                                                    ? ' • ذخیره‌شده'
                                                    : ' • موقت'),
                                          ),
                                          if (vault.available)
                                            button(
                                              vault.saved.contains(keys[i])
                                                  ? 'تبدیل به موقت'
                                                  : 'ذخیره',
                                              () => guard(
                                                () => manageKey(keys[i]),
                                              ),
                                            ),
                                          IconButton(
                                            tooltip: 'حذف کلید',
                                            icon: Icon(Icons.delete_outline),
                                            onPressed: busy
                                                ? null
                                                : () => guard(
                                                    () => manageKey(
                                                      keys[i],
                                                      remove: true,
                                                    ),
                                                  ),
                                          ),
                                        ],
                                      ),
                                    input('مدل'),
                                    PopupMenuButton<String>(
                                      enabled: !busy,
                                      onSelected: (s) {
                                        field('مدل').text = s;
                                        refresh();
                                      },
                                      itemBuilder: (_) => [
                                        for (var m in models)
                                          PopupMenuItem(
                                            value: m,
                                            child: Text(m),
                                          ),
                                      ],
                                      child: Text('فهرست مدل‌ها ▾'),
                                    ),
                                    input('بازبین'),
                                    input('جایگزین'),
                                    input('Temperature'),
                                    menu(style, [
                                      'سینمایی',
                                      'رسمی',
                                      'محاوره‌ای',
                                      'انیمه',
                                      'مستند',
                                    ], (v) => style = v),
                                    menu(digits, [
                                      'اصلی',
                                      'فارسی',
                                      'انگلیسی',
                                    ], (v) => digits = v),
                                    input('نام‌های ثابت'),
                                    input('دستور دلخواه'),
                                    Text('نرخ دلاری به ازای یک میلیون توکن'),
                                    input('ورودی'),
                                    input('خروجی'),
                                    if (val('ورودی').isNotEmpty)
                                      Text(
                                        'تخمین تقریبی متن بدون سربار پرامپت ≈ \$' +
                                            (cost(estimate, estimate * 2) *
                                                    (val('بازبین').isEmpty
                                                        ? 1
                                                        : 2))
                                                .toStringAsFixed(4),
                                      ),
                                    button(
                                      'ترجمه پوشه و ذخیره در تاریخچه',
                                      () => guard(() => pick(true)),
                                    ),
                                  ]),
                                ],
                              ),
                              ExpansionTile(
                                title: Text(
                                  'ویرایش و خروجی • $done / ' +
                                      rows.length.toString(),
                                ),
                                children: [
                                  group([
                                    menu(out, formats, (v) => out = v),
                                    FilterChip(
                                      label: Text('دوزبانه'),
                                      selected: dual,
                                      onSelected: (b) {
                                        dual = b;
                                        refresh();
                                      },
                                    ),
                                    input('تأخیر ms'),
                                    input('طول خط'),
                                    button('ویدئو', () => guard(movie)),
                                    button(
                                      'استخراج MKV / MP4',
                                      () => guard(extractMovie),
                                    ),
                                    button('واگرد', () => restore(undo, redo)),
                                    button(
                                      'بازانجام',
                                      () => restore(redo, undo),
                                    ),
                                    input('جست‌وجو'),
                                    input('جایگزینی'),
                                    button('جایگزینی همه', () {
                                      if (val('جست‌وجو').isNotEmpty)
                                        change(() {
                                          for (final r in rows) {
                                            r.answer = r.answer.replaceAll(
                                              val('جست‌وجو'),
                                              val('جایگزینی'),
                                            );
                                          }
                                        });
                                    }),
                                    button('ادغام دو خط', () {
                                      if (selected.length != 2) return;
                                      var a = selected.reduce(min),
                                          b = selected.reduce(max);
                                      if (b != a + 1) return;
                                      if (rows[a].pending || rows[b].pending) {
                                        if (rows[a].answer.isNotEmpty ||
                                            rows[b].answer.isNotEmpty) {
                                          refresh(
                                            'برای ادغام، ترجمه و بازبینی هر دو خط را کامل کنید',
                                          );
                                          return;
                                        }
                                      }
                                      change(() {
                                        var x = rows[a], y = rows[b];
                                        x.end = max(x.end, y.end);
                                        x.needsReview = false;
                                        x.source += '\n' + y.source;
                                        x.answer =
                                            x.answer.isEmpty || y.answer.isEmpty
                                            ? ''
                                            : x.answer + '\n' + y.answer;
                                        doc.parts.remove(y);
                                        selected.clear();
                                      });
                                    }),
                                    button('تقسیم از وسط', () {
                                      if (selected.length != 1) return;
                                      final r = rows[selected.first];
                                      if (!doc.canSplit(r)) {
                                        refresh(
                                          'برای تقسیم، متن و ترجمه باید قابل تفکیک و بازبینی کامل باشد',
                                        );
                                        return;
                                      }
                                      change(() {
                                        doc.split(r);
                                        selected.clear();
                                      });
                                    }),
                                  ]),
                                ],
                              ),
                              if (video != null)
                                SizedBox(
                                  height: 240,
                                  child: Stack(
                                    children: [
                                      Video(controller: video!),
                                      Positioned(
                                        left: 0,
                                        right: 0,
                                        bottom: 40,
                                        child: IgnorePointer(
                                          child: StreamBuilder<Duration>(
                                            stream: player!.stream.position,
                                            builder: (c, s) {
                                              var n =
                                                  (s.data?.inMilliseconds ??
                                                      0) -
                                                  (int.tryParse(
                                                        val('تأخیر ms'),
                                                      ) ??
                                                      0);
                                              return Text(
                                                rows
                                                    .where(
                                                      (r) =>
                                                          r.start <= n &&
                                                          r.end > n,
                                                    )
                                                    .map((r) => r.shown)
                                                    .join('\n'),
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  backgroundColor:
                                                      Colors.black87,
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              Text(name),
                            ],
                          ),
                        ),
                        SliverList.builder(
                          itemCount: rows.length,
                          itemBuilder: (c, i) {
                            final r = rows[i];
                            if (!r.source.contains(val('جست‌وجو')) &&
                                !r.answer.contains(val('جست‌وجو')))
                              return SizedBox.shrink();
                            return Card(
                              child: Column(
                                children: [
                                  CheckboxListTile(
                                    value: selected.contains(i),
                                    onChanged: busy
                                        ? null
                                        : (v) {
                                            if (v!)
                                              selected.add(i);
                                            else
                                              selected.remove(i);
                                            refresh();
                                          },
                                    title: Text(
                                      stamp(r.start, 'srt') +
                                          (i > 0 && rows[i - 1].end > r.start
                                              ? ' • هم‌پوشانی'
                                              : '') +
                                          (r.needsReview
                                              ? ' • در انتظار بازبینی'
                                              : r.pending
                                              ? ' • ترجمه نشده'
                                              : ''),
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.all(10),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            r.source,
                                            textDirection: TextDirection.ltr,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: TextFormField(
                                            key: ValueKey('$revision-$i'),
                                            initialValue: r.answer,
                                            enabled: !busy,
                                            maxLines: null,
                                            onChanged: (v) {
                                              checkpoint();
                                              r.edit(v);
                                              save().catchError(
                                                (_) => refresh('ذخیره نشد'),
                                              );
                                              refresh();
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
