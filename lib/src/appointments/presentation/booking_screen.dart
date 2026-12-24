import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khedma/l10n/app_localizations.dart';

import '../../core/format/app_date_format.dart';
import '../../catalog/domain/gov_service.dart';
import '../data/providers.dart';
import '../domain/appointment_repository.dart';
import '../domain/service_appointment.dart';
import 'my_appointments_screen.dart';

/// Books an office appointment for a service: office, working day, and a
/// time slot. The confirmation code the citizen shows at the door is the
/// end state, not a snackbar — it must survive the citizen leaving the app.
class AppointmentBookingScreen extends ConsumerStatefulWidget {
  const AppointmentBookingScreen({
    super.key,
    required this.service,
    this.initialOfficeId,
    this.initialDay,
    this.initialTimeSlot,
  });

  final GovService service;

  /// Where to start the form. Rebooking a cancelled appointment fills these
  /// in, so the citizen is not asked to find the office, day and hour they
  /// already chose once. A day that is not on offer (a past one) is ignored
  /// rather than pre-selected and rejected.
  final String? initialOfficeId;
  final DateTime? initialDay;
  final String? initialTimeSlot;

  @override
  ConsumerState<AppointmentBookingScreen> createState() =>
      _AppointmentBookingScreenState();
}

class _AppointmentBookingScreenState
    extends ConsumerState<AppointmentBookingScreen> {
  late String _officeId =
      ServiceAppointment.officeIds.contains(widget.initialOfficeId)
      ? widget.initialOfficeId!
      : ServiceAppointment.officeIds.first;
  late DateTime? _day = _initialDay();
  late String? _timeSlot =
      ServiceAppointment.timeSlots.contains(widget.initialTimeSlot)
      ? widget.initialTimeSlot
      : null;
  bool _booking = false;
  String? _error;
  ServiceAppointment? _confirmed;

  /// The starting day, kept only when the office is open that day and the day
  /// is still on offer.
  DateTime? _initialDay() {
    final requested = widget.initialDay;
    if (requested == null) return null;
    for (final day in _workingDays) {
      if (day.year == requested.year &&
          day.month == requested.month &&
          day.day == requested.day) {
        return day;
      }
    }
    return null;
  }

  /// The next ten working days; Egyptian government offices close on
  /// Fridays and Saturdays.
  List<DateTime> get _workingDays {
    final days = <DateTime>[];
    var cursor = DateTime.now();
    while (days.length < 10) {
      cursor = cursor.add(const Duration(days: 1));
      if (cursor.weekday == DateTime.friday ||
          cursor.weekday == DateTime.saturday) {
        continue;
      }
      days.add(DateTime(cursor.year, cursor.month, cursor.day));
    }
    return days;
  }

  /// Whether this office, day and slot already has an appointment. A
  /// cancelled one does not count: its seat is free again.
  bool _isTaken(String slot) {
    final day = _day;
    if (day == null) return false;
    final appointments =
        ref.watch(appointmentsProvider).valueOrNull ?? const [];
    return slotIsTaken(appointments, officeId: _officeId, day: day, slot: slot);
  }

  String _officeName(AppLocalizations l10n, String officeId) {
    return switch (officeId) {
      'cairo' => l10n.officeCairo,
      'giza' => l10n.officeGiza,
      'alexandria' => l10n.officeAlexandria,
      _ => officeId,
    };
  }

  Future<void> _confirm() async {
    final l10n = AppLocalizations.of(context);
    final day = _day;
    final slot = _timeSlot;
    if (day == null || slot == null) {
      setState(() => _error = l10n.selectDayAndTimeError);
      return;
    }
    setState(() {
      _booking = true;
      _error = null;
    });
    final ServiceAppointment booked;
    try {
      booked = await ref
          .read(appointmentRepositoryProvider)
          .book(
            ServiceAppointment(
              serviceId: widget.service.id,
              officeId: _officeId,
              day: day,
              timeSlot: slot,
            ),
          );
    } on SlotAlreadyBookedException {
      if (!mounted) return;
      ref.invalidate(appointmentsProvider);
      setState(() {
        _booking = false;
        _timeSlot = null;
        _error = l10n.slotAlreadyBookedError;
      });
      return;
    }
    if (!mounted) return;
    ref.invalidate(appointmentsProvider);
    setState(() {
      _booking = false;
      _confirmed = booked;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final theme = Theme.of(context);
    final confirmed = _confirmed;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.bookAppointment)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            widget.service.localizedName(Localizations.localeOf(context)),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 24),
          if (confirmed != null) ...[
            Icon(
              Icons.check_circle_outline,
              size: 48,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.bookingConfirmedTitle,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            _ConfirmationRow(
              label: l10n.confirmationCodeLabel,
              value: confirmed.confirmationCode ?? '',
            ),
            _ConfirmationRow(
              label: l10n.officeLabel,
              value: _officeName(l10n, confirmed.officeId),
            ),
            _ConfirmationRow(
              label: l10n.appointmentDayLabel,
              value: formatDate(confirmed.day, locale, withWeekday: true),
            ),
            _ConfirmationRow(
              label: l10n.timeSlotLabel,
              value: confirmed.timeSlot,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (context) => const MyAppointmentsScreen(),
                ),
              ),
              icon: const Icon(Icons.event_available_outlined),
              label: Text(l10n.viewMyAppointments),
            ),
          ] else ...[
            DropdownButtonFormField<String>(
              initialValue: _officeId,
              decoration: InputDecoration(
                labelText: l10n.officeLabel,
                border: const OutlineInputBorder(),
              ),
              items: [
                for (final id in ServiceAppointment.officeIds)
                  DropdownMenuItem(
                    value: id,
                    child: Text(_officeName(l10n, id)),
                  ),
              ],
              onChanged: (id) {
                if (id != null) setState(() => _officeId = id);
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<DateTime>(
              initialValue: _day,
              decoration: InputDecoration(
                labelText: l10n.appointmentDayLabel,
                border: const OutlineInputBorder(),
              ),
              items: [
                for (final day in _workingDays)
                  DropdownMenuItem(
                    value: day,
                    child: Text(formatDate(day, locale, withWeekday: true)),
                  ),
              ],
              onChanged: (day) => setState(() => _day = day),
            ),
            const SizedBox(height: 16),
            Text(l10n.timeSlotLabel, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            for (final slot in ServiceAppointment.timeSlots)
              ListTile(
                title: Text(slot),
                // A slot already booked at this office on this day is shown
                // but not selectable: hiding it would make the day look
                // emptier than it is.
                enabled: !_isTaken(slot),
                onTap: _isTaken(slot)
                    ? null
                    : () => setState(() => _timeSlot = slot),
                selected: _timeSlot == slot,
                trailing: _isTaken(slot)
                    ? Text(
                        l10n.slotTakenLabel,
                        style: theme.textTheme.labelSmall,
                      )
                    : _timeSlot == slot
                    ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
                    : const Icon(Icons.circle_outlined),
              ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _booking ? null : _confirm,
              child: _booking
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.confirmBookingLabel),
            ),
          ],
        ],
      ),
    );
  }
}

class _ConfirmationRow extends StatelessWidget {
  const _ConfirmationRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text('$label: ', style: theme.textTheme.titleSmall),
          Expanded(child: Text(value, style: theme.textTheme.bodyLarge)),
        ],
      ),
    );
  }
}
