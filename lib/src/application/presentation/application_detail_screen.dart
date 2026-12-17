import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:khedma/l10n/app_localizations.dart';

import '../../catalog/domain/gov_service.dart';
import '../../core/format/app_date_format.dart';
import '../domain/service_application.dart';

/// One submitted application, in full.
///
/// The tracking list has room for a reference number and a status; a citizen
/// following up by phone needs the whole submission in front of them, with the
/// reference number easy to copy and the national ID partly hidden so the
/// screen can be shown to someone without exposing all of it.
class ApplicationDetailScreen extends StatelessWidget {
  const ApplicationDetailScreen({
    super.key,
    required this.application,
    this.service,
  });

  final ServiceApplication application;
  final GovService? service;

  /// Egyptian national ID with the middle digits hidden: enough for the
  /// citizen to recognise their own number, not enough to be a full copy.
  static String maskNationalId(String value) {
    if (value.length < 11) return value;
    return '${value.substring(0, 7)}••••'
        '${value.substring(value.length - 4)}';
  }

  /// The masked ID as it should be shown.
  ///
  /// Digits are a weak-directional run and the bullets between them are
  /// neutral, so inside an Arabic paragraph the bidi algorithm swaps the two
  /// digit groups and the number reads backwards. An LTR isolate pins the
  /// order without affecting the paragraph around it.
  static String displayNationalId(String value) =>
      '\u2066${maskNationalId(value)}\u2069';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final name = service?.localizedName(locale) ?? application.serviceId;
    final reference = application.referenceNumber ?? '-';
    final submitted = application.submittedAt == null
        ? null
        : formatDate(application.submittedAt!, locale.languageCode);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.applicationDetailTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(name, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Chip(label: Text(l10n.statusUnderReview)),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.referenceNumberLabel,
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: 4),
                        SelectableText(
                          reference,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy_all_outlined),
                    tooltip: l10n.copyReference,
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: reference));
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.referenceCopied)),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          if (submitted != null) ...[
            const SizedBox(height: 8),
            Text(
              '${l10n.submittedOnLabel}: $submitted',
              style: theme.textTheme.bodyMedium,
            ),
          ],
          const Divider(height: 32),
          Text(l10n.submittedDetailsTitle, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          _DetailRow(label: l10n.fullNameLabel, value: application.fullName),
          _DetailRow(label: l10n.phoneLabel, value: application.phone),
          _DetailRow(
            label: l10n.nationalIdLabel,
            value: displayNationalId(application.nationalId),
          ),
          const Divider(height: 32),
          Text(l10n.nextStepLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Text(
            l10n.nextStepBody(application.phone),
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
