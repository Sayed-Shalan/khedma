# ADR 0004: What an application keeps on the device

- Status: accepted
- Date: 2026-12-19

## Context

Applications are the one part of Khedma where the citizen types something of
their own: name, national ID, phone, a service, a day. Everything about them
lives on the device in `shared_preferences`, because there is no backend in this
demo and pretending otherwise would be a lie about what the app can do.

Three questions kept coming up as features landed: what counts as a draft, what
survives a submission, and what a second application starts from.

## Decision

- **A draft is per service.** The key is scoped by `serviceId`, so starting a
  passport application does not overwrite the driving-licence form the citizen
  half-filled yesterday. Drafts are written on every field change, not on a save
  button: a citizen who closes the app mid-form should find the form as they
  left it.
- **Submission keeps the application, drops the draft.** A submitted application
  moves to the tracking list with a reference number and a submission time; its
  draft key is deleted, because keeping both would resurrect a completed form as
  an editable draft.
- **A new application starts from the last one.** The name, national ID and
  phone do not change between applications, so the form prefills from the most
  recent submission when the service has no draft, and says so above the fields.
  The citizen is told why the values are there and is expected to change what
  differs.
- **A draft outranks the prefill.** If both exist, the draft is what the citizen
  was in the middle of, and that is the more recent intent.
- **Corrupt state reads as empty, never as an error.** A JSON payload that no
  longer parses is cleared and treated as "nothing saved". A form that cannot be
  opened because of a stale key is worse than a form that starts empty.

## Consequences

- A citizen can leave and come back without losing work, and can apply for a
  second service without retyping their identity.
- Nothing is shared across devices and nothing is backed up: uninstalling the
  app loses the tracking list. For a demo that is the honest limit, and the ADR
  says so rather than implying a sync that does not exist.
- The prefill is a convenience, not a validation: the national ID and phone are
  still checked on submit, so a stale prefill cannot slip through.
- Preferences are the storage, which means one key namespace shared with the
  language choice and the appointment list; each feature owns its keys and
  nothing else writes them.

## Alternatives considered

- **A local database (drift/sqflite).** Right for a growing record set, heavy
  for three small keys, and it would add a migration story to an app whose data
  is disposable.
- **Keep the draft after submission.** Lets a citizen re-submit the same
  application by accident and confuses the tracking list, which is the record
  that matters.
- **Never prefill.** Safest for a shared device, but it makes every application
  retype the same three fields, and the screen is behind the device's own lock
  either way.
