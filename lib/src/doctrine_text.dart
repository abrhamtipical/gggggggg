import 'amharic_normalizer.dart';

/// Text matching shared by the doctrine guards ([ChristIntercessionGuard],
/// [MaryPurityGuard]): spelling folding, clause splitting, negation, and
/// following who each clause of an answer is about.
abstract final class DoctrineText {
  /// Ethiopic letters only. The rest of the block is punctuation (። ፣ ፤…)
  /// and numerals, which end a word rather than continue it.
  static const String ethiopic = r'[ሀ-፟]';
  static const String start = '(?<!$ethiopic)';
  static const String end = '(?!$ethiopic)';

  /// Whether [text] is written in Ethiopic script (Amharic, Ge'ez).
  static bool hasEthiopic(String text) => RegExp(r'[ሀ-፿]').hasMatch(text);

  /// Written spellings vary (ሐ/ሀ/ኀ, ሠ/ሰ, ዉ/ው…); patterns and text are both
  /// folded the same way so one spelling in a pattern matches all of them.
  /// Patterns are lowercased too, so they use [^\s] rather than \S.
  static String fold(String s) =>
      AmharicNormalizer.normalize(s.toLowerCase()).replaceAll('ዉ', 'ው');

  static RegExp re(String pattern) => RegExp(fold(pattern));

  static String prepare(String text) => fold(text)
      // Quoted words are reported, not asserted.
      .replaceAll(RegExp(r'“[^”]*”|«[^»]*»|"[^"\n]*"'), ' ')
      // Names that contain a saint or priest word but are not one.
      .replaceAll(re(r'መጽሐፍ\s+ቅዱስ'), 'መጽሐፍ')
      .replaceAll(re('ሊቀ\\s+ካህ$ethiopic*'), 'ሊቀ')
      .replaceAll(RegExp(r'\bhigh priest'), 'high');

  /// Each clause keeps its closing mark, so a question can be told apart.
  static Iterable<String> clauses(String text) => prepare(text)
      .split(RegExp(r'(?<=[።፤!?፧;\n])|(?<=፡፡)|(?<=\.)\s+'))
      .where((c) => c.trim().isNotEmpty);

  static bool isQuestion(String clause) {
    final c = clause.trim();
    return c.endsWith('?') || c.endsWith('፧');
  }

  /// Amharic negates after the verb: "…ይማልዳል ማለት አይደለም", "…ብለን
  /// አናስተምርም", "…የሚለው ስህተት ነው"; an explanation, "…ይማልዳል ሲባል /
  /// ማለት…", is not a claim either. A negative verb opens with one of these
  /// syllables (አይ/አያ, አን/አና, አት/አታ, አል/አላ) and closes with ም.
  static final RegExp amharicNegationAfter = re(
    '$start(?:አይ|አያ|አን|አና|አት|አታ|አል|አላ)$ethiopic+ም$end|ሳይሆን|ስህተት|'
    'የተሳሳተ|ኑፋቄ|ክህደት|ሐሰት|አይደለ|የሚለ|የሚሉ|የሚል$end|ሲባል|ማለት|ማለቱ',
  );

  static final RegExp englishNegation = RegExp(
    r"\b(?:not|never|nor|no longer|false|wrong|error|mistaken|heres(?:y|ies)|"
    r"heretical|rejects?|rejected|denies|deny|denied)\b|n't\b",
  );

  /// Whether some match of [amharic] in [clause] is left standing by what
  /// follows it, or [english] matches a clause with no negation in it.
  static bool asserts(String clause, RegExp amharic, RegExp english) {
    for (final match in amharic.allMatches(clause)) {
      if (!amharicNegationAfter.hasMatch(clause.substring(match.end))) {
        return true;
      }
    }
    return english.hasMatch(clause) && !englishNegation.hasMatch(clause);
  }

  /// How many following clauses that name no one keep the last subject:
  /// enough for "…ነው። ምልጃውም… ። እርሱ…ይማልዳል", but not so many that a long
  /// answer's later sentences, about subjects a guard cannot name ("the
  /// prayer", "the rite"), are read as the last one's.
  static const int subjectCarry = 2;

  /// Whether [answer] makes a claim about the guarded subject.
  ///
  /// Reads clause by clause. [subjectOf] says whether a clause names the
  /// guarded subject (true), someone else (false) or no one (null); a clause
  /// that names no one keeps the last subject for [subjectCarry] clauses.
  /// [question] supplies the subject for an answer that starts without one.
  /// Clauses that are questions are skipped.
  static bool claimedOf({
    required String answer,
    String question = '',
    required bool? Function(String clause) subjectOf,
    required bool Function(String clause) claims,
  }) {
    var aboutSubject = false;
    var clausesSinceNamed = 0;
    void track(String clause) {
      final named = subjectOf(clause);
      if (named != null) {
        aboutSubject = named;
        clausesSinceNamed = 0;
      } else {
        clausesSinceNamed++;
      }
    }

    clauses(question).forEach(track);
    for (final clause in clauses(answer)) {
      track(clause);
      if (aboutSubject &&
          clausesSinceNamed <= subjectCarry &&
          !isQuestion(clause) &&
          claims(clause)) {
        return true;
      }
    }
    return false;
  }

  /// Which of two subjects a clause is about: the one named first, or null
  /// when it names neither.
  static bool? firstNamed(String clause, RegExp subject, RegExp other) {
    final s = subject.firstMatch(clause)?.start;
    final o = other.firstMatch(clause)?.start;
    if (s == null && o == null) return null;
    if (s == null) return false;
    if (o == null) return true;
    return s < o;
  }
}
