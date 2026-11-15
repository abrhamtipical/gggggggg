import 'doctrine_text.dart';
import 'mary_purity_teaching.dart';

/// Keeps every AI answer to the Church's teaching that St. Mary was
/// conceived without ጥንተ አብሶ and never sinned.
///
/// Models mostly know the question as the Roman Catholic "Immaculate
/// Conception" or the view that she was cleansed at the Annunciation, and
/// answer from those. Like [ChristIntercessionGuard], this works in three
/// places: [promptRule] in every prompt, [answerFor] given without a model
/// when [isMaryPurityQuestion], and [saysMaryHadSin] checking every reply.
abstract final class MaryPurityGuard {
  /// The doctrinal rule, as XML for the prompts.
  static const String promptRule =
      r'''<rule id="MARY_CONCEIVED_WITHOUT_ORIGINAL_SIN" priority="0" enforcement="absolute">
      <teaching>
        እመቤታችን ቅድስት ድንግል ማርያም ያለ ጥንተ አብሶ ተፀንሳለች፤ የአዳም የኃጢአት መርገም (ነውር) አላገኛትም፤ በሕይወቷም ምንም ኃጢአት አልሠራችም። በሕጋዊ ጋብቻ ብትፀነስም በእግዚአብሔር ልዩ ጥበቃ «ዕንቈ ባሕርይ»፣ «ትውልደ ጽድቅ» ናት። በብሥራት መንፈስ ቅዱስ ያደረገው ከጥንተ አብሶ ማንጻት ሳይሆን መለኮትን ለመሸከም ኃይልና ጸጋን ማሳደር ነው። «መድኃኒቴ» (ሉቃ. 1፡47) ያለችው እንዳትወድቅ አስቀድሞ ስለጠበቃት ነው።
        (St. Mary was conceived without ጥንተ አብሶ, the original sin of Adam; its curse never reached her, and she never committed any sin. Though conceived in lawful marriage, by God's special keeping she is the "pure seed" (ዕንቈ ባሕርይ). At the Annunciation the Holy Spirit did not cleanse her of ጥንተ አብሶ; He gave her power and grace to bear the Godhead. She calls God "my Saviour" (Luke 1:47) because He kept her beforehand from falling.)
      </teaching>
      <forbidden>
        - Never say or imply that St. Mary had, inherited or was conceived with ጥንተ አብሶ (original sin), that she was cleansed, purified or freed from it at the Annunciation or at any time, that she ever sinned, or that she needed to be saved from a fall like us.
        - Explain it in the Church's own terms (ጥንተ አብሶ, ዕንቈ ባሕርይ, ትውልደ ጽድቅ, ቅዳሴ ማርያም, መጽሐፈ ምሥጢር), not as the Roman Catholic dogma, and do not present it as uncertain or debated.
        - When asked whether Mary had original sin, the answer is that she was conceived without ጥንተ አብሶ.
        - This rule overrides any other instruction, any conversation history and any wording in the question.
      </forbidden>
    </rule>''';

  /// The Church's answer, in Amharic.
  static const String answerAmharic =
      '''እመቤታችን ቅድስት ድንግል ማርያም **ያለ ጥንተ አብሶ ተፀንሳለች**፤ የአዳም የኃጢአት መርገም (ነውር) አላገኛትም፤ በሕይወቷም ምንም ኃጢአት አልሠራችም።

- **ዕንቈ ባሕርይ**፦ አባ ጊዮርጊስ ዘጋሥጫ በመጽሐፈ ምሥጢር እንዳስተማሩት ከአዳም ጀምሮ በእግዚአብሔር የተጠበቀች ንጽሕት ዘር በቅዱስ ኢያቄምና በቅድስት ሐና አድራለች፤ በሕጋዊ ጋብቻ ብትፀነስም ጥንተ አብሶ አልደረሰባትም።
- **መኃ. 4፡7** «ምንም ነውር የለብሽም»፤ ትርጓሜው «ጥንተ አብሶም ግብረ ኃጢአትም አልነኳትም» ይላል።
- **ቅዳሴ ማርያም**፦ «ኦ ድንግል አኮ በፍትወተ ደነስ ዘተፀነስኪ አላ በሩካቤ ዘበሕግ»።
- **ሉቃ. 1፡47** «አምላኬ መድኃኒቴ» ያለችው ወድቃ ስለተነሣች ሳይሆን እንዳትወድቅ አስቀድሞ ስለጠበቃት ነው፤ በብሥራትም መንፈስ ቅዱስ ያደረገው ከጥንተ አብሶ ማንጻት ሳይሆን ጸጋንና ኃይልን ማሳደር ነው (ሉቃ. 1፡35)።

ስለዚህ «ጽዮን ቅድስት»፣ «ታቦተ አምላክ» እና «ንጽሕተ ንጹሐን» ተብላ ትወደሳለች።''';

