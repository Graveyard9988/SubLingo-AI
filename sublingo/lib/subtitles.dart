import 'dart:convert';
import 'dart:math';

String decode(List<int> b) {
  if (b.length >= 2 &&
      ((b[0] == 255 && b[1] == 254) || (b[0] == 254 && b[1] == 255))) {
    final le = b[0] == 255;
    if (b.length.isOdd) throw FormatException('UTF-16');
    return String.fromCharCodes([
      for (int i = 2; i < b.length; i += 2)
        le ? b[i] + 256 * b[i + 1] : b[i + 1] + 256 * b[i],
    ]);
  }
  return utf8.decode(b);
}

int ms(String s) {
  var a = s.replaceAll(',', '.').split(':');
  return (double.parse(a.removeLast()) * 1000).round() +
      int.parse(a.removeLast()) * 60000 +
      (a.isEmpty ? 0 : int.parse(a.last) * 3600000);
}

String stamp(int n, String f) {
  String two(int x) => x.toString().padLeft(2, '0');
  n = max(0, n);
  var h = two(n ~/ 3600000),
      m = two(n ~/ 60000 % 60),
      s = two(n ~/ 1000 % 60),
      frac = (n % 1000).toString().padLeft(3, '0');
  if (f == 'lrc') return '[' + two(n ~/ 60000) + ':$s.$frac]';
  if (['ass', 'ssa'].contains(f)) return '$h:$m:$s.' + frac.substring(0, 2);
  return '$h:$m:$s' + (f == 'srt' ? ',' : '.') + frac;
}

class Cue {
  int start, end;
  String source, answer = '', prefix, settings;
  Cue(
    this.start,
    this.end,
    this.source, {
    this.prefix = '',
    this.settings = '',
  });
  bool needsReview = false;
  bool get pending => answer.trim().isEmpty || needsReview;
  void edit(String value) {
    answer = value;
    needsReview = false;
  }

  String get shown => answer.trim().isEmpty ? source : answer;
  Map toJson() => {
    's': start,
    'e': end,
    'a': source,
    'b': answer,
    if (needsReview) 'review': true,
    'p': prefix,
    't': settings,
  };
  factory Cue.load(Map x) =>
      Cue(x['s'], x['e'], x['a'], prefix: x['p'], settings: x['t'])
        ..answer = x['b']
        ..needsReview = x['review'] == true;
}

class Doc {
  String format;
  List<Object> parts = [];
  Doc(this.format);
  List<Cue> get cues => parts.whereType<Cue>().toList();
  bool canSplit(Cue cue) {
    bool enough(String text) => RegExp(r'\S+\s+\S').hasMatch(text);
    return !cue.needsReview &&
        cue.end - cue.start >= 2 &&
        enough(cue.source) &&
        (cue.answer.trim().isEmpty || enough(cue.answer));
  }

  void split(Cue cue) {
    if (!canSplit(cue)) throw FormatException('Cannot split');
    (String, String) halves(String text) {
      if (text.trim().isEmpty) return ('', '');
      final tokens = RegExp(r'\S+').allMatches(text).toList();
      final cut = tokens[tokens.length ~/ 2].start;
      return (text.substring(0, cut).trimRight(), text.substring(cut));
    }

    final (a, b) = halves(cue.source);
    final (x, y) = halves(cue.answer);
    final mid = (cue.start + cue.end) ~/ 2;
    final second = Cue(
      mid,
      cue.end,
      b,
      prefix: format == 'vtt' ? '' : cue.prefix,
      settings: cue.settings,
    )..answer = y;
    parts.insert(parts.indexOf(cue) + 1, second);
    cue.source = a;
    cue.answer = x;
    cue.end = mid;
  }

