// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Khedma';

  @override
  String get catalogTitle => 'Government services';

  @override
  String get searchHint => 'Search for a service';

  @override
  String get feeLabel => 'Fee';

  @override
  String get processingTimeLabel => 'Processing time';

  @override
  String get requiredDocumentsLabel => 'Required documents';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: 'one day',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String get freeOfCharge => 'Free';

  @override
  String get openServiceHint => 'Open service details';

  @override
  String get noResults => 'No matching services';

  @override
  String currencyEgp(String amount) {
    return 'EGP $amount';
  }
}
