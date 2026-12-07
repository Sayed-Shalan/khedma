import 'package:flutter/material.dart';
import 'package:khedma/l10n/app_localizations.dart';

import '../../application/presentation/application_screen.dart';
import '../../appointments/presentation/booking_screen.dart';
import '../domain/gov_service.dart';
import 'money_format.dart';

class ServiceDetailScreen extends StatelessWidget {
  const ServiceDetailScreen({super.key, required this.service});

  final GovService service;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final documents = service.localizedDocuments(locale);

    return Scaffold(
      appBar: AppBar(title: Text(service.localizedName(locale))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            service.localizedDescription(locale),
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          Text(l10n.feeLabel, style: theme.textTheme.titleSmall),
          Text(formatFee(service, l10n), style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          Text(l10n.processingTimeLabel, style: theme.textTheme.titleSmall),
          Text(
            l10n.daysCount(service.processingDays),
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          Text(l10n.requiredDocumentsLabel, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final document in documents)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ExcludeSemantics(child: Text('• ')),
                  Expanded(child: Text(document)),
                ],
              ),
            ),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ApplicationScreen(service: service),
              ),
            ),
            child: Text(l10n.applyNow),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AppointmentBookingScreen(service: service),
              ),
            ),
            icon: const Icon(Icons.event_available),
            label: Text(l10n.bookAppointment),
          ),
        ],
      ),
    );
  }
}
