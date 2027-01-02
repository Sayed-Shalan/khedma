import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khedma/l10n/app_localizations.dart';

import '../../core/format/app_date_format.dart';
import '../../catalog/data/providers.dart';
import '../../catalog/domain/gov_service.dart';
import '../data/providers.dart';
import '../domain/service_appointment.dart';
import 'booking_screen.dart';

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
          bool isUpcoming(ServiceAppointment a) =>
              !a.isCancelled && !_dateOnly(a.day).isBefore(today);
          final upcoming = booked.where(isUpcoming).toList()..sort(_byStart);
          final past =
              booked
                  .where(
                    (a) => !a.isCancelled && _dateOnly(a.day).isBefore(today),
                  )
                  .toList()
                ..sort((a, b) => _byStart(b, a));
          final cancelled = booked.where((a) => a.isCancelled).toList()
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
                    onCancel: () => _confirmCancel(context, ref, appointment),
                  ),
              ],
              if (past.isNotEmpty) ...[
                _SectionHeader(label: l10n.pastAppointmentsLabel),
                for (final appointment in past)
                  _AppointmentCard(
                    appointment: appointment,
                    service: _findService(catalog, appointment.serviceId),
                  ),
              ],
              if (cancelled.isNotEmpty) ...[
                _SectionHeader(label: l10n.cancelledAppointmentsLabel),
                for (final appointment in cancelled)
                  _AppointmentCard(
                    appointment: appointment,
                    service: _findService(catalog, appointment.serviceId),
                    // The seat is free again (ADR 0005), so the honest next
                    // step is to take it back, not to make the citizen
                    // rebuild the same booking from the catalog.
                    onRebook: () => _rebook(
                      context,
                      _findService(catalog, appointment.serviceId),
                      appointment,
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }

  /// Opens the booking form at the appointment's own office, day and hour.
  ///
  /// A cancelled appointment frees its seat, so rebooking it is the action the
  /// citizen most likely wants; the form still asks them to confirm, because
  /// the seat may have gone to someone else in the meantime.
  void _rebook(
    BuildContext context,
    GovService? service,
    ServiceAppointment appointment,
  ) {
    if (service == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => AppointmentBookingScreen(
          service: service,
          initialOfficeId: appointment.officeId,
          initialDay: appointment.day,
          initialTimeSlot: appointment.timeSlot,
        ),
      ),
    );
  }

  /// Cancelling is irreversible, so it goes through an explicit dialog that
  /// names what is being cancelled rather than a one-tap action.
  Future<void> _confirmCancel(
    BuildContext context,
    WidgetRef ref,
    ServiceAppointment appointment,
  ) async {
    final l10n = AppLocalizations.of(context);
    final choice = await showDialog<String>(
      context: context,
      builder: (context) => _CancelDialog(l10n: l10n),
    );
    if (choice == null || !context.mounted) return;
    final code = appointment.confirmationCode;
    if (code == null) return;
    await ref.read(appointmentRepositoryProvider).cancel(code, reason: choice);
    ref.invalidate(appointmentsProvider);
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.appointmentCancelledMessage)));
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

/// The stable codes a cancellation can carry, and how each one reads.
String _reasonLabel(AppLocalizations l10n, String? code) {
  return switch (code) {
    'changedPlan' => l10n.cancelReasonChangedPlan,
    'cannotAttend' => l10n.cancelReasonCannotAttend,
    _ => l10n.cancelReasonOther,
  };
}

/// Asks why, then confirms the cancellation.
///
/// The reason is asked for at the moment the citizen knows it: the office can
/// use it, and the citizen can see later why they gave the slot up. The
/// answers include "another reason", so nobody is forced to explain
/// themselves.
class _CancelDialog extends StatefulWidget {
  const _CancelDialog({required this.l10n});

  final AppLocalizations l10n;

  @override
  State<_CancelDialog> createState() => _CancelDialogState();
}

class _CancelDialogState extends State<_CancelDialog> {
  static const _codes = ['changedPlan', 'cannotAttend', 'other'];

  String _reason = _codes.first;

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    return AlertDialog(
      title: Text(l10n.cancelAppointmentTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.cancelAppointmentBody),
          const SizedBox(height: 16),
          Text(l10n.cancelReasonQuestion),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final code in _codes)
                ChoiceChip(
                  label: Text(_reasonLabel(l10n, code)),
                  selected: _reason == code,
                  onSelected: (_) => setState(() => _reason = code),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.keepAppointment),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_reason),
          child: Text(l10n.confirmCancelAppointment),
        ),
      ],
    );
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
    this.onCancel,
    this.onRebook,
  });

  final ServiceAppointment appointment;
  final GovService? service;
  final VoidCallback? onCancel;

  /// Offered on a cancelled appointment, whose seat is free again.
  final VoidCallback? onRebook;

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
    return Card(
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
            if (appointment.isCancelled)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Chip(
                      label: Text(l10n.statusCancelled),
                      visualDensity: VisualDensity.compact,
                    ),
                    if (appointment.cancellationReason != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          l10n.cancelledBecause(
                            _reasonLabel(l10n, appointment.cancellationReason),
                          ),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                  ],
                ),
              ),
            if (onCancel != null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: onCancel,
                  icon: const Icon(Icons.event_busy_outlined),
                  label: Text(l10n.cancelAppointment),
                ),
              ),
            if (onRebook != null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: onRebook,
                  icon: const Icon(Icons.event_repeat_outlined),
                  label: Text(l10n.bookThisSlotAgain),
                ),
              ),
          ],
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
