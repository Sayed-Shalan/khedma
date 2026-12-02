# Khedma

An Arabic-first, accessibility-first government services app for Flutter.

[![ci](https://github.com/Sayed-Shalan/khedma/actions/workflows/ci.yml/badge.svg)](https://github.com/Sayed-Shalan/khedma/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Khedma (خدمة, "service") is a portfolio-grade reference app. It starts from
a simple observation: government apps in the region are built LTR-first and
adapted to Arabic later, and the adaptation shows. This project does the
opposite: Arabic and RTL are the baseline, English is the adaptation, and
accessibility is enforced by tests, not by intention.

It uses a realistic Egyptian service catalog behind a repository interface
with a fake implementation. No real government data, no backend, no
payments.

## What it demonstrates

- **Arabic-first localization.** The template string catalog is Arabic;
  English is secondary. ICU plural rules are exercised in Arabic
  (`يوم واحد` / `يومان` / `أيام` / `يومًا`), which is where most Arabic
  localizations quietly break.
- **RTL as the tested baseline.** Widget tests assert the text direction of
  every screen, so an accidental LTR regression fails CI.
- **Accessibility with teeth.** Each service card is one semantic button
  whose label carries name, fee and duration; visual fragments are excluded
  from the semantic tree; a test renders at 2x text scale and fails on
  overflow. See [ADR 0002](docs/adr/0002-accessibility-model.md).
- **Bilingual data modeling.** Service content is data (Arabic and English
  fields on the model), because it would come from a content API; UI chrome
  is localized strings. Search matches both languages.
- **The same engineering bar as a production app:** clean layering, Riverpod
  state, Conventional Commits, feature branches, PRs, green CI on every
  merge.

## Architecture

```
lib/
  main.dart
  src/
    app.dart                 # locale resolution, theme, RTL baseline
    catalog/
      domain/                # GovService, ServiceRepository (interface)
      data/                  # FakeServiceRepository, Riverpod providers
      presentation/          # catalog list, service detail, fee formatting
```

Decisions are recorded in [docs/adr](docs/adr).

## Getting started

```sh
flutter pub get
flutter test
flutter run
```

The app boots in Arabic regardless of device locale unless the device is set
to English; that is deliberate ([ADR 0001](docs/adr/0001-arabic-first-rtl.md)).

## Documentation

- [ADR 0001: Arabic-first localization and RTL as the baseline](docs/adr/0001-arabic-first-rtl.md)
- [ADR 0002: Accessibility as a test-covered requirement](docs/adr/0002-accessibility-model.md)

## Status

Active development. Screenshots land with the first visual milestone; the
default branch is kept green.

## License

[MIT](LICENSE)