  Map toJson() => {'format': format, 'parts': parts};
  factory Doc.load(Map x) =>
      Doc(x['format'])
        ..parts = [for (var p in x['parts']) p is String ? p : Cue.load(p)];
  factory Doc.parse(String input, String f) {
    final d = Doc(f), text = input.replaceAll(RegExp(r'\r\n?'), '\n').trim();
    if (f == 'srt' || f == 'vtt') {
      final re = RegExp(
        r'^((?:\d+:)?\d\d:\d\d[.,]\d{3})\s+-->\s+((?:\d+:)?\d\d:\d\d[.,]\d{3})(.*)$',
      );
      for (var b in text.split(RegExp(r'\n[ \t]*\n+'))) {
        var l = b.split('\n'), i = b.split('\n').indexWhere(re.hasMatch);
        if (f == 'vtt' &&
            RegExp(r'^(WEBVTT|NOTE|STYLE|REGION)\b').hasMatch(b)) {
          d.parts.add(b);
          continue;
        }
        if (i < 0 || i > 1 || i + 1 >= l.length)
          throw FormatException('Invalid cue');
        final m = re.firstMatch(l[i])!;
        d.parts.add(
          Cue(
            ms(m[1]!),
            ms(m[2]!),
            l.skip(i + 1).join('\n'),
            prefix: i == 1 ? l.first : '',
            settings: m[3]!,
          ),
        );
      }
    } else if (f == 'lrc') {
      final timed = <Cue>[];
      for (var l in text.split('\n')) {
        var matches = RegExp(r'\[(\d+:\d\d(?:\.\d+)?)\]').allMatches(l);
        if (matches.isEmpty) {
          d.parts.add(l);
          continue;
        }
        final lyric = l.substring(matches.last.end);
        for (var m in matches) {
          var n = ms(m[1]!);
          timed.add(Cue(n, n + 3000, lyric));
        }
      }
      timed.sort((a, b) => a.start.compareTo(b.start));
      int? next;
      for (int i = timed.length - 1; i >= 0; i--) {
        if (i + 1 < timed.length && timed[i + 1].start > timed[i].start)
          next = timed[i + 1].start;
        if (next != null) timed[i].end = next;
      }
      d.parts.addAll(timed);
    } else if (f == 'ass' || f == 'ssa') {
      for (var l in text.split('\n')) {
        if (!l.startsWith('Dialogue:')) {
          d.parts.add(l);
          continue;
        }
        var a = l.split(',');
        if (a.length < 10) throw FormatException('Dialogue');
        d.parts.add(
          Cue(
            ms(a[1]),
            ms(a[2]),
            a.skip(9).join(',').replaceAll(r'\N', '\n'),
            prefix: a.take(9).join(','),
          ),
        );
      }
    } else {
      throw FormatException(f);
    }
    if (d.cues.isEmpty) throw FormatException('Empty');
    return d;
  }
  String export(String f, {bool dual = false, int shift = 0, int width = 0}) {
    final same = f == format, block = f == 'srt' || f == 'vtt';
    var lines = <String>[];
    int index = 0;
    if (f == 'vtt' &&
        (!same ||
            parts.isEmpty ||
            !parts.first.toString().startsWith('WEBVTT')))
      lines.add('WEBVTT');
    if (!same && (f == 'ass' || f == 'ssa'))
      lines.add(
        '[Script Info]\nScriptType: ' +
            (f == 'ass' ? 'v4.00+' : 'v4.00') +
            '\n[Events]\nFormat: ' +
            (f == 'ass' ? 'Layer' : 'Marked') +
            ', Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text',
      );
    for (final p in parts) {
      if (p is! Cue) {
        if (same) lines.add(p.toString());
        continue;
      }
      if (f != 'lrc' && p.shown.trim().isEmpty) continue;
      index++;
      final start = max(0, p.start + shift);
      final duration = max(
        (f == 'ass' || f == 'ssa') ? 10 : 1,
        p.end - p.start,
      );
      var a = stamp(start, f),
          b = stamp(start + duration, f),
          v = p.shown
              .trim()
              .replaceAll(RegExp(r'\r\n?'), '\n')
              .replaceAll(RegExp(r'\n[ \t]*\n+'), '\n');
      if (width > 0)
        v = v
            .split('\n')
            .map((l) {
              var col = 0;
              return l
                  .split(' ')
                  .map((w) {
                    col += w.length + 1;
                    if (col > width + 1 && col > w.length + 1) {
                      col = w.length + 1;
                      return '\n$w';
                    }
                    return w;
                  })
                  .join(' ')
                  .replaceAll(' \n', '\n');
            })
            .join('\n');
      if (dual && p.answer.trim().isNotEmpty) v = p.source + '\n' + v;
      if (block) {
        var id = f == 'srt'
            ? '$index'
            : same
            ? p.prefix
            : '';
        lines.add(
          (id.isEmpty ? '' : '$id\n') +
              '$a --> $b' +
              (same ? p.settings : '') +
              '\n' +
              v,
        );
      } else if (f == 'lrc') {
        lines.add(a + v.replaceAll('\n', ' / '));
      } else {
        var fields = same
            ? p.prefix.split(',')
            : [
                'Dialogue: ' + (f == 'ass' ? '0' : 'Marked=0'),
                '',
                '',
                'Default',
                '',
                '0',
                '0',
                '0',
                '',
              ];
        fields[1] = a;
        fields[2] = b;
        lines.add(fields.join(',') + ',' + v.replaceAll('\n', r'\N'));
      }
    }
    return lines.join(block ? '\n\n' : '\n') + '\n';
  }
}

String polish(String text, String digits) {
  return text.splitMapJoin(
    RegExp(r'<[^>]+>|\{[^}]+\}'),
    onNonMatch: (s) {
      s = s
          .replaceAll('ي', 'ی')
          .replaceAll('ك', 'ک')
          .replaceAllMapped(
            RegExp(r'(^|\s)(ن?می) +(?=[آ-ی])'),
            (m) => m[0]!.trimRight() + '‌',
          );
      if (digits != 'اصلی')
        for (int i = 0; i < 10; i++) {
          var fa = '۰۱۲۳۴۵۶۷۸۹'[i];
          s = s.replaceAll(
            RegExp('[$i$fa' + '٠١٢٣٤٥٦٧٨٩'[i] + ']'),
            digits == 'فارسی' ? fa : '$i',
          );
        }
      return s;
    },
  );
}