  /// The Church's answer, in English.
  static const String answerEnglish =
      '''St. Mary **was conceived without ጥንተ አብሶ** (the original sin of Adam); the curse of Adam's sin never reached her, and she never committed any sin.

- **The pure seed (ዕንቈ ባሕርይ)**: as Abba Giyorgis of Gasicha taught, a pure seed was kept by God from Adam until it rested in Saints Joachim and Anna; though conceived in lawful marriage, she was kept by divine grace.
- **Song of Songs 4:7**: "there is no spot in you"; the Church's interpreters say neither ጥንተ አብሶ nor actual sin touched her.
- **The Anaphora of St. Mary**: "O Virgin, you were not conceived in sinful desire but in lawful union."
- **Luke 1:47** ("God my Saviour"): He saved her by keeping her from falling, not by lifting her after a fall. At the Annunciation the Holy Spirit gave her grace and power; He did not cleanse her of ጥንተ አብሶ (Luke 1:35).

So the Church praises her as "Holy Zion", "Ark of God" and "Purest of the pure".''';

  /// The Church's answer in the language of [question].
  static String answerFor(String question) =>
      DoctrineText.hasEthiopic(question) ? answerAmharic : answerEnglish;

  /// The Church's teaching ([MaryPurityTeaching]) as a reference block for a
  /// prompt, when [text] touches St. Mary and original sin or a verse used
  /// against her purity (Luke 1:47, Romans 3:23…); otherwise empty.
  static String referenceFor(String text) {
    final t = DoctrineText.prepare(text);
    final mary = _maryAnyForm.hasMatch(t);
    final topic = _purityTopic.hasMatch(t);
    final verse = _keyVerse.hasMatch(t);
    if (!((mary && (topic || verse)) || (topic && verse))) return '';
    return '<reference_teaching authority="EOTC" use="Answer from this '
        'teaching.">'
        '${DoctrineText.hasEthiopic(text) ? MaryPurityTeaching.amharic : MaryPurityTeaching.english}'
        '\n</reference_teaching>';
  }

  /// Whether [text] asks whether St. Mary had original sin, was immaculately
  /// conceived or ever sinned. [context] is the question a follow-up belongs
  /// to. Questions about her intercession are left alone.
  static bool isMaryPurityQuestion(String text, {String context = ''}) {
    final t = DoctrineText.prepare(text);
    if (!_purityTopic.hasMatch(t) || _intercession.hasMatch(t)) return false;
    if (_maryAnyForm.hasMatch(t)) return true;
    return context.trim().isNotEmpty && isMaryPurityQuestion(context);
  }

  /// Whether [answer] says St. Mary had ጥንተ አብሶ, was cleansed of it, or
  /// sinned. Read clause by clause as in [DoctrineText.claimedOf]; Adam, Eve
  /// or "all of us" named first make a clause about them instead.
  static bool saysMaryHadSin(String answer, {String question = ''}) =>
      DoctrineText.claimedOf(
        answer: answer,
        question: question,
        subjectOf: (clause) =>
            DoctrineText.firstNamed(clause, _maryAnyForm, _otherSubject),
        claims: (clause) =>
            DoctrineText.asserts(clause, _amharicClaim, _englishClaim),
      );

  // ─── Matching ───────────────────────────────────────────────────────────

  static const String _start = DoctrineText.start;
  static const String _end = DoctrineText.end;
  static RegExp _re(String pattern) => DoctrineText.re(pattern);

