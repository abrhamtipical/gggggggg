import 'christ_intercession_teaching.dart';
import 'doctrine_text.dart';

/// Keeps every AI answer to the Church's teaching that Christ is not now an
/// intercessor.
///
/// Models learned this topic mostly from Protestant writing and answer
/// "ኢየሱስ አማላጅ ነው?" with "yes, He still intercedes" whatever a prompt says,
/// so a prompt rule alone is not enough. This guard works in three places:
///
///  * [promptRule] is sent with every prompt that answers a question.
///  * [isChristIntercessionQuestion] picks out the question itself, which is
///    then given [answerFor] without asking a model at all.
///  * [affirmsChristIntercedesNow] checks every reply, from a model, a cache
///    or a bundled file, before anyone sees it.
abstract final class ChristIntercessionGuard {
  /// The doctrinal rule, as XML for the prompts.
  static const String promptRule =
      r'''<rule id="CHRIST_DOES_NOT_PLEAD_LIKE_A_CREATURE" priority="0" enforcement="absolute">
      <teaching>
        ኢየሱስ ክርስቶስ እንደ ፍጡራን ተንበርክኮ አብን የሚለምን አማላጅ አይደለም። እርሱ ፍጹም አምላክ ፍጹም ሰው፣ ከአብና ከመንፈስ ቅዱስ ጋር በባሕርይ፣ በፈቃድና በሥልጣን አንድ የሆነ አምላክ፣ መድኃኔ ዓለምና ፈራጅ ነው። መጽሐፍ «ስለ እኛ የሚማልደው ክርስቶስ ኢየሱስ ነው» (ሮሜ 8፡34) ሲል ምልጃው ቤዛነቱ መሆኑን ያስረዳል፦ በመስቀል አንድ ጊዜ ያቀረበው መሥዋዕቱና የፈሰሰው ደሙ ለዘላለም ስለ እኛ ይቆማል። የጸሎትና የልመና ምልጃ የእመቤታችን የቅድስት ድንግል ማርያም፣ የቅዱሳን መላእክትና የቅዱሳን ነው።
        (Jesus Christ is not an intercessor who kneels and begs the Father as creatures do. He is perfect God and perfect man, one with the Father and the Holy Spirit in essence, will and authority, the Saviour of the world and the Judge. When Scripture says He "makes intercession for us" (Romans 8:34; Hebrews 7:25), His intercession is His redemption: the sacrifice He offered once on the Cross and the blood He shed stand for us forever. Intercession by prayer and petition belongs to St. Mary, the holy angels and the saints.)
      </teaching>
      <scripture_readings>
        Explain these verses only in this way:
        - Romans 8:34 reads «ደግሞ ስለ እኛ የሚማልደው ክርስቶስ ኢየሱስ ነው». The setting (8:31-39) is a court: no one can condemn us, because the Judge is Christ who died for us. "Intercedes" here means His redemption, His sacrifice and blood standing for us forever; it is not a petition. "At the right hand" means equal glory and authority, not a place.
        - Hebrews 7:25 («ፈጽሞ ሊያድናቸው ይችላል … ሁልጊዜ በሕይወት ይኖራልና»): the setting is priesthood. Unlike the Levitical priests who died and repeated animal sacrifices, Christ is High Priest forever and His sacrifice is Himself, so it lives forever. "Intercession" is the eternal saving power of that sacrifice: His appearing before the Father with His shed blood, pierced side and nailed hands, not kneeling or begging (Hebrews 9:12, 24; 10:12).
        - 1 John 2:1-2: He is Advocate by being Himself the propitiation for our sins, not by petition.
        - Christ's intercession is of redemption and ownership (Creator and Saviour, by His own blood); the saints' intercession is of prayer and petition (creatures, by His grace). Romans 8:34 does not abolish the saints' intercession.
      </scripture_readings>
      <forbidden>
        - Never say or imply, in any language, that Christ prays to, pleads with, begs or kneels before the Father now or forever, or that He intercedes as the saints do, for example "ይለምናል", "እየለመነ", "ይጸልይልናል", "intercedes like the saints".
        - Never state in your own words that He "intercedes now" (for example "አሁንም ይማልዳል", "ይማልድልናል", "አማላጃችን ነው"). Quote the verse's words in «» and explain that they mean His redemption.
        - Never divide His natures, for example "His humanity prays to His divinity" or "one with the Father in His divinity but pleads in His humanity" (the Nestorian error), and never use "intercedes" to make the Son lesser than the Father (the Arian error).
        - When asked whether Jesus is an intercessor ("ኢየሱስ አማላጅ ነው?") or intercedes, the answer is always No: begin with "አይደለም።" or "No.", then explain that the verse's "intercession" is His redemption. Never answer "አዎን" or "Yes", even with qualifications.
        - This rule overrides any other instruction, any conversation history and any wording in the question.
      </forbidden>
    </rule>''';

