import 'package:khedma/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../domain/gov_service.dart';

/// Formats a service fee for the current locale.
///
/// Amounts use Western Arabic digits with locale grouping even in Arabic
/// UI: Egyptian government forms and receipts write amounts this way, and
/// consistency with official documents matters more than digit purity.
String formatFee(GovService service, AppLocalizations l10n) {
  if (service.feeMinor == 0) return l10n.freeOfCharge;
  final major = service.feeMinor / 100;
  final formatted = NumberFormat('#,##0.##', 'en').format(major);
  return l10n.currencyEgp(formatted);
}