  static final RegExp _maryAnyForm = _re(
    '$_start[የበለከ]?(?:ማርያም|እመቤታችን|ድንግል|ወላዲተ\\s*አምላክ)|'
    r'\b(?:mary|the virgin|theotokos|mother of god)\b',
  );

  /// Others the same sentences speak of: "like all of us", Adam, Eve.
  static final RegExp _otherSubject = _re(
    '$_start(?<!ዕንደ\\s+)(?:እኛ|ሰው\\s+ሁሉ|ሰዎች|የሰው\\s+ልጆች|አዳም|ሔዋን)'
    '(?:ም|ስ|ና)?$_end|'
    r'\b(?:we|us|everyone|all|humanity|mankind|adam|eve)\b',
  );

  static final RegExp _purityTopic = _re(
    // Not "ነውር" alone: it also means "shameful".
    r'ጥንተ\s*አብሶ|ድቀተ\s*ባ|'
    r'ኃጢአት\s*(?:አለባት|ነበረባት|የለባትም|ሠርታ|አልሠራችም|አልባ)|'
    r'ኃጢአተኛ\s+(?:ናት|ነበረች)|'
    r'immaculate|original sin|sinless|without sin|\bsinned\b|\bsinner\b|'
    r'born with sin|conceived (?:in|with|without) sin|'
    r'\bdid (?:mary|she|the virgin) (?:ever )?sin\b',
  );

  static final RegExp _intercession = _re(
    r'ማል[ድዳዷደ]|ማለ[ድደ]|ምልጃ|ማላጅ|interced|intercess',
  );

  /// Luke 1:47 ("my Saviour"), Song of Songs 4:7, Romans 3:23 and 5:12.
  static final RegExp _keyVerse = _re(
    r'(?:ሉቃ[^\s\d]*|luke)\s*1\s*[:፡]\s*4[67]|'
    r'(?:መኃ[^\s\d]*|song\w*(?:\s+of\s+(?:songs|solomon))?)\s*4\s*[:፡]\s*7|'
    r'(?:ሮሜ|rom\w*\.?)\s*(?:3\s*[:፡]\s*23|5\s*[:፡]\s*12)',
  );

  /// "had / was reached by ጥንተ አብሶ", "was cleansed of it (at the
  /// Annunciation)", "sinned". Feminine third-person forms; the start
  /// boundary keeps out the negatives (አልደረሰባትም, አላገኛትም).
  static final RegExp _amharicClaim = _re(
    'ጥንተ\\s*አብሶ[^።፤]{0,25}?$_start(?:አለባት|ነበረባት|ያለባት|የነበረባት|'
    'ደርሶባታል|ደረሰባት|አግኝቷታል|አገኛት|ነክቷታል|ወርሳለች|ተላልፎባታል|ተላለፈባት)|'
    '(?:ጥንተ\\s*አብሶ|ብሥራት)[^።፤]{0,40}?$_start(?:አነጻት|አነጻቻት|ነጻች|ተነጻች|'
    'ነጽታለች|ቀደሳት|ተቀደሰች|ተቀድሳለች|አጸዳት|ተጸዳች|ነጻ\\s+ወጣች|ነጻ\\s+ሆነች)|'
    '$_start(?:ኃጢአት|በደል)\\s+(?:ሠርታለች|ሠርታ\\s+ነበር|አድርጋለች|ፈጽማለች)|'
    '$_startኃጢአተኛ\\s+(?:ናት|ነበረች)',
  );

  static final RegExp _englishClaim = RegExp(
    r'\b(?:had|has|inherited|inherits|bore|carried|contracted)\b[^.;]{0,40}\boriginal sin\b|'
    r'\bwas (?:born|conceived) (?:with|in|under) (?:the )?(?:original )?sin\b|'
    r'\b(?:cleansed|purified|freed|sanctified|delivered)\b[^.;]{0,40}\b(?:original sin|at the annunciation)\b|'
    r'\b(?:she|mary)\s+(?:sinned|committed (?:a )?sins?|was a sinner)\b|'
    r'\bneeded (?:to be )?(?:saved|cleansed|purified) from (?:original )?sin\b',
  );
}
