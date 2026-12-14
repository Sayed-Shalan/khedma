/// Folds Arabic text into a form that matches how people actually type.
///
/// Arabic search fails for a reason that has nothing to do with the data: the
/// same word is written several ways. A citizen types "احوال" for "الأحوال",
/// or "تامين" for "التأمين", and a plain `contains` finds nothing because the
/// hamza-carrying alef is a different code point. Diacritics and the tatweel
/// elongation are also optional in writing but present in text.
///
/// Normalizing both the query and the content to the same folded form makes
/// those spellings equal, which is what a search box should do. It is a search
/// concern only: the stored text and everything shown to the citizen keep
/// their original spelling.
String normalizeForSearch(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    // Tashkeel (fatha, damma, kasra, sukun, shadda, tanween) and the
    // superscript alef are optional marks, never part of the word.
    if ((rune >= 0x064B && rune <= 0x0652) ||
        rune == 0x0670 ||
        rune == 0x0640) {
      continue;
    }
    final folded = switch (rune) {
      0x0623 || 0x0625 || 0x0622 || 0x0671 => 0x0627, // أ إ آ ٱ -> ا
      0x0649 => 0x064A, // ى -> ي
      0x0629 => 0x0647, // ة -> ه
      _ => rune,
    };
    buffer.writeCharCode(folded);
  }
  return buffer.toString().toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
}
