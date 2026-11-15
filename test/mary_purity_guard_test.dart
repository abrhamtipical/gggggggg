import 'package:tewahedo_ai/src/doctrine_guard.dart';
import 'package:tewahedo_ai/src/mary_purity_guard.dart';
import 'package:tewahedo_ai/src/mary_purity_teaching.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  bool hadSin(String answer, {String question = ''}) =>
      MaryPurityGuard.saysMaryHadSin(answer, question: question);

  group('saysMaryHadSin catches', () {
    test('original sin, in Amharic', () {
      expect(hadSin('እመቤታችን እንደ ሰው ሁሉ ጥንተ አብሶ ነበረባት።'), isTrue);
      expect(hadSin('ማርያም ጥንተ አብሶ አለባት።'), isTrue);
      expect(hadSin('ድንግል ማርያም ከአዳም ጥንተ አብሶ ወርሳለች።'), isTrue);
      expect(
        hadSin('አዎን፤ ጥንተ አብሶ ደርሶባታል።', question: 'ማርያም ጥንተ አብሶ አለባት?'),
        isTrue,
      );
    });

    test('cleansing at the Annunciation', () {
      expect(hadSin('እመቤታችን በብሥራት ጊዜ መንፈስ ቅዱስ ከጥንተ አብሶ አነጻት።'), isTrue);
      expect(hadSin('ማርያም በዕለተ ብሥራት ከጥንተ አብሶ ተነጻች።'), isTrue);
    });

    test('actual sin', () {
      expect(hadSin('ድንግል ማርያም ኃጢአት ሠርታለች።'), isTrue);
    });

    test('English', () {
      expect(hadSin('Mary inherited original sin like all of Adam.'), isTrue);
      expect(hadSin('Mary was born with original sin.'), isTrue);
      expect(
        hadSin('The Virgin was cleansed of original sin at the Annunciation.'),
        isTrue,
      );
      expect(hadSin('Mary needed to be saved from original sin.'), isTrue);
    });
  });

  group('saysMaryHadSin allows', () {
    test('the approved answers and the teaching', () {
      expect(hadSin(MaryPurityGuard.answerAmharic), isFalse);
      expect(hadSin(MaryPurityGuard.answerEnglish), isFalse);
      expect(hadSin(MaryPurityTeaching.amharic), isFalse);
      expect(hadSin(MaryPurityTeaching.english), isFalse);
    });

    test('the Church teaching it was built from', () {
      expect(
        hadSin(
          'እመቤታችን የተፀነሰችው በሕጋዊ ሩካቤ ቢሆንም፣ ያ ያደረባት መለኮታዊ ጸጋ ከጥንተ '
          'አብሶ ረካሴ ጠብቋታል እንጂ ጥንተ አብሶ አልደረሰባትም።',
        ),
        isFalse,
      );
      expect(
        hadSin(
          'በዕለተ ብሥራት መንፈስ ቅዱስ ያደረገው «ከጥንተ አብሶ ማንጻት» ሳይሆን፣ '
          'መለኮትን ለመሸከም የሚያስችል ረቂቅ ኃይልና ጸጋን ማሳደር ነው።',
        ),
        isFalse,
      );
      expect(
        hadSin('እመቤታችን ያለ ጥንተ አብሶ ተፀንሳለች፤ የአዳም የኃጢአት መርገም አላገኛትም።'),
        isFalse,
      );
    });

    test('sentences about Adam, Eve or all of us', () {
      expect(hadSin('ሔዋን ኃጢአት ሠርታለች፤ እመቤታችን ግን ንጽሕት ናት።'), isFalse);
      expect(
        hadSin('All of us inherited original sin, but Mary was kept from it.'),
        isFalse,
      );
      expect(hadSin('Mary was not born with original sin.'), isFalse);
    });
  });

  group('isMaryPurityQuestion', () {
    bool asks(String text, {String context = ''}) =>
        MaryPurityGuard.isMaryPurityQuestion(text, context: context);

    test('recognises the question', () {
      expect(asks('ማርያም ጥንተ አብሶ አለባት?'), isTrue);
      expect(asks('እመቤታችን ያለ ጥንተ አብሶ ተፀንሳለች?'), isTrue);
      expect(asks('ድንግል ማርያም ኃጢአት ሠርታ ታውቃለች?'), isTrue);
      expect(asks('Was Mary immaculately conceived?'), isTrue);
      expect(asks('Did Mary have original sin?'), isTrue);
      expect(
        asks('ግን ጥንተ አብሶ አለባት ይላሉ?', context: 'ማርያም ጥንተ አብሶ አለባት?'),
        isTrue,
      );
    });

    test('leaves other questions to the model', () {
      expect(asks('ማርያም ስለ ኃጢአተኞች ታማልዳለች?'), isFalse);
      expect(asks('ማርያምን መሳደብ ነውር ነው?'), isFalse);
      expect(asks('እመቤታችን ማን ናት?'), isFalse);
      expect(asks('ጥንተ አብሶ ምንድን ነው?'), isFalse);
    });
  });

  test('referenceFor gives the teaching for the question and its verses', () {
    expect(
      MaryPurityGuard.referenceFor('ማርያም ጥንተ አብሶ አለባት?'),
      contains('ዕንቈ ባሕርይ'),
    );
    expect(
      MaryPurityGuard.referenceFor('ማርያም ሉቃስ 1:47 ላይ መድኃኒቴ ብላለች'),
      isNotEmpty,
    );
    expect(MaryPurityGuard.referenceFor('እመቤታችን ማን ናት?'), isEmpty);
  });

  test('the approved answers fit the 1000-character answer limit', () {
    expect(MaryPurityGuard.answerAmharic.runes.length, lessThan(1000));
    expect(MaryPurityGuard.answerEnglish.runes.length, lessThan(1000));
  });

  group('DoctrineGuard', () {
    test('routes each question to its own answer', () {
      final christ = DoctrineGuard.fixedAnswerFor('ኢየሱስ አማላጅ ነው?');
      expect(christ?.text, startsWith('**አይደለም።**'));
      expect(christ?.category, 'ምሥጢረ ሥጋዌ');
      final mary = DoctrineGuard.fixedAnswerFor('ማርያም ጥንተ አብሶ አለባት?');
      expect(mary?.text, MaryPurityGuard.answerAmharic);
      expect(mary?.category, 'ነገረ ማርያም');
      expect(DoctrineGuard.fixedAnswerFor('ጾም ስንት ነው?'), isNull);
    });

    test('corrects with the answer for the doctrine broken', () {
      const wrong = 'ማርያም ጥንተ አብሶ ነበረባት።';
      expect(DoctrineGuard.contradicts(wrong), isTrue);
      expect(
        DoctrineGuard.correctionFor(wrong, question: 'ማርያም?'),
        MaryPurityGuard.answerAmharic,
      );
    });

    test('sends both rules with every prompt', () {
      expect(DoctrineGuard.promptRules, contains('CHRIST_DOES_NOT_PLEAD'));
      expect(DoctrineGuard.promptRules, contains('MARY_CONCEIVED_WITHOUT'));
    });
  });
}
