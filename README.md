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

## Screenshots

Rendered from the app itself at 1080x2160, in both languages. Arabic is the
default and lays the whole shell out right-to-left; English is a first-class
second language, not a translation layer.

| | Arabic | English |
| --- | --- | --- |
| Catalog | ![Catalog in Arabic](docs/screenshots/catalog_ar.png) | ![Catalog in English](docs/screenshots/catalog_en.png) |
| Service detail | ![Service detail in Arabic](docs/screenshots/service_detail_ar.png) | ![Service detail in English](docs/screenshots/service_detail_en.png) |
| Application form | ![Application form in Arabic](docs/screenshots/application_ar.png) | ![Application form in English](docs/screenshots/application_en.png) |
| Application details | ![Application details in Arabic](docs/screenshots/application_detail_ar.png) | ![Application details in English](docs/screenshots/application_detail_en.png) |
| Appointment booking | ![Booking in Arabic](docs/screenshots/booking_ar.png) | ![Booking in English](docs/screenshots/booking_en.png) |
| My appointments | ![My appointments in Arabic](docs/screenshots/my_appointments_ar.png) | ![My appointments in English](docs/screenshots/my_appointments_en.png) |
| Cancelled appointment | ![Cancelled appointment in Arabic](docs/screenshots/my_appointments_cancelled_ar.png) | ![Cancelled appointment in English](docs/screenshots/my_appointments_cancelled_en.png) |

Regenerate them after a UI change:

```sh
flutter test tool/screenshots_test.dart --update-goldens
```

That test lives outside `test/` on purpose: it produces documentation rather
than asserting anything, so CI does not compare pixels. It loads the real
Roboto and Noto Kufi Arabic fonts, because the test binding otherwise draws
every glyph as a placeholder box.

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
- **A full service journey, offline.** Browse the catalog, submit an
  application with a draft that survives the app being killed, book an office
  appointment, and find the confirmation code again later. Everything is
  stored on device behind repository interfaces a real backend would replace.
- **Booking that behaves like a booking.** One seat per office, day and slot;
  a slot held by a cancelled appointment is free again, so cancelling does not
  lock a citizen out of the hour they gave up; confirmation codes are unique,
  because the code is the only handle cancellation has. The rule lives in one
  function that both the screen and the repository ask, so the greyed-out slot
  and the refused booking cannot disagree. See
  [ADR 0005](docs/adr/0005-office-and-slot-availability.md).
- **One numeral system per screen.** Fees and dates use Western digits in
  Arabic too, matching Egyptian official documents, so no screen mixes
  `١٠ ديسمبر` with `5,000 جنيه`.
- **The same engineering bar as a production app:** clean layering, Riverpod
  state, Conventional Commits, feature branches, PRs, green CI on every
  merge.

## Architecture

```
lib/
  main.dart
  l10n/                      # Arabic template ARB + English, generated code
  src/
    app.dart                 # locale resolution, theme, RTL baseline
    core/format/             # date formatting with a single numeral policy
    catalog/                 # services: model, fake repository, list, detail
    application/             # multi-step form, drafts, submission tracking
    appointments/            # booking, confirmation code, my appointments
test/
  accessibility_test.dart    # guideline audits for every screen, both locales
  ...                        # unit and widget tests next to the code they cover
tool/
  screenshots_test.dart      # renders docs/screenshots (not part of CI)
docs/
  adr/                       # architecture decision records
  screenshots/               # images used by this README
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
- [ADR 0003: Persisted language choice](docs/adr/0003-persisted-language-choice.md)
- [ADR 0004: On-device application state](docs/adr/0004-on-device-application-state.md)
- [ADR 0005: Office and slot availability](docs/adr/0005-office-and-slot-availability.md)

## Status

Active development, default branch kept green. Built so far: catalog and
search, multi-step application with draft persistence, submission tracking
with reference numbers, office appointment booking with availability rules and
confirmation codes, a persisted language choice, and accessibility audits on
every screen in both locales. Booking and application state are covered by
widget tests that drive the real screens, not only the repositories behind
them.

## License

[MIT](LICENSE)
