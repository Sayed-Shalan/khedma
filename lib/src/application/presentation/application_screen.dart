import 'package:flutter/material.dart';
import 'package:khedma/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/domain/gov_service.dart';
import '../data/providers.dart';
import '../domain/service_application.dart';

/// Three-step application flow: details, review, confirmation. The draft is
/// saved on every change and restored on re-entry.
class ApplicationScreen extends ConsumerStatefulWidget {
  const ApplicationScreen({super.key, required this.service});

  final GovService service;

  @override
  ConsumerState<ApplicationScreen> createState() => _ApplicationScreenState();
}

class _ApplicationScreenState extends ConsumerState<ApplicationScreen> {
  final _nameController = TextEditingController();
  final _nationalIdController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _inReview = false;
  bool _submitting = false;
  bool _draftRestored = false;
  bool _prefilledFromLastApplication = false;
  ServiceApplication? _submitted;

  @override
  void initState() {
    super.initState();
    _restoreDraft();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nationalIdController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _restoreDraft() async {
    final repository = ref.read(applicationRepositoryProvider);
    final draft = await repository.loadDraft(widget.service.id);
    if (!mounted) return;
    if (draft != null) {
      setState(() {
        _nameController.text = draft.fullName;
        _nationalIdController.text = draft.nationalId;
        _phoneController.text = draft.phone;
        _draftRestored = true;
      });
      return;
    }
    // No draft for this service, but the citizen has applied before: start
    // from the details they already gave rather than an empty form.
    final last = await repository.lastApplicantDetails();
    if (last == null || !mounted) return;
    setState(() {
      _nameController.text = last.fullName;
      _nationalIdController.text = last.nationalId;
      _phoneController.text = last.phone;
      _prefilledFromLastApplication = true;
    });
  }

  void _saveDraft() {
    ref
        .read(applicationRepositoryProvider)
        .saveDraft(
          ServiceApplication(
            serviceId: widget.service.id,
            fullName: _nameController.text,
            nationalId: _nationalIdController.text,
            phone: _phoneController.text,
            status: ApplicationStatus.draft,
          ),
        );
  }

  String? _validate(AppLocalizations l10n) {
    if (_nameController.text.trim().isEmpty) return l10n.requiredFieldError;
    if (!ServiceApplication.nationalIdPattern.hasMatch(
      _nationalIdController.text.trim(),
    )) {
      return l10n.nationalIdError;
    }
    if (!ServiceApplication.phonePattern.hasMatch(
      _phoneController.text.trim(),
    )) {
      return l10n.phoneError;
    }
    return null;
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    final submitted = await ref
        .read(applicationRepositoryProvider)
        .submit(
          ServiceApplication(
            serviceId: widget.service.id,
            fullName: _nameController.text.trim(),
            nationalId: _nationalIdController.text.trim(),
            phone: _phoneController.text.trim(),
            status: ApplicationStatus.draft,
          ),
        );
    if (mounted) {
      setState(() {
        _submitting = false;
        _submitted = submitted;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);

    if (_submitted != null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.service.localizedName(locale))),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_outline, size: 64),
              const SizedBox(height: 16),
              Text(
                l10n.applicationSubmittedTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                '${l10n.referenceNumberLabel}: '
                '${_submitted!.referenceNumber}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.service.localizedName(locale))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_draftRestored)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Semantics(
                liveRegion: true,
                child: Text(l10n.draftRestoredMessage),
              ),
            ),
          if (_prefilledFromLastApplication)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Semantics(
                liveRegion: true,
                child: Text(l10n.prefilledFromLastApplication),
              ),
            ),
          if (!_inReview) ...[
            _LabeledField(
              label: l10n.fullNameLabel,
              controller: _nameController,
              onChanged: (_) => _saveDraft(),
            ),
            _LabeledField(
              label: l10n.nationalIdLabel,
              controller: _nationalIdController,
              keyboardType: TextInputType.number,
              onChanged: (_) => _saveDraft(),
            ),
            _LabeledField(
              label: l10n.phoneLabel,
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              onChanged: (_) => _saveDraft(),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () {
                final error = _validate(l10n);
                if (error != null) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(error)));
                  return;
                }
                setState(() => _inReview = true);
              },
              child: Text(l10n.nextLabel),
            ),
          ] else ...[
            Text(
              l10n.reviewTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _ReviewRow(
              label: l10n.serviceLabel,
              value: widget.service.localizedName(locale),
            ),
            _ReviewRow(label: l10n.fullNameLabel, value: _nameController.text),
            _ReviewRow(
              label: l10n.nationalIdLabel,
              value: _nationalIdController.text,
            ),
            _ReviewRow(label: l10n.phoneLabel, value: _phoneController.text),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _submitting
                        ? null
                        : () => setState(() => _inReview = false),
                    child: Text(l10n.backLabel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _submitting ? null : _submit,
                    child: _submitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.submitLabel),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.controller,
    this.keyboardType,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelLarge),
          Text(value, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}
