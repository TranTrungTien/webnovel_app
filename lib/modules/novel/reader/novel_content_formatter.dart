/// Normalizes plain-text novel content while keeping paragraph and line breaks.
class NovelContentFormatter {
  static String format(String source) {
    final normalized = source.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final paragraphs = normalized
        .split(RegExp(r'\n[\t ]*\n+'))
        .map((paragraph) => paragraph
            .split('\n')
            .map((line) => line.trim())
            .where((line) => line.isNotEmpty)
            .join('\n'))
        .where((paragraph) => paragraph.isNotEmpty);

    return paragraphs.map((paragraph) => '　　$paragraph').join('\n\n');
  }
}
