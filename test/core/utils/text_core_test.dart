import 'package:flutter_test/flutter_test.dart';
import 'package:listenleaf/core/utils/line_splitter.dart';
import 'package:listenleaf/core/utils/result.dart';
import 'package:listenleaf/core/utils/script_detector.dart';

void main() {
  group('Result and AppFailure', () {
    test('Ok returns value in when and isOk is true', () {
      const Result<int> r = Ok(42);
      expect(r.isOk, isTrue);
      expect(r.isErr, isFalse);
      final out = r.when(ok: (v) => v * 2, err: (_) => -1);
      expect(out, 84);
    });

    test('Err returns failure in when and isErr is true', () {
      const Result<int> r = Err(VoiceMissing('gu-IN'));
      expect(r.isOk, isFalse);
      expect(r.isErr, isTrue);
      final out = r.when(
        ok: (_) => 'ok',
        err: (f) => f is VoiceMissing ? f.langCode : 'other',
      );
      expect(out, 'gu-IN');
    });

    test('PermissionDenied carries permanentlyDenied flag', () {
      const f = PermissionDenied(permanentlyDenied: true);
      expect(f.permanentlyDenied, isTrue);
    });
  });

  group('ScriptDetector', () {
    test('detects English from Latin text', () {
      expect(ScriptDetector.detect('Reading books is calm.'), PageLanguage.en);
    });

    test('detects Hindi from Devanagari text', () {
      expect(ScriptDetector.detect('यह एक अच्छी किताब है।'), PageLanguage.hi);
    });

    test('detects Gujarati from Gujarati text', () {
      expect(ScriptDetector.detect('આ એક સારું પુસ્તક છે.'), PageLanguage.gu);
    });

    test('detects majority script in mixed text', () {
      expect(
        ScriptDetector.detect('Chapter 1: यह एक नया अध्याय है और इसमें कई बातें हैं।'),
        PageLanguage.hi,
      );
      expect(
        ScriptDetector.detect('Note: આ પાનું વાંચો અને સમજો.'),
        PageLanguage.gu,
      );
    });

    test('defaults to English on empty or punctuation-only text', () {
      expect(ScriptDetector.detect(''), PageLanguage.en);
      expect(ScriptDetector.detect('12345 !@#'), PageLanguage.en);
    });

    test('isReliableMlKitResult rejects short, noisy, and replacement-heavy text', () {
      expect(ScriptDetector.isReliableMlKitResult('abc'), isFalse);
      expect(ScriptDetector.isReliableMlKitResult('\uFFFD\uFFFD\uFFFD\uFFFD ab'), isFalse);
      expect(ScriptDetector.isReliableMlKitResult('a1#2@3\$4%5^6&7*8b'), isFalse);
      expect(ScriptDetector.isReliableMlKitResult('Hello world'), isTrue);
      expect(ScriptDetector.isReliableMlKitResult('नमस्ते दुनिया'), isTrue);
    });
  });

  group('LineSplitter.splitFromText', () {
    test('returns empty list for empty and whitespace input', () {
      expect(LineSplitter.splitFromText(''), isEmpty);
      expect(LineSplitter.splitFromText('   \n\n  \t '), isEmpty);
    });

    test('drops blank lines and collapses extra whitespace', () {
      final lines = LineSplitter.splitFromText('First   line\n\n\nSecond\tline');
      expect(lines.map((e) => e.text).toList(), ['First line', 'Second line']);
      expect(lines.map((e) => e.index).toList(), [0, 1]);
    });

    test('merges simple hyphenated word break across lines', () {
      final lines = LineSplitter.splitFromText('This is inter-\nnational news.');
      expect(lines.map((e) => e.text).toList(), ['This is international', 'news.']);
    });

    test('merges single-word hyphenated break cleanly', () {
      final lines = LineSplitter.splitFromText('extra-\nordinary');
      expect(lines.map((e) => e.text).toList(), ['extraordinary']);
    });

    test('does not merge spaced dash', () {
      final lines = LineSplitter.splitFromText('Part one -\nPart two');
      expect(lines.map((e) => e.text).toList(), ['Part one -', 'Part two']);
    });

    test('splits English sentences on . ? ! ;', () {
      final lines = LineSplitter.splitFromText(
        'First sentence. Is this second? Yes! Fourth; fifth.',
      );
      expect(lines.map((e) => e.text).toList(), [
        'First sentence.',
        'Is this second?',
        'Yes!',
        'Fourth;',
        'fifth.',
      ]);
    });

    test('splits Hindi sentences on Devanagari danda and double danda', () {
      final lines = LineSplitter.splitFromText(
        'पहला वाक्य पूरा हुआ। दूसरा वाक्य यहाँ है॥ तीसरा भी।',
      );
      expect(lines.map((e) => e.text).toList(), [
        'पहला वाक्य पूरा हुआ।',
        'दूसरा वाक्य यहाँ है॥',
        'तीसरा भी।',
      ]);
    });

    test('splits Gujarati sentences on punctuation', () {
      final lines = LineSplitter.splitFromText(
        'પહેલું વાક્ય પૂરું થયું. શું આ બીજું છે? હા!',
      );
      expect(lines.map((e) => e.text).toList(), [
        'પહેલું વાક્ય પૂરું થયું.',
        'શું આ બીજું છે?',
        'હા!',
      ]);
    });

    test('wraps very long unpunctuated lines at word boundaries', () {
      final longText = List.filled(40, 'reading').join(' ');
      final lines = LineSplitter.splitFromText(longText);
      expect(lines.length, greaterThan(1));
      for (final line in lines) {
        expect(line.text.length, lessThanOrEqualTo(LineSplitter.maxLineLength));
      }
      expect(lines.map((e) => e.text).join(' '), longText);
    });
  });

  group('LineSplitter.splitFromBlocks', () {
    test('returns empty list for empty blocks', () {
      expect(LineSplitter.splitFromBlocks(const []), isEmpty);
    });

    test('orders blocks top-to-bottom and lines within blocks', () {
      final lines = LineSplitter.splitFromBlocks([
        const OcrBlockInput(
          top: 200,
          left: 20,
          lines: [
            OcrLineInput(text: 'Bottom second', top: 230),
            OcrLineInput(text: 'Bottom first', top: 205),
          ],
        ),
        const OcrBlockInput(
          top: 40,
          left: 20,
          lines: [
            OcrLineInput(text: 'Top line', top: 45),
          ],
        ),
      ]);

      expect(
        lines.map((e) => e.text).toList(),
        ['Top line', 'Bottom first', 'Bottom second'],
      );
    });

    test('orders side-by-side blocks left-to-right when tops are close', () {
      final lines = LineSplitter.splitFromBlocks([
        const OcrBlockInput(
          top: 52,
          left: 300,
          lines: [OcrLineInput(text: 'Right column', top: 52, left: 300)],
        ),
        const OcrBlockInput(
          top: 50,
          left: 20,
          lines: [OcrLineInput(text: 'Left column', top: 50, left: 20)],
        ),
      ]);

      expect(lines.map((e) => e.text).toList(), ['Left column', 'Right column']);
    });

    test('merges hyphen breaks across OCR block lines', () {
      final lines = LineSplitter.splitFromBlocks([
        const OcrBlockInput(
          top: 10,
          lines: [
            OcrLineInput(text: 'beau-', top: 10),
            OcrLineInput(text: 'tiful day.', top: 30),
          ],
        ),
      ]);

      expect(lines.map((e) => e.text).toList(), ['beautiful', 'day.']);
    });
  });
}
