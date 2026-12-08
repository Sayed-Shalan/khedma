import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:khedma/src/core/format/app_date_format.dart';

void main() {
  // `DateFormat` needs symbol data for the locale; in the app the
  // Material localizations delegate loads it, in a plain unit test we do.
  setUpAll(() async {
    await initializeDateFormatting('ar');
    await initializeDateFormatting('en');
  });

  test('Arabic dates keep the Arabic month name but use Western digits', () {
    final formatted = formatDate(
      DateTime(2026, 12, 10),
      'ar',
      withWeekday: true,
    );
    expect(formatted, contains('ديسمبر'));
    expect(formatted, contains('10'));
    expect(formatted, isNot(contains('١٠')));
    // Right-to-left marks keep the day rightmost when rendered.
    expect(formatted.startsWith('\u200F'), isTrue);
    expect(formatted.endsWith('\u200F'), isTrue);
    // No Arabic-Indic digit survives anywhere in the string.
    for (var unit = 0x0660; unit <= 0x0669; unit++) {
      expect(formatted.contains(String.fromCharCode(unit)), isFalse);
    }
  });

  test('English dates are unchanged', () {
    final formatted = formatDate(
      DateTime(2026, 12, 10),
      'en',
      withWeekday: true,
    );
    expect(formatted, contains('Dec'));
    expect(formatted, contains('2026'));
    expect(formatted.contains('\u200F'), isFalse);
  });

  test('toWesternDigits maps only Arabic-Indic digits', () {
    expect(toWesternDigits('١٢٣ ٤٥٦'), '123 456');
    expect(toWesternDigits('ديسمبر 2026'), 'ديسمبر 2026');
  });
}
