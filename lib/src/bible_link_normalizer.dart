/// Repairs the Bible references a model writes into proper `bible://` Markdown
/// links, so they render as tappable links instead of raw text.
///
/// Models get the format nearly right far more often than exactly right, and a
/// near miss prints the whole thing raw. Each step below repairs one shape seen
/// in real answers:
///
///  * `[ዘጸአት 17:11] (bible://…)` — a space or line break between `]` and `(`
///    stops Markdown seeing a link at all.
///  * `bible:ዘጸአት/17/11` — the `//` dropped.
///  * `(bible://ዘጸአት/17/11)`, or a bare `bible://…`, with no `[title]`.
///  * `[ዕብራውያን 5:4](bible://ዕብራውያን/5/4)` — correct, but Amharic sits in the
///    URI's host position, which Dart's `Uri.parse` rejects, so the parser
///    drops the link. Every path segment is percent-encoded.
///  * `bible://መዝሙር/88:35` — a colon before the verse. It is folded to a slash
///    because the tap handler splits on slashes; left as `%3A` it would send
///    the reader to chapter 1.
String normalizeBibleLinks(String input) {
  var text = input;

  // `bible:` missing its `//`.
  text = text.replaceAll(RegExp(r'bible:(?!//)/?'), 'bible://');

  // Whitespace, including a line break, between the title and its target.
  text = text.replaceAll(RegExp(r'\]\s+\(bible://'), '](bible://');

  // A target in parentheses with no [title] in front of it.
  text = text.replaceAllMapped(
    RegExp(r'(?<!\])\(\s*bible://([^)\s][^)]*?)\s*\)'),
    (m) => _markdownLink(m.group(1)!),
  );

  // A bare target, not wrapped in anything. The lookbehind skips every target
  // already inside a link, including the ones produced just above.
  text = text.replaceAllMapped(
    RegExp(r'(?<![(\w/])bible://([^\s)\]]+)'),
    (m) => _markdownLink(m.group(1)!),
  );

  // Keep a link from gluing onto the word before it.
  text = text.replaceAllMapped(
    RegExp(r'([^\s(\[])(\[[^\]\n]+\]\(bible://)'),
    (m) => '${m.group(1)} ${m.group(2)}',
  );

  // Encode every link's target.
  text = text.replaceAllMapped(
    RegExp(r'\[([^\]\n]+)\]\(bible://([^)]+)\)'),
    (m) => '[${m.group(1)}](bible://${_encodePath(m.group(2)!)})',
  );

  return text;
}

/// `[Book C:V](bible://path)` for a target that arrived without a title.
String _markdownLink(String rawPath) {
  final parts = _segments(rawPath)
      .map((s) => _safeDecode(s).replaceAll('_', ' '))
      .toList();
  if (parts.isEmpty) return rawPath;
  final book = parts[0];
  final title = parts.length >= 3
      ? '$book ${parts[1]}:${parts[2]}'
      : parts.length == 2
          ? '$book ${parts[1]}'
          : book;
  return '[$title](bible://${rawPath.trim()})';
}

/// Every segment percent-encoded, decoding first so an already-encoded target
/// is not encoded twice.
String _encodePath(String rawPath) => _segments(
      rawPath,
    ).map((s) => Uri.encodeComponent(_safeDecode(s))).join('/');

List<String> _segments(String rawPath) => rawPath
    .trim()
    .replaceAll(':', '/')
    .split('/')
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .toList();

String _safeDecode(String s) {
  try {
    return Uri.decodeComponent(s);
  } catch (_) {
    return s;
  }
}
