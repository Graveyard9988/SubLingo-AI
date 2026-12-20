import 'dart:convert';
import 'dart:io';
import 'subtitles.dart';

// Only read container headers and the first supported text track.
typedef Box = ({int id, int start, int end});
String extract(String path) {
  final f = File(path).openSync();
  final out = Doc('srt');
  try {
    int budget = 2000000, remaining = 16 * 1024 * 1024;
    int read(int pos, int count) {
      if (--budget < 0 || count < 1 || count > 8 || pos < 0)
        throw FormatException();
      f.setPositionSync(pos);
      var b = f.readSync(count);
      if (b.length != count) throw FormatException();
      return b.fold(0, (a, v) => (a << 8) | v);
    }

    String str(int pos, int count) {
      if (count < 0 || count > 65536) throw FormatException();
      f.setPositionSync(pos);
      final bytes = f.readSync(count);
      if (bytes.length != count) throw FormatException('Truncated text');
      return utf8.decode(bytes);
    }

    void add(int start, int end, String text) {
      if (text.trim().isEmpty) return;
      remaining -= text.length;
      if (remaining < 0 || out.parts.length >= 100000) throw FormatException();
      out.parts.add(Cue(start, end, text.trim()));
    }

    final mkv = read(0, 4) == 0x1a45dfa3;
    (int, int) vint(int p, bool id) {
      var n = read(p, 1);
      if (n == 0) throw FormatException();
      var len = 9 - n.bitLength;
      var value = read(p, len);
      return (id ? value : value ^ (1 << (7 * len)), len);
    }

    Iterable<Box> boxes(Box parent) sync* {
      for (int p = parent.start; p < parent.end;) {
        if (!mkv && parent.end - p < 8) throw FormatException('Truncated box');
        int start, end, id;
        if (mkv) {
          final (tag, h) = vint(p, true);
          final (size, k) = vint(p + h, false);
          id = tag;
          start = p + h + k;
          end = size == (1 << (7 * k)) - 1 ? parent.end : start + size;
        } else {
          var size = read(p, 4);
          id = read(p + 4, 4);
          start = p + (size == 1 ? 16 : 8);
          end = size == 0
              ? parent.end
              : p + (size == 1 ? read(p + 8, 8) : size);
        }
        if (end < start || end > parent.end) throw FormatException();
        yield (id: id, start: start, end: end);
        p = end;
      }
    }

    Box child(Box p, int id) => boxes(p).firstWhere((b) => b.id == id);
    int number(Box b) => read(b.start, b.end - b.start);
    final root = (id: 0, start: 0, end: f.lengthSync());
    if (mkv) {
      var seg = child(root, 0x18538067);
      var scale = 1000000, track = -1;
      for (var item in boxes(seg)) {
        if (item.id == 0x1549a966) {
          for (final x in boxes(item)) {
            if (x.id == 0x2ad7b1) scale = number(x);
          }
        } else if (item.id == 0x1654ae6b) {
          for (var entry in boxes(item).where((b) => b.id == 0xae)) {
            var codec = child(entry, 0x86);
            if (str(codec.start, codec.end - codec.start) == 'S_TEXT/UTF8') {
              track = number(child(entry, 0xd7));
              break;
            }
          }
        } else if (item.id == 0x1f43b675 && track > 0) {
          var base = 0;
          for (var block in boxes(item)) {
            if (block.id == 0xe7) {
              base = number(block);
              continue;
            }
            if (block.id != 0xa0 && block.id != 0xa3) continue;
            var b = block.id == 0xa0 ? child(block, 0xa1) : block;
            var (t, len) = vint(b.start, false);
            if (t != track) continue;
            var p = b.start + len, dt = read(b.start + len, 2).toSigned(16);
            var duration = 3000;
            if (block.id == 0xa0) {
              for (var x in boxes(block)) {
                if (x.id == 0x9b) duration = number(x) * scale ~/ 1000000;
              }
            }
            if (read(p + 2, 1) & 6 != 0) throw FormatException();
            var start = (base + dt) * scale ~/ 1000000;
            add(start, start + duration, str(p + 3, b.end - p - 3));
          }
        }
      }
    } else {
      for (final track in boxes(
        child(root, 0x6d6f6f76),
      ).where((b) => b.id == 0x7472616b)) {
        var media = child(track, 0x6d646961),
            table = child(child(media, 0x6d696e66), 0x7374626c);
        if (read(child(table, 0x73747364).start + 12, 4) != 0x74783367)
          continue;
        var md = child(media, 0x6d646864).start;
        var scale = read(md + (read(md, 1) == 1 ? 20 : 12), 4);
        var sizes = child(table, 0x7374737a).start,
            constant = read(sizes + 4, 4);
        var offset = boxes(
          table,
        ).firstWhere((b) => b.id == 0x7374636f || b.id == 0x636f3634);
        var step = offset.id == 0x7374636f ? 4 : 8;
        var chunks = child(table, 0x73747363).start,
            times = child(table, 0x73747473).start;
        int run = 0, time = 0, left = 0, delta = 0, index = 0, row = 0;
        for (int k = 0; k < read(offset.start + 4, 4); k++) {
          int pos = read(offset.start + 8 + k * step, step);
          if (run + 1 < read(chunks + 4, 4) &&
              read(chunks + 20 + run * 12, 4) == k + 1)
            run++;
          for (int j = 0; j < read(chunks + 12 + run * 12, 4); j++) {
            if (index >= read(sizes + 8, 4)) throw FormatException();
            if (left == 0) {
              left = read(times + 8 + row * 8, 4);
              delta = read(times + 12 + row * 8, 4);
              row++;
            }
            var size = constant == 0
                ? read(sizes + 12 + index * 4, 4)
                : constant;
            var length = read(pos, 2);
            if (length + 2 > size) throw FormatException();
            add(
              time * 1000 ~/ scale,
              (time + delta) * 1000 ~/ scale,
              str(pos + 2, length),
            );
            left--;
            index++;
            time += delta;
            pos += size;
          }
        }
        break;
      }
    }
    if (out.parts.isEmpty) throw FormatException('No supported text track');
    return out.export('srt');
  } finally {
    f.closeSync();
  }
}
