# ADR 0001: Arabic-first localization and RTL as the baseline

- Status: accepted
- Date: 2026-12-02

## Context

Government service apps in Egypt and the Gulf are usually built in English
(or LTR) first and "localized" into Arabic later. The result is predictable:
mirrored layouts that miss details, Arabic strings clipped by LTR
assumptions, mixed direction in the same line, and screen readers stumbling
over unlabeled widgets. The people most dependent on these services are the
ones the adaptation serves worst.

## Decision

Arabic is the baseline, not a translation:

- The template ARB file is Arabic (`app_ar.arb`); English is the secondary
  catalog. New strings are written in Arabic first.
- The app resolves any non-English device locale to Arabic.
- Layout is RTL by construction: tests assert the text direction and fail
  if a screen regresses to LTR.
- Content that is data (service names, descriptions, document lists) lives
  per-language in the model, not in the string catalog, because it will come
  from a content API.
- Amounts are formatted with Western Arabic digits and locale grouping,
  matching how Egyptian official receipts actually print them. Digit-style
  purity would look correct and read wrong.

## Consequences

- Every new screen starts RTL; English LTR is the adaptation that must
  prove itself, not the other way around.
- Two locales in every widget test touching text. Accepted as a fixed cost.
- Search must match both languages because users mix them.

## Alternatives considered

- **English-first with Arabic l10n.** Rejected: it is exactly the failure
  mode this project exists to demonstrate against.
- **System locale with no opinion.** Rejected for the demo: the app's
  promise is that an Arabic speaker gets a first-class experience by
  default.
