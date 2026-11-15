import 'package:tewahedo_ai/src/bible_link_normalizer.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every link the normalizer emits must be one Markdown will accept: a
/// `[title](bible://…)` whose target Dart can parse as a URI.
void expectAllLinksParse(String out) {
  final links = RegExp(r'\[[^\]\n]+\]\((bible://[^)]+)\)').allMatches(out);
  for (final m in links) {
    expect(() => Uri.parse(m.group(1)!), returnsNormally, reason: m.group(0));
  }
}

String enc(String s) => Uri.encodeComponent(s);

void main() {
  group('normalizeBibleLinks', () {
    test('joins a title and target split by a space (seen in production)', () {
      final out = normalizeBibleLinks('[ዘጸአት 17:11] (bible://ዘጸአት/17/11)።');
      expect(out, '[ዘጸአት 17:11](bible://${enc('ዘጸአት')}/17/11)።');
      expectAllLinksParse(out);
    });

    test('joins a title and target split by a line break', () {
      final out = normalizeBibleLinks('[ዮሐንስ 3:16]\n(bible://ዮሐንስ/3/16)');
      expect(out, '[ዮሐንስ 3:16](bible://${enc('ዮሐንስ')}/3/16)');
    });

    test('encodes a correct link with Amharic in the host position', () {
      final out = normalizeBibleLinks('[ዘሁልቍ 21:9](bible://ዘሁልቍ/21/9)');
      expect(out, '[ዘሁልቍ 21:9](bible://${enc('ዘሁልቍ')}/21/9)');
      expectAllLinksParse(out);
    });

    test('gives a titleless target in parentheses a title', () {
      final out = normalizeBibleLinks('ተጽፏል (bible://ቆላስይስ/2/14)።');
      expect(out, 'ተጽፏል [ቆላስይስ 2:14](bible://${enc('ቆላስይስ')}/2/14)።');
    });

    test('links a bare target', () {
      final out = normalizeBibleLinks('see bible://John/3/16 today');
      expect(out, 'see [John 3:16](bible://John/3/16) today');
    });

    test('restores a dropped //', () {
      final out = normalizeBibleLinks('[ዮሐንስ 3:16](bible:ዮሐንስ/3/16)');
      expect(out, '[ዮሐንስ 3:16](bible://${enc('ዮሐንስ')}/3/16)');
    });

    test('folds a verse colon into a slash', () {
      final out = normalizeBibleLinks('[መዝሙር 88:35](bible://መዝሙር/88:35)');
      expect(out, '[መዝሙር 88:35](bible://${enc('መዝሙር')}/88/35)');
    });

    test('keeps a multi-word book name intact', () {
      final out = normalizeBibleLinks('[1ኛ ቆሮንቶስ 13:4](bible://1ኛ ቆሮንቶስ/13/4)');
      expect(out, '[1ኛ ቆሮንቶስ 13:4](bible://${enc('1ኛ ቆሮንቶስ')}/13/4)');
      expectAllLinksParse(out);
    });

    test('separates a link glued to the word before it', () {
      final out = normalizeBibleLinks('ቃሉ[ዮሐንስ 1:1](bible://ዮሐንስ/1/1)');
      expect(out, 'ቃሉ [ዮሐንስ 1:1](bible://${enc('ዮሐንስ')}/1/1)');
    });

    test('is idempotent: running twice changes nothing more', () {
      const raw =
          '[ዘጸአት 17:11] (bible://ዘጸአት/17/11) and (bible://ቆላስይስ/2/14) and bible://John/3/16';
      final once = normalizeBibleLinks(raw);
      expect(normalizeBibleLinks(once), once);
      expectAllLinksParse(once);
    });

    test('leaves text without references untouched', () {
      const plain =
          'መስቀል ክርስቶስ የድኅነታችን መሠረት ነው። **bold** and [a link](https://x.com)';
      expect(normalizeBibleLinks(plain), plain);
    });

    test('the full answer from the bug report renders every reference', () {
      const answer = 'በሙሴ እጆች መዘርጋት [ዘጸአት 17:11] (bible://ዘጸአት/17/11)፣ '
          'የናስ እባብ [ዘሁልቍ 21:9](bible://ዘሁልቍ/21/9) በምሳሌ ታይቷል። '
          'በመስቀል ላይ ሽሮልናል [ቆላስይስ 2:14](bible://ቆላስይስ/2/14)።';
      final out = normalizeBibleLinks(answer);
      expect(RegExp(r'\]\(bible://').allMatches(out).length, 3);
      expect(out.contains(' (bible://'), isFalse);
      expectAllLinksParse(out);
    });
  });
}
