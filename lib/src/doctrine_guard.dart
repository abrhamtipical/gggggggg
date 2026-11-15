import 'christ_intercession_guard.dart';
import 'mary_purity_guard.dart';

/// The Church's answer to a question, and the category to file it under.
typedef ChurchAnswer = ({String text, String category});

/// One entry point for every doctrine the AI must hold to, so each answer
/// path (chat, community Q&A, follow-ups, caches, bundled answers) checks
/// all of them. A new doctrine is added here, not at each call site.
///
///  * [ChristIntercessionGuard]: Christ is not an intercessor.
///  * [MaryPurityGuard]: St. Mary was conceived without ጥንተ አብሶ.
abstract final class DoctrineGuard {
  /// Every doctrinal rule, as XML for the prompts.
  static const String promptRules = '${ChristIntercessionGuard.promptRule}\n'
      '    ${MaryPurityGuard.promptRule}\n'
      '    $_selfCheck';

  /// Asks the model to check its own draft against the rules above before
  /// replying. The answer is still checked in code afterwards.
  static const String _selfCheck =
      '''<rule id="DOCTRINE_SELF_CHECK" priority="0" enforcement="absolute">
      Before you reply, read your draft sentence by sentence. If any sentence, in any language, says or implies that Jesus Christ intercedes, prays, pleads or begs before the Father now (including "የሚማልድ ሊቀ ካህን ነው", "ይማልዳል", "ይማልድልናል", "intercedes"), or that St. Mary had ጥንተ አብሶ, was cleansed of it or ever sinned, rewrite it before replying. When you mention Romans 8:34 or Hebrews 7:25, quote the verse's words in «» and explain them as His redemption; never state in your own words that He intercedes. If you are unsure, give only the Church's teaching in the rules above. Answers that break these rules are rejected and never shown.
    </rule>''';

  /// The Church's fixed answer when [question] asks one of the guarded
  /// questions, which is then answered without a model; otherwise null.
  /// [context] is the question a follow-up belongs to.
  static ChurchAnswer? fixedAnswerFor(String question, {String context = ''}) {
    if (ChristIntercessionGuard.isChristIntercessionQuestion(
      question,
      context: context,
    )) {
      return (
        text: ChristIntercessionGuard.answerFor(question),
        category: 'ምሥጢረ ሥጋዌ',
      );
    }
    if (MaryPurityGuard.isMaryPurityQuestion(question, context: context)) {
      return (text: MaryPurityGuard.answerFor(question), category: 'ነገረ ማርያም');
    }
    return null;
  }

  /// Whether [answer] contradicts a guarded doctrine.
  static bool contradicts(String answer, {String question = ''}) =>
      ChristIntercessionGuard.affirmsChristIntercedesNow(
        answer,
        question: question,
      ) ||
      MaryPurityGuard.saysMaryHadSin(answer, question: question);

  /// The Church's answer to show in place of [answer], which [contradicts]
  /// a doctrine: the answer for the doctrine it breaks.
  static String correctionFor(String answer, {String question = ''}) =>
      ChristIntercessionGuard.affirmsChristIntercedesNow(
        answer,
        question: question,
      )
          ? ChristIntercessionGuard.answerFor(question)
          : MaryPurityGuard.answerFor(question);

  /// The reference teaching for every doctrine [text] touches, for a prompt;
  /// empty when it touches none.
  static String referenceFor(String text) => [
        ChristIntercessionGuard.referenceFor(text),
        MaryPurityGuard.referenceFor(text),
      ].where((r) => r.isNotEmpty).join('\n  ');
}