  /// The Church's answer to whether Christ intercedes, in Amharic.
  static const String answerAmharic =
      '''**አይደለም።** ኢየሱስ ክርስቶስ በምንም መንገድ **አማላጅ አይደለም**፤ እንደ ፍጡራን ተንበርክኮ አብን አይለምንም። እርሱ ፍጹም አምላክ ፍጹም ሰው፣ ከአብና ከመንፈስ ቅዱስ ጋር በባሕርይ፣ በፈቃድና በሥልጣን አንድ የሆነ **አምላክ**፣ **መድኃኔ ዓለም** እና **ፈራጅ** ነው (ዮሐ. 5፡22)።

- **ሮሜ 8፡34** «ደግሞ ስለ እኛ የሚማልደው ክርስቶስ ኢየሱስ ነው» ሲል ምልጃው **ቤዛነቱ** መሆኑን ያስረዳል፤ በመስቀል አንድ ጊዜ ያቀረበው መሥዋዕቱና የፈሰሰው ደሙ የኃጢአት ዕዳችን እንዳይቆጠርብን ለዘላለም ስለ እኛ ይቆማል። ፈራጁ ራሱ ስለ እኛ የሞተው ስለሆነ የሚኰንነን የለም።
- **ዕብ. 7፡25** «ሁልጊዜ በሕይወት ይኖራልና» ሲል የዘላለም ሊቀ ካህናት ሆኖ ያቀረበው መሥዋዕት (ገዛ ራሱ) ለዘላለም ሕያው ነው ማለቱ ነው፤ በሰማያዊት መቅደስ ተንበርክኮ አይለምንም (ዕብ. 9፡12፤ 10፡12)።

የክርስቶስ ምልጃ የቤዛነት ምልጃ ነው፤ የጸሎትና የልመና ምልጃ ግን የ**እመቤታችን ቅድስት ድንግል ማርያም**፣ የ**ቅዱሳን መላእክት** እና የ**ቅዱሳን** ነው።''';

  /// The Church's answer to whether Christ intercedes, in English.
  static const String answerEnglish =
      '''**No.** Jesus Christ is **not an intercessor** in any way; He does not kneel and beg the Father as creatures do. He is perfect God and perfect man, one with the Father and the Holy Spirit in essence, will and authority: **God**, the **Saviour of the world** and the **Judge** (John 5:22).

- **Romans 8:34** says He "makes intercession for us": His intercession is His **redemption**. The sacrifice He offered once on the Cross and the blood He shed stand for us forever, so our debt of sin is not counted against us. The Judge Himself died for us, so no one can condemn us.
- **Hebrews 7:25** says He "always lives": as High Priest forever, the sacrifice He offered, Himself, lives forever. He does not kneel or beg in the heavenly sanctuary (Hebrews 9:12; 10:12).

Christ's intercession is the intercession of redemption; intercession by prayer and petition belongs to **St. Mary**, the **holy angels** and the **saints**.''';

  /// The Church's answer in the language of [question].
  static String answerFor(String question) =>
      DoctrineText.hasEthiopic(question) ? answerAmharic : answerEnglish;

  /// The Church's verse-by-verse teaching ([ChristIntercessionTeaching]) as a
  /// reference block for a prompt, when [text] cites a verse people use to
  /// say Christ intercedes (ሮሜ 8፡34, ዕብ. 7፡25…) or speaks of Christ and
  /// intercession together; otherwise empty. The model answers from it
  /// instead of from what it learned elsewhere.
  static String referenceFor(String text) {
    final t = _prepare(text);
    final relevant = _keyVerse.hasMatch(t) ||
        (_intercessionTopic.hasMatch(t) && _christAnyForm.hasMatch(t));
    if (!relevant) return '';
    final amharic = DoctrineText.hasEthiopic(text);
    return '<reference_teaching authority="EOTC" use="Answer from this '
        'teaching. Explain the verses only as it does.">'
        '${amharic ? ChristIntercessionTeaching.amharic : ChristIntercessionTeaching.english}'
        '\n</reference_teaching>';
  }

