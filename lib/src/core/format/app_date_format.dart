import 'package:intl/intl.dart';

/// Formats a date for display in the given language, with Western Arabic
/// digits.
///
/// Egyptian government forms and receipts write dates and amounts with
/// Western digits, and the catalog formats fees that way on purpose (see
/// `formatFee`). `DateFormat` would otherwise render `ar` dates with
/// Arabic-Indic digits, so one screen would show `١٠ ديسمبر` next to
/// `5,000 جنيه`. Dates follow the same rule as money: one numeral system per
/// screen.
String formatDate(
  DateTime value,
  String languageCode, {
  bool withWeekday = false,
}) {
  // Accept a bare language code or a full tag such as `ar-EG`.
  final language = languageCode.split('-').first;
  final format = withWeekday
      ? DateFormat.yMMMEd(language)
      : DateFormat.yMMMd(language);
  final formatted = toWesternDigits(format.format(value.toLocal()));
  if (language != 'ar') return formatted;
  // Western digits are weak-directional runs, so inside right-to-left text the
  // bidi algorithm parks the day at the far left ("10 2026 ديسمبر"). Marks
  // around the whole date pin the order: day rightmost, then month, then year.
  return '\u200F$formatted\u200F';
}

/// Rewrites Arabic-Indic digits (U+0660-U+0669) as ASCII digits and leaves
/// everything else untouched.
String toWesternDigits(String input) {
  final buffer = StringBuffer();
  for (final unit in input.codeUnits) {
    if (unit >= 0x0660 && unit <= 0x0669) {
      buffer.writeCharCode(unit - 0x0660 + 0x30);
    } else {
      buffer.writeCharCode(unit);
    }
  }
  return buffer.toString();
}
