# ADR 0002: Accessibility as a test-covered requirement

- Status: accepted
- Date: 2026-12-02

## Context

Accessibility in mobile apps is usually a manual audit done once, late, or
never. Screen reader support decays silently because nothing fails when it
breaks.

## Decision

Accessibility behaviors are tested like features:

- Each service card is a single semantic button whose label carries the
  service name, fee, duration and the open hint. Widget tests find cards by
  their semantic label, so stripping the Semantics wrapper fails the build.
- Visual rows inside a card are `ExcludeSemantics`: a screen reader user
  hears one coherent statement, not five fragments.
- Touch targets never go below 48dp.
- A widget test renders the catalog at 2x text scale and fails on any
  layout exception, the cheapest possible guard against clipped text.
- Decorative icons are excluded from the semantic tree; functional icons
  carry labels from the localization catalog.

## Consequences

- Accessibility regressions are CI failures, not review comments.
- Some duplication between visual layout and semantic labels is accepted;
  the semantic label is written for an ear, the layout for an eye.

## Explicit non-goals (for now)

- Full WCAG contrast audit of the theme.
- Switch control and voice control testing on device.
