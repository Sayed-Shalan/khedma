# ADR 0003: A persisted language choice

- Status: accepted
- Date: 2026-12-11

## Context

Khedma ships Arabic and English as two first-class languages (ADR 0001), and
until now the language came from the device: `localeResolutionCallback` read
the device locale on every launch. That is the right default for a
government-services app, where the citizen's phone is already set to the
language they read, but it is not the whole story. A citizen whose phone is in
English may still want the service catalogue in Arabic, and having to change
the phone's system language to do it is a poor trade.

The switch also has to be remembered. A language choice that resets on every
launch is worse than no switch at all, because it looks like a bug.

## Decision

- **Two sources, one order.** `KhedmaApp` uses the stored choice when there is
  one and the device locale otherwise. The stored value is `null` when the
  citizen has never chosen, which is distinct from choosing the language the
  device already uses.
- **Read before the first frame.** `main()` awaits `SharedPreferences.getInstance()`
  once and overrides `sharedPreferencesProvider` with it. `LocaleController`
  then reads the stored key synchronously in `build`. An async read would paint
  the app in the device language and flip it a frame later, which is the same
  flash of wrong language the whole feature exists to avoid.
- **One key, one writer.** The choice lives under `khedma_locale` and is
  written only by `LocaleController.setLocale`, which also clears the key when
  the citizen returns to the device default. Repositories keep their own keys;
  nothing else touches this one.
- **The menu offers three choices**: device language, العربية, English. The
  menu's items are localized, and the tooltip is a real label, so the control
  is usable with a screen reader.
- **Tests override the store, never the platform channel.** Widget and
  accessibility tests build an instance from `SharedPreferences.setMockInitialValues`,
  which keeps them deterministic and fast.

## Consequences

- The choice survives relaunches and process death, which is what makes the
  control worth having.
- A stored choice wins over the device language, including after the citizen
  changes their phone's language. That is the intended behaviour for an
  explicit choice, and the "device language" item is the way back.
- The whole shell follows the locale: direction, alignment, and the strings.
  Nothing about the choice is per-screen, so a new screen inherits it.
- `KhedmaApp` now needs a `ProviderScope` with the preferences provider, which
  is why every test harness overrides it explicitly instead of relying on a
  default.

## Alternatives considered

- **Store the choice in a settings table with the other user data.** There is
  no settings screen yet and no database; `shared_preferences` is the right
  size for one key.
- **Read the stored value asynchronously and show a splash.** A splash screen
  to avoid a one-frame flash is a worse experience than the flash for an app
  that opens straight into the catalogue.
- **Offer only the two languages, no "device language" item.** Removing it
  would strand a citizen who once chose English on an Arabic phone with no way
  back to automatic behaviour.
