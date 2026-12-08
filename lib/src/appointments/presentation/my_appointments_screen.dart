import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khedma/l10n/app_localizations.dart';

import '../../core/format/app_date_format.dart';
import '../../catalog/data/providers.dart';
import '../../catalog/domain/gov_service.dart';
import '../data/providers.dart';
import '../domain/service_appointment.dart';

/// The citizen's booked appointments.
///
/// A booking that cannot be found again is a booking the citizen will miss,
/// so the confirmation code stays the most prominent element on each card,
/// and upcoming appointments come before past ones.
class MyAppointmentsScreen extends ConsumerWidget {
  const MyAppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final appointments = ref.watch(appointmentsProvider);
    final catalog = ref.watch(catalogProvider).valueOrNull ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.myAppointmentsTitle)),
      body: appointments.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
        data: (booked) {
          if (booked.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.noAppointmentsYet,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          final today = _dateOnly(DateTime.now());
          final upcoming =
              booked.where((a) => !_dateOnly(a.day).isBefore(today)).toList()
                ..sort(_byStart);
          final past =
              booked.where((a) => _dateOnly(a.day).isBefore(today)).toList()
                ..sort((a, b) => _byStart(b, a));
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              if (upcoming.isNotEmpty) ...[
                _SectionHeader(label: l10n.upcomingAppointmentsLabel),
                for (final appointment in upcoming)
                  _AppointmentCard(
                    appointment: appointment,
                    service: _findService(catalog, appointment.serviceId),
                  ),
              ],
              if (past.isNotEmpty) ...[
                _SectionHeader(label: l10n.pastAppointmentsLabel),
                for (final appointment in past)
                  _AppointmentCard(
                    appointment: appointment,
                    service: _findService(catalog, appointment.serviceId),
                    dimmed: true,
                  ),
              ],
            ],
          );
        },
      ),
    );
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static int _byStart(ServiceAppointment a, [ServiceAppointment? b]) {
    final byDay = a.day.compareTo(b?.day ?? a.day);
    if (byDay != 0) return byDay;
    if (b == null) return 0;
    return a.timeSlot.compareTo(b.timeSlot);
  }

  GovService? _findService(List<GovService> catalog, String serviceId) {
    for (final service in catalog) {
      if (service.id == serviceId) return service;
    }
    return null;
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(label, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({
    required this.appointment,
    this.service,
    this.dimmed = false,
  });

  final ServiceAppointment appointment;
  final GovService? service;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final name = service?.localizedName(locale) ?? appointment.serviceId;
    final day = formatDate(
      appointment.day,
      locale.languageCode,
      withWeekday: true,
    );
    return Opacity(
      opacity: dimmed ? 0.6 : 1,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                '${l10n.appointmentDayLabel}: $day',
                style: theme.textTheme.bodyMedium,
              ),
              Text(
                '${l10n.timeSlotLabel}: ${appointment.timeSlot}',
                style: theme.textTheme.bodyMedium,
              ),
              Text(
                '${l10n.officeLabel}: '
                '${_officeName(l10n, appointment.officeId)}',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Text(
                '${l10n.confirmationCodeLabel}: '
                '${appointment.confirmationCode ?? '-'}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _officeName(AppLocalizations l10n, String officeId) {
    return switch (officeId) {
      'cairo' => l10n.officeCairo,
      'giza' => l10n.officeGiza,
      'alexandria' => l10n.officeAlexandria,
      _ => officeId,
    };
  }
}