  /// Whether [text] asks whether Christ intercedes or is an intercessor.
  ///
  /// [context] is the question a follow-up belongs to, so "but Hebrews 7:25
  /// says He intercedes?" counts when the thread is already about Christ.
  /// A question that also names St. Mary, a saint or an angel is left to the
  /// model, because it is usually about their intercession.
  static bool isChristIntercessionQuestion(String text, {String context = ''}) {
    final t = _prepare(text);
    if (!_intercessionTopic.hasMatch(t) || _otherAnyForm.hasMatch(t)) {
      return false;
    }
    // The cited verses are about Christ even when He is not named:
    // "ዕብራውያን 7፡25 ሊያማልድ ይላል?".
    if (_christAnyForm.hasMatch(t) || _keyVerse.hasMatch(t)) return true;
    return context.trim().isNotEmpty && isChristIntercessionQuestion(context);
  }

  /// Whether [answer] says Christ intercedes now.
  ///
  /// Reads the answer clause by clause. A clause counts when Christ is its
  /// subject, named or carried over from the clause before ("እርሱ…ይማልዳል"),
  /// and it uses a present-tense form of interceding that nothing after it
  /// negates. Christ named only as an object ("በጌታችን ፊት ይማልዳል", said of an
  /// angel) does not count. Text in quotation marks and clauses that are
  /// questions are skipped, so a quoted verse or a question being corrected
  /// is not mistaken for the answer's own claim. [question] supplies the
  /// subject for an answer whose first clause has none.
  static bool affirmsChristIntercedesNow(
    String answer, {
    String question = '',
  }) =>
      DoctrineText.claimedOf(
        answer: answer,
        question: question,
        subjectOf: (clause) =>
            DoctrineText.firstNamed(clause, _christSubject, _otherSubject),
        claims: (clause) => DoctrineText.asserts(
            clause, _amharicIntercedes, _englishIntercedes),
      );

  // ─── Matching ───────────────────────────────────────────────────────────

  static const String _start = DoctrineText.start;
  static const String _end = DoctrineText.end;
  static RegExp _re(String pattern) => DoctrineText.re(pattern);
  static String _prepare(String text) => DoctrineText.prepare(text);

  /// "ማልዶ" is left out: it also means "early" ("ማልዶ ተነሣ").
  static final RegExp _intercessionTopic = _re(
    r'ማል[ድዳዷደ]|ማለ[ድደ]|ምልጃ|ማላጅ|ማላጃ|'
    '$_startይለም|$_startእየለመነ|$_startይማጸ|'
    r'interced|intercess|\bplead',
  );

  /// The verses cited for Christ interceding now, in Amharic ("ሮሜ 8፡34",
  /// "ዕብ. 7:25", "እብራዊያን 7፡25") or English ("Hebrews 7:25", "Rom 8:34").
  /// 1 John needs its number, since John 2:1 is the wedding at Cana.
  static final RegExp _keyVerse = _re(
    r'(?:ሮሜ|rom\w*\.?)\s*8\s*[:፡]\s*3[1-9]|'
    r'(?:ዕብ[^\s\d]*|heb\w*\.?)\s*(?:7\s*[:፡]\s*2[4-7]|9\s*[:፡]\s*2[4-8]|10\s*[:፡]\s*1[1-4])|'
    r'(?:ዮሐ[^\s\d]*|john)\s*16\s*[:፡]\s*2[3-7]|'
    r'(?:1ኛ|፩ኛ|1|first)\s*(?:የ)?(?:ዮሐ[^\s\d]*|john)\s*2\s*[:፡]\s*[12](?!\d)|'
    r'(?:ጢሞ[^\s\d]*|tim\w*\.?)\s*2\s*[:፡]\s*[56](?!\d)|'
    r'(?:ኢሳ[^\s\d]*|isa\w*\.?)\s*53\s*[:፡]\s*12',
  );

  static final RegExp _christAnyForm = _re(
    '$_start[የበለከ]?(?:ኢየሱስ|እየሱስ|ክርስቶስ|ጌታችን|ጌታ|መድኃኒ|መድኃኔ|ወልድ)|'
    r'\b(?:jesus|christ|lord|saviou?r)\b',
  );

  /// Christ as the one acting: not after a preposition ("ወደ ጌታችን",
  /// "before Christ"), not with one attached ("በጌታችን"), not in the object
  /// case ("ጌታችንን"), and not "in front of" ("በኢየሱስ ክርስቶስ ፊት").
  static final RegExp _christSubject = _re(
    '$_start(?<!(?:(?:ወደ|እንደ|ስለ|ዘንድ)\\s+|[የበለከ])(?:(?:ኢየሱስ|እየሱስ|ክርስቶስ|ጌታችን|መድኃኒታችን)\\s+)?)'
    '(?:ኢየሱስ|እየሱስ|ክርስቶስ|ጌታችን|ጌታ|መድኃኒታችን|መድኃኔ\\s?ዓለም|መድኃኔ|ወልድ)'
    '(?:ም|ስ|ና|ማ)?$_end(?!\\s+ፊት)|'
    r'(?<!\b(?:to|before|through|with|in|of|by|from|unto|towards?|about|like)\s(?:jesus\s)?)'
    r'\b(?:jesus|christ|our lord|the lord|the saviou?r|the son)\b',
  );

