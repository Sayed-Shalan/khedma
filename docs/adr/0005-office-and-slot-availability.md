# ADR 0005: Office and slot availability

- Status: accepted
- Date: 2026-12-21

## Context

Booking is a seat at a government office, for one service, on one day, in one
hourly slot. The app stores appointments on the device and simulates the
booking call behind `AppointmentRepository`, so it has to answer "is this seat
free?" itself.

That question was answered in two places: `LocalAppointmentRepository.book`
refused a slot that was already held, and `BookingScreen._isTaken` greyed out
the same slot in the list. Two copies of a rule drift, and these had: neither
copy looked at whether the appointment holding the seat had been cancelled. A
citizen who cancelled an appointment could not book that slot again, in either
place, for the rest of the day.

Two smaller questions sit next to it: what makes a slot "held", and what makes
a confirmation code safe to hand out.

## Decision

- **One definition, asked by both sides.** `slotIsTaken` in the appointment
  domain is the only rule for a held seat. The repository uses it to refuse a
  booking; the booking screen uses it to render the slot list. They cannot
  disagree because there is nothing to disagree with.
- **A cancelled appointment does not hold its seat.** The citizen who cancelled
  is not coming, so the seat is free. Cancelling has to give the slot back, or
  the app punishes the person who used it correctly.
- **Availability is derived, not stored.** The list of appointments is the
  source of truth; no separate "free slots" table exists to fall out of step
  with it. With the local repository that is the whole store, and a remote one
  would return the same list.
- **Slots are fixed by the office day.** `09:00`-`14:00`, hourly, from
  `ServiceAppointment.timeSlots`. Capacity is one seat per office, day and slot
  regardless of service: the office has one window for that hour.
- **Confirmation codes are unique within the store.** The code is the only
  handle cancellation has, so a repeated code would cancel whichever
  appointment was found first, which may not be the citizen's. Generation
  retries against the codes already stored instead of trusting six digits to
  be enough.

## Consequences

- Cancelling and rebooking the same slot works, which is the case a citizen
  hits most often: plans change, the appointment does not.
- The list keeps cancelled appointments visible. They are history the citizen
  may want, and they no longer block anything, so there is no reason to delete
  them.
- "Free" is computed per rebuild from the stored list. That is cheap at this
  size and honest at any size; a real backend would return availability with
  the booking call and the screen would show what the server said.
- The uniqueness retry is bounded. If 32 attempts all collide the booking
  throws rather than handing out a duplicate code, which is a bug worth
  surfacing, not a case to paper over.

## Alternatives considered

- **Hide taken slots entirely.** Makes the day look emptier than it is, and the
  citizen cannot tell a full morning from a short one.
- **Capacity per service.** Would let a passport desk and an ID desk share one
  hour. Wrong model for a single-window office, and it would need a server to
  arbitrate the shared seat anyway.
- **Delete a cancelled appointment instead of marking it.** Loses the record of
  what was booked and cancelled, and gives no way to show a cancellation in the
  list.
