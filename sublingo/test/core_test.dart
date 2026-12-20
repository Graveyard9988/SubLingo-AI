import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';
import 'package:sublingo/gemini.dart';
import 'package:sublingo/subtitles.dart';

void main() {
  const srt = '1\n00:00:01,000 --> 00:00:03,000\nHello\n';
  test('SRT and conversions', () {
    final d = Doc.parse(srt, 'srt');
    expect(d.export('srt'), srt);
    for (final f in ['vtt', 'ass', 'ssa', 'lrc']) {
      final r = Doc.parse(d.export(f), f).cues.single;
      expect(r.start, 1000);
      expect(r.source, 'Hello');
    }
  });
  test('WebVTT metadata and restoration', () {
    const raw =
        'WEBVTT\n\nNOTE a\n\nSTYLE\n::cue {color:red}\n\nREGION\nid:a\n\nfoo\n00:00:01.000 --> 00:00:03.000 align:start\nHello\n';
    final d = Doc.parse(raw, 'vtt');
    d.cues.first.answer = 'سلام';
    expect(
      Doc.load(jsonDecode(jsonEncode(d))).export('vtt'),
      raw.replaceFirst('Hello', 'سلام'),
    );
    expect(
      d.export('srt', dual: true, shift: 500),
      contains('01,500 --> 00:00:03,500\nHello\nسلام'),
    );
  });
  test(
    'Persian formatting',
    () => expect(polish('مي كنم 12 <c.1>', 'فارسی'), 'می‌کنم ۱۲ <c.1>'),
  );
  test('encoding', () => expect(decode([255, 254, 65, 0]), 'A'));
  test(
    'bad file rejected',
    () => expect(() => Doc.parse('x', 'srt'), throwsFormatException),
  );
  test('rotate key and count usage', () async {
    var i = 0;
    final g = Gemini(
      ['a', 'b'],
      transport: MockClient((r) async {
        expect(r.url.query, '');
        if (i++ == 0) return Response('', 429);
        expect(r.headers['x-goog-api-key'], 'b');
        return Response.bytes(
          utf8.encode(
            jsonEncode({
              'candidates': [
                {
                  'content': {
                    'parts': [
                      {'text': '{"1":"سلام"}'},
                    ],
                  },
                },
              ],
              'usageMetadata': {
                'promptTokenCount': 10,
                'candidatesTokenCount': 3,
              },
            }),
          ),
          200,
        );
      }),
    );
    expect(await g.call('test', '', {'1': 'hello'}, ''), {'1': 'سلام'});
    expect(g.input + g.output, 13);
  });
  test('missing ID must not corrupt timeline', () async {
    final g = Gemini(
      ['a'],
      transport: MockClient(
        (r) async => Response(
          '{"candidates":[{"content":{"parts":[{"text":"{}"}]}}]}',
          200,
        ),
      ),
    );
    await expectLater(
      g.call('test', '', {'1': 'hello'}, ''),
      throwsFormatException,
    );
  });
}
