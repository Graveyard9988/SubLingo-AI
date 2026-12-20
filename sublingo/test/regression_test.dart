import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';
import 'package:sublingo/gemini.dart';
import 'package:sublingo/subtitles.dart';
import 'package:sublingo/live.dart';

void main() {
  const sample = '1\n00:00:01,000 --> 00:00:03,000\nHello world\n';
  test('review draft survives restart and manual acceptance', () {
    final d = Doc.parse(sample, 'srt');
    d.cues.single
      ..answer = 'سلام'
      ..needsReview = true;
    final c = Doc.load(jsonDecode(jsonEncode(d))).cues.single;
    expect(c.pending, isTrue);
    expect(c.shown, 'سلام');
    c.edit('تغییر');
    expect(c.pending, isFalse);
  });
  test('old projects require no migration', () {
    final d = Doc.parse(sample, 'srt');
    d.cues.single.edit('سلام');
    expect(Doc.load(jsonDecode(jsonEncode(d))).cues.single.pending, isFalse);
  });
  test('negative shift preserves duration', () {
    expect(
      Doc.parse(sample, 'srt').export('srt', shift: -5000),
      contains('00:00:00,000 --> 00:00:02,000'),
    );
  });
  test('bilingual split preserves both halves and continuous timing', () {
    final d = Doc.parse(sample, 'srt');
    d.cues.single.edit('سلام دنیا');
    d.split(d.cues.single);
    expect(d.cues.map((c) => c.answer), ['سلام', 'دنیا']);
    expect(d.cues.first.end, d.cues.last.start);
    expect(d.cues.last.end, 3000);
  });
  test('unsplittable translations stay intact', () {
    final d = Doc.parse(sample, 'srt');
    d.cues.single.edit('سلام');
    expect(() => d.split(d.cues.single), throwsFormatException);
    expect(d.cues.single.answer, 'سلام');
  });
  test('repeated LRC timestamps are expanded chronologically', () {
    final d = Doc.parse('[00:01.00][00:09.00]A\n[00:04.00]B', 'lrc');
    expect(d.cues.map((c) => c.start), [1000, 4000, 9000]);
    expect(d.cues[1].end, 9000);
  });
  test('whitespace and empty lines cannot terminate a cue', () {
    final d = Doc.parse(sample, 'srt');
    d.cues.single.edit('first\n\nsecond');
    expect(
      Doc.parse(d.export('srt'), 'srt').cues.single.source,
      'first\nsecond',
    );
  });
  test('caption limit does not split a surrogate pair', () {
    final text = appendCaption('😀', 'a' * 3999);
    expect(text, 'a' * 3999);
  });
  test('invalid model response falls back without losing cue IDs', () async {
    final requests = <String>[];
    final g = Gemini(
      ['test'],
      transport: MockClient((r) async {
        requests.add(r.url.path);
        final t = requests.length == 1 ? '{}' : '{"1":"OK"}';
        return Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {'text': t},
                  ],
                },
              },
            ],
          }),
          200,
        );
      }),
    );
    expect(await g.call('primary', 'backup', {'1': 'Hi'}, ''), {'1': 'OK'});
    expect(requests.last, endsWith('backup:generateContent'));
    expect(requests.length, 2);
  });
  test('pagination loop stops', () async {
    final g = Gemini(
      ['test'],
      transport: MockClient(
        (r) async => Response('{"models":[],"nextPageToken":"same"}', 200),
      ),
    );
    await expectLater(g.models('test'), throwsFormatException);
  });
  test('invalid temperature rejected before network', () async {
    final g = Gemini(
      ['test'],
      transport: MockClient(
        (r) async => throw StateError('unexpected network'),
      ),
    );
    await expectLater(
      g.call('primary', '', {'1': 'Hi'}, '', temp: double.nan),
      throwsFormatException,
    );
  });
}
