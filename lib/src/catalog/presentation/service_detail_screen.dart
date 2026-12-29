import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khedma/l10n/app_localizations.dart';

import '../../application/data/providers.dart';
import '../../application/presentation/application_screen.dart';
import '../../appointments/presentation/booking_screen.dart';
import '../domain/gov_service.dart';
import 'money_format.dart';

class ServiceDetailScreen extends ConsumerWidget {
  const ServiceDetailScreen({super.key, required this.service});

  final GovService service;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          _DraftNotice(service: service),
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

/// Tells the citizen they already started this application, and lets them
/// continue it or throw it away.
///
/// The draft was only visible if they happened to open the form again, which
/// is the one thing someone who left mid-form is least likely to do. Both
/// actions belong to them: continuing keeps their work, discarding is theirs
/// to choose.
class _DraftNotice extends ConsumerWidget {
  const _DraftNotice({required this.service});

  final GovService service;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final draft = ref.watch(draftProvider(service.id)).valueOrNull;
    if (draft == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        color: theme.colorScheme.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.draftExistsTitle,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ApplicationScreen(service: service),
                  ),
                ),
                child: Text(l10n.continueDraft),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: () => _confirmDiscard(context, ref, l10n),
                  child: Text(l10n.discardDraft),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDiscard(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.discardDraft),
        content: Text(l10n.discardDraftBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.keepDraft),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.discardDraft),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(applicationRepositoryProvider).deleteDraft(service.id);
    ref.invalidate(draftProvider(service.id));
  }
}
