/// Turns Arabic-Indic and Persian digits into Latin ones, so a phone number
/// typed on an Arabic keyboard is accepted.
String latinDigits(String text) {
  return String.fromCharCodes([
    for (final c in text.runes)
      if (c >= 0x0660 && c <= 0x0669)
        c - 0x0660 + 0x30
      else if (c >= 0x06F0 && c <= 0x06F9)
        c - 0x06F0 + 0x30
      else
        c,
  ]);
}

/// Text prepared for searching: common spelling variants become one letter.
String searchable(String text) => latinDigits(text)
    .toLowerCase()
    .replaceAll(RegExp('[\u0623\u0625\u0622]'), '\u0627') // alef forms
    .replaceAll('\u0629', '\u0647') // teh marbuta to heh
    .replaceAll('\u0649', '\u064A') // alef maksura to yeh
    .replaceAll(RegExp('[\u064B-\u0652]'), '') // short vowels
    .trim();
