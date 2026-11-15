import 'package:tewahedo_ai/src/christ_intercession_guard.dart';
import 'package:tewahedo_ai/src/christ_intercession_teaching.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  bool affirms(String answer, {String question = ''}) =>
      ChristIntercessionGuard.affirmsChristIntercedesNow(
        answer,
        question: question,
      );

  group('affirmsChristIntercedesNow catches', () {
    test('the answer published in the community Q&A', () {
      const published = 'አዎን፤ መድኃኒታችን ኢየሱስ ክርስቶስ በዕለተ አርብ በመስቀል ላይ የፈጸመውን ቤዛነት '
          'መሠረት በማድረግ አሁንም በዕለተ ሐሙስ እና በእርገቱ ያሳየውን የዘላለም ክህነቱን ይዞ '
          'ለሰው ልጆች ሁሉ ይማልዳል [ዕብራውያን 7:25](bible://ዕብራውያን/7/25)። '
          'የኢትዮጵያ ኦርቶዶክስ ተዋሕዶ ቤተ ክርስቲያን አስተምህሮ እንደሚያስረዳው፣ ጌታችን '
          'በሥጋ ባሕርይ ከእግዚአብሔር አብ ጋር አንድ ሲሆን፣ በሰጠው የሰውነት ባሕርይ ደግሞ '
          'አባቱን እየለመነና እያማለደ ይኖራል [ሮሜ 8:34](bible://ሮሜ/8/34)።';
      expect(affirms(published, question: 'እየሱስ አሁንም አማላጅ ነዉን?'), isTrue);
      // Each sentence on its own, with no question to lean on.
      expect(affirms(published.split('። ').first), isTrue);
      expect(affirms(published.split('። ').last), isTrue);
    });

    test('the bundled answer that taught it', () {
      expect(
        affirms(
          'ኢየሱስ ክርስቶስ እንደ ሊቀ ካህንነቱ በአብ ቀኝ ሆኖ የማያቋርጥ ምልጃ ያደርጋል። '
          'ምልጃውም እርሱ ራሱ ባፈሰሰው ደም ላይ የተመሠረተ ነው። '
          'እርሱ በአምላክነቱና በሰውነቱ መካከለኛ ሆኖ ይማልዳል።',
        ),
        isTrue,
      );
    });

    test('Christ carried over as the subject of a later sentence', () {
      expect(
        affirms('ጌታችን ኢየሱስ ክርስቶስ ሊቀ ካህናችን ነው። እርሱ ዘወትር ስለ እኛ ይማልድልናል።'),
        isTrue,
      );
      expect(
        affirms('እርሱ በአብ ቀኝ ሆኖ ያማልደናል።', question: 'ኢየሱስ የት ነው ያለው?'),
        isTrue,
      );
    });

    test('variant spellings and forms', () {
      expect(affirms('ክርስቶስ አማላጃችን ነው።'), isTrue);
      expect(affirms('ኢየሱስ አማላጅ ነው።'), isTrue);
      expect(affirms('እየሱስ ክርስቶስ ዛሬም ስለ እኛ አብን ይለምናል።'), isTrue);
      expect(affirms('ኢየሱስ ክርስቶስ ስለ እኛ ሊያማልድ ዘወትር ሕያው ነው።'), isTrue);
      expect(affirms('መድሃኒታችን ስለ ኃጢአተኞች ያማልዳል።'), isTrue);
    });

    test('pleading put other ways', () {
      expect(affirms('ጌታችን ስለ እኛ ይለምንልናል።'), isTrue);
      expect(affirms('ኢየሱስ ስለ እኛ ይጸልይልናል።'), isTrue);
      expect(affirms('ኢየሱስ ስለ እኛ ምልጃ ያቀርባል።'), isTrue);
      expect(affirms('ኢየሱስ ስለ እኛ አብን ይማጸናል።'), isTrue);
      expect(affirms('ኢየሱስ በአብ ፊት ስለ እኛ ይቆማል።'), isTrue);
      expect(affirms('ጌታችን በአብ ቀኝ ሆኖ ይቆምልናል።'), isTrue);
    });

    test('the copied answer seen in the app', () {
      expect(
        affirms(
          'በመጽሐፍ ቅዱስ በ ሮሜ 8:34 ላይ የተገለጸው የክርስቶስ ምልጃ ከአባቱ ጋር ባለው '
          'የዘላለም አንድነትና በፈጸመው ቤዛነት ላይ የተመሠረተ ነው። ኢየሱስ ክርስቶስ '
          'መካከለኛ ሆኖ የሚማልደው የሰው ልጆችን ከኃጢአትና ከኩነኔ ለማዳን ነው። እርሱ '
          'ከሞት ተነሥቶ በአብ ቀኝ መቀመጡ ድል መንሣቱን ያሳያል። ይህ ምልጃ ፈጽሞ '
          'የማይቋረጥና ዘላለማዊ ነው። ከዚህም ጋር በ ዕብራውያን 7:25 እንደተገለጸው '
          'ሁልጊዜ በሕይወት ስለሚኖር የሚማልድ ሊቀ ካህን ነው።',
        ),
        isTrue,
      );
    });

    test('English', () {
      expect(
        affirms('Jesus Christ ever lives to make intercession for us.'),
        isTrue,
      );
      expect(
        affirms('Yes. Christ intercedes for us before the Father.'),
        isTrue,
      );
      expect(
        affirms('Christ is our High Priest. He pleads with the Father for us.'),
        isTrue,
      );
      expect(affirms('Christ mediates for us before the Father.'), isTrue);
      expect(
        affirms('Jesus is our advocate who speaks to the Father for us.'),
        isTrue,
      );
    });
  });

  group('affirmsChristIntercedesNow allows', () {
    test('the approved answers', () {
      expect(affirms(ChristIntercessionGuard.answerAmharic), isFalse);
      expect(affirms(ChristIntercessionGuard.answerEnglish), isFalse);
      expect(
        affirms(
          ChristIntercessionGuard.answerAmharic,
          question: 'ኢየሱስ አማላጅ ነው?',
        ),
        isFalse,
      );
    });

    test('denials and corrections of the error', () {
      expect(affirms('ኢየሱስ ክርስቶስ አማላጅ አይደለም፤ አሁንም አይማልድም።'), isFalse);
      expect(affirms('ጌታችን ዛሬም አብን እየለመነ ነው ማለት አይደለም።'), isFalse);
      expect(
        affirms(
          'ይህ ደግሞ ጌታችን አሁንም ድረስ አብን ስለ እኛ ምሕረት የሚለምን አማላጅ ነው '
          'የሚል የተሳሳተ ግንዛቤ እንዲፈጠር አድርጓል።',
        ),
        isFalse,
      );
      expect(affirms('ጌታችን ይማልዳል ብለን አናስተምርም።'), isFalse);
      expect(affirms('ኢየሱስ ክርስቶስ በምድር ሳለ ስለ ሰው ልጆች አማልዷል።'), isFalse);
      expect(
        affirms('Christ does not intercede now; He is the Judge.'),
        isFalse,
      );
    });

    test('intercession by St. Mary, angels and saints', () {
      expect(affirms('እመቤታችን ወደ ልጇ ወደ ኢየሱስ ክርስቶስ ታማልዳለች።'), isFalse);
      expect(
        affirms('ቅዱስ ሚካኤል በጌታችን በኢየሱስ ክርስቶስ ፊት ስለ ሰው ልጆች ይማልዳል።'),
        isFalse,
      );
      expect(
        affirms('ይህም የከበረ መልአክ ክብር ይግባውና በጌታችን ፊት ስለ ሰው ልጆች ይለምናል ይማልዳልም።'),
        isFalse,
      );
      expect(affirms('ቅዱሳን በክርስቶስ ስም ያማልዳሉ።'), isFalse);
      expect(affirms('ቅዱስ ሚካኤል ሊቀ መላእክት ነው። እርሱ ስለ እኛ ይማልዳል።'), isFalse);
      expect(
        affirms('St. Mary intercedes for us before her Son, Jesus Christ.'),
        isFalse,
      );
      expect(affirms('እመቤታችን ስለ እኛ ምልጃ ታቀርባለች።'), isFalse);
      expect(affirms('ቅዱሳን ስለ እኛ ጸሎት ያቀርባሉ።'), isFalse);
      expect(affirms('ቅዱስ ገብርኤል በእግዚአብሔር ፊት ይቆማል።'), isFalse);
      expect(
        affirms('Jesus taught us to ask the Father in His name.'),
        isFalse,
      );
    });

    test('a quoted verse being explained', () {
      expect(
        affirms('“ስለ እኛ የሚማልደው ክርስቶስ ኢየሱስ ነው” የሚለው ቃል ትርጉሙ የሚፈርደው ነው።'),
        isFalse,
      );
    });
  });

  group('isChristIntercessionQuestion', () {
    bool asks(String text, {String context = ''}) =>
        ChristIntercessionGuard.isChristIntercessionQuestion(
          text,
          context: context,
        );

    test('recognises the question however it is spelled', () {
      expect(asks('እየሱስ አሁንም አማላጅ ነዉን?'), isTrue);
      expect(asks('ኢየሱስ ክርስቶስ አማላጅ ነው?'), isTrue);
      expect(asks('ጌታችን ኢየሱስ ለማን ይማልዳል?'), isTrue);
      expect(asks('የኢየሱስ ክርስቶስ አማላጅነት?'), isTrue);
      expect(asks('ክርስቶስ ስለ እኛ ያማልዳል ወይ?'), isTrue);
      expect(asks('መጽሐፍ ቅዱስ ኢየሱስ ይማልዳል ይላል?'), isTrue);
      expect(asks('Does Jesus intercede for us?'), isTrue);
      expect(asks('Is Christ our intercessor?'), isTrue);
    });

    test('recognises the verses cited for it, Christ named or not', () {
      expect(asks('ዕብራውያን 7:25 ግን ይማልዳል ይላል?'), isTrue);
      expect(asks('እብራዊያን 7፡25 ሊያማልድ ዘወትር ሕያው ነው ይላል'), isTrue);
      expect(asks('ሮሜ 8፡34 የሚማልደው ይላል እኮ?'), isTrue);
      expect(asks('Hebrews 7:25 says He always lives to intercede'), isTrue);
      // Romans 8:26 is the Spirit, not Christ.
      expect(asks('ሮሜ 8፡26 መንፈስ ቅዱስ ይማልድልናል ይላል?'), isFalse);
    });

    test('follows a thread already on the question', () {
      expect(asks('ግን ይማልዳል ይላል እኮ?', context: 'ኢየሱስ አማላጅ ነው?'), isTrue);
      expect(asks('ግን ይማልዳል ይላል እኮ?'), isFalse);
    });

    test('leaves other questions to the model', () {
      expect(asks('ማርያም አማላጅ ናት?'), isFalse);
      expect(asks('ቅዱስ ሚካኤል በክርስቶስ ፊት ያማልዳል?'), isFalse);
      expect(asks('የክርስቶስ ምልጃ ከቅዱሳን ምልጃ በምን ይለያል?'), isFalse);
      expect(asks('ኢየሱስ ማን ነው?'), isFalse);
      expect(asks('ኢየሱስ ለምን ተሰቀለ?'), isFalse);
      expect(asks('Does the Holy Spirit intercede for us?'), isFalse);
    });
  });

  test('the answer to "is Jesus an intercessor?" begins with No', () {
    expect(ChristIntercessionGuard.answerAmharic, startsWith('**አይደለም።**'));
    expect(ChristIntercessionGuard.answerEnglish, startsWith('**No.**'));
  });

  test('answerFor answers in the question language', () {
    expect(
      ChristIntercessionGuard.answerFor('ኢየሱስ አማላጅ ነው?'),
      ChristIntercessionGuard.answerAmharic,
    );
    expect(
      ChristIntercessionGuard.answerFor('Is Jesus an intercessor?'),
      ChristIntercessionGuard.answerEnglish,
    );
  });

  group('referenceFor', () {
    String ref(String text) => ChristIntercessionGuard.referenceFor(text);

    test('gives the teaching for the verses people cite', () {
      expect(
        ref('ሮሜ 8፡34 ምን ማለት ነው?'),
        contains('ደግሞ ስለ እኛ የሚማልደው ክርስቶስ ኢየሱስ ነው'),
      );
      expect(ref('እብራዊያን 7፡25 ግን ሊያማልድ ይላል'), contains('ሁልጊዜ በሕይወት ይኖራልና'));
      expect(ref('ዕብ. 7:25'), isNotEmpty);
      expect(ref('1ኛ ዮሐ 2፡1 ጠበቃ አለን ይላል'), isNotEmpty);
      expect(
        ref('What does Hebrews 7:25 mean?'),
        contains('always lives to make intercession'),
      );
      expect(ref('Romans 8:34 says Christ intercedes'), isNotEmpty);
    });

    test('gives it when Christ and intercession meet', () {
      expect(ref('የክርስቶስ ምልጃ ከቅዱሳን ምልጃ በምን ይለያል?'), isNotEmpty);
    });

    test('stays out of unrelated questions', () {
      expect(ref('ኢየሱስ ማን ነው?'), isEmpty);
      expect(ref('ማርያም አማላጅ ናት?'), isEmpty);
      // John 2:1 is the wedding at Cana, not 1 John 2:1.
      expect(ref('ዮሐንስ 2፡1 ቃና ዘገሊላ'), isEmpty);
    });

    test('the Church teaching on the verse is not blocked', () {
      // Sentences from the andemta teaching the app follows: they explain
      // the verse's "intercedes" as His redemption.
      expect(
        affirms(
          'ክርስቶስ ስለ እኛ ያማልዳል ሲባል፣ በመስቀል ላይ የፈጸመውን የቤዛነት ሥራ፣ '
          'የተቀበለውን መከራና የፈሰሰውን ቅዱስ ደሙን ምክንያት በማድረግ ዘላለማዊ '
          'አስታራቂ ሆኖ መቆሙን ያመለክታል።',
        ),
        isFalse,
      );
      expect(
        affirms(
          'ስለዚህ «ይማልድልናል» ማለት የከፈለው ቤዛነት ለዘላለም ስለ እኛ ይቆማል፣ '
          'ያስታርቀናል ማለት ነው።',
        ),
        isFalse,
      );
      expect(affirms('ክርስቶስ ዛሬ በአብ ፊት ተንበርክኮ እንደ ታናሽ አይለምንም።'), isFalse);
      expect(
        affirms(
          'ሐዋርያው ቅዱስ ጳውሎስ በሮሜ 8፥34 ላይ «የሚኮንንስ ማን ነው? የሞተው፥ '
          'ይልቁንም ከሙታን የተነሣው፥ በእግዚአብሔር ቀኝ ያለው፥ ደግሞ ስለ እኛ '
          'የሚማልደው ክርስቶስ ኢየሱስ ነው» በማለት ያስተማረውን ኃይለ ቃል '
          'ቤተ ክርስቲያን በተዋሕዶ ምስጢር ትተረጉመዋለች።',
        ),
        isFalse,
      );
    });

    test('is never itself read as saying Christ intercedes', () {
      expect(affirms(ChristIntercessionTeaching.amharic), isFalse);
      expect(affirms(ChristIntercessionTeaching.english), isFalse);
    });
  });

  test('the approved answers fit the 1000-character answer limit', () {
    expect(ChristIntercessionGuard.answerAmharic.runes.length, lessThan(1000));
    expect(ChristIntercessionGuard.answerEnglish.runes.length, lessThan(1000));
  });
}