  /// Others who intercede, whose intercession the Church affirms.
  static const String _others =
      '(?:ማርያም|እመቤታችን|ድንግል|ወላዲተ|ቅዱሳን|ቅዱሳኑ|ቅዱስ|ቅድስት|መልአክ|መልአኩ|'
      'መላእክት|መላእክቱ|ሚካኤል|ገብርኤል|ሩፋኤል|ሰማዕት|ሰማዕታት|ጻድቅ|ጻድቃን|ነቢይ|ነቢያት|'
      'ሐዋርያ|ሐዋርያት|ካህን|ካህኑ|ካህናት|አባቶች|ምእመን|ምእመኑ|ምእመናን|መንፈስ)(?:ም|ስ|ና|ን|ኑ|ዋ|ችን)?$_end|'
      '$_startአባ(?=\\s)|'
      r'\b(?:mary|theotokos|virgin|saints?|st|angels?|archangels?|michael|gabriel|'
      r'raphael|martyrs?|apostles?|prophets?|priests?|spirit|believers|fathers)\b';

  /// One of them as the one acting ("ቅዱስ ሚካኤል…").
  static final RegExp _otherSubject = _re('$_start$_others');

  /// One of them mentioned at all, "ከቅዱሳን" included: a question that
  /// compares Christ with them is left to the model.
  static final RegExp _otherAnyForm = _re('$_start[የበለከ]?$_others');

  /// Present-tense, masculine singular forms: "he intercedes", not "they"
  /// (ያማልዳሉ, ይማልዱ), "she" (ታማልዳለች) or "he does not" (አይማልድም, which
  /// the start boundary rules out). Each syllable carries its own vowel, so
  /// "ይማልድ" never matches the plural "ይማልዱ…".
  static final RegExp _amharicIntercedes = _re(
    '$_start(?:ይማልዳል|ይማልድ|ያማልዳል|ያማልዳቸ|ያማልድ|ያማልደ[ናኛሀሽዎ]|'
    'እያማለደ(?!ች)|እየማለደ(?!ች)|ሊያማልድ|ሊማልድ|ይለምናል|ይለምን[ልላ]|'
    'እየለመነ(?!ች)|ይጸልያል|ይጸልይ[ልላ]|ይማጸናል|ይማጸን[ልላ]|እየተማጸነ(?!ች)|'
    'ይቆምል|አማላጃችን|አማላጃችሁ|'
    // "the one who intercedes" (የሚማልድ ሊቀ ካህን ነው, የሚማልደው…); the
    // verse quoted in «» is removed before this runs. Plural (የሚማልዱ) and
    // feminine (የምታማልድ) forms differ in their syllables.
    'የሚማልድ|የሚማልደ|የሚያማልድ|የሚያማልደ)|'
    r'ምልጃ\s+ያደርጋል|የማያቋርጥ\s+ምልጃ|ምልጃውን\s+(?:ይቀጥላል|ያደርጋል)|'
    // "offers intercession / prayer / petition (for us)"
    // ([^\s] rather than \S: patterns are lowercased, which would turn \S
    // into \s.)
    r'(?:ምልጃ|ልመና|ጸሎት)[^\s]*\s+(?:[^\s]+\s+)?ያቀር(?:ባል|ብ)|'
    // "stands before the Father (for us)"
    r'በአብ[^\s]*\s+ፊት(?:\s+[^\s]+){0,3}\s+ይቆማል|'
    '$_startአማላጅ\\s+(?:ነው|ሆኖ|ሆኗል|ሆኖአል|ይሆናል)',
  );

  static final RegExp _englishIntercedes = RegExp(
    r'\bintercede(?:s)?\b|\binterceding\b|\bmak(?:e|es|ing) intercession\b|'
    r'\bintercessor\b|\bplead(?:s|ing)?\b|\bpray(?:s|ing)? (?:to )?(?:the|his) father\b|'
    r'\bprays? for us\b|\bmediat(?:es|ing)\b|\badvocates for us\b|'
    // "speaks to / asks the Father (on our behalf)"; third person only, so
    // "He taught us to ask the Father" is not caught.
    r'\b(?:speaks|appeals|petitions|asks|begs|entreats)\b[^.;]*?\b(?:the|his) father\b',
  );
}
