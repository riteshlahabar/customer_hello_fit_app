import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_result.dart';
import '../../../core/network/no_auto_retry.dart';
import '../../../core/providers.dart';
import '../data/booking_models.dart';
import 'booking_draft.dart';

/// The flow's two reads. Both watch [bookingDraftProvider], so answering an
/// earlier screen re-queries instead of the screen having to refresh itself.
class BookingFlowFailed implements Exception {
  const BookingFlowFailed(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Page 19's start-time grid — `GET /app/customer/slots`.
///
/// **It is computed server-side against the service, the day, the address and
/// (when the customer chose one) the provider.** The app must not filter or
/// invent slots: the window depends on the provider's availability, travel
/// time to that address and the booking buffer, none of which the app holds.
///
/// Null while the draft has no day or address yet, so page 19 can draw its
/// calendar before anything is picked.
final bookingSlotsProvider = FutureProvider.autoDispose<List<SessionSlot>>((
  ref,
) async {
  final draft = ref.watch(bookingDraftProvider);
  final date = draft?.date;
  final address = draft?.address;

  if (draft == null || date == null || address == null) {
    return const [];
  }

  final result = await ref
      .watch(bookingRepositoryProvider)
      .slots(
        serviceId: draft.serviceId,
        date: date,
        addressId: address.id,
        instructorId: draft.instructorId,
        packageId: draft.packageId,
      );

  return switch (result) {
    ApiSuccess(:final data) => data,
    ApiFailure(:final message) => throw BookingFlowFailed(message),
  };
}, retry: noAutoRetry);

/// Page 19's selectable days — `GET /app/customer/slots/dates`.
///
/// A day outside this set is greyed out (client, 15-12-2026): the trainer has
/// no availability for it, or for a later session of the package. Selecting
/// only what the request needs keeps a tap on a day from asking again.
///
/// No `noAutoRetry`: page 19 asks `hasError`, which is true from the first
/// failure, so its message is up while Riverpod tries again behind it.
final bookingOpenDatesProvider = FutureProvider.autoDispose<Set<DateTime>>((
  ref,
) async {
  final ask = ref.watch(
    bookingDraftProvider.select(
      (draft) => (
        serviceId: draft?.serviceId,
        packageId: draft?.packageId,
        instructorId: draft?.instructorId,
        addressId: draft?.address?.id,
      ),
    ),
  );
  final (:serviceId, :packageId, :instructorId, :addressId) = ask;
  if (serviceId == null || addressId == null) return const {};

  final result = await ref
      .watch(bookingRepositoryProvider)
      .openDates(
        serviceId: serviceId,
        addressId: addressId,
        instructorId: instructorId,
        packageId: packageId,
      );

  return switch (result) {
    ApiSuccess(:final data) => data,
    ApiFailure(:final message) => throw BookingFlowFailed(message),
  };
});

/// Page 20's price block — `POST /app/customer/bookings/quote`, which creates
/// nothing.
///
/// The breakup is the server's, never the screen's: tax, travel charge and the
/// coupon discount are policy, and a total the app computed could disagree
/// with what `POST /bookings` then charges.
final bookingQuoteProvider = FutureProvider.autoDispose<BookingQuote>((
  ref,
) async {
  final draft = ref.watch(bookingDraftProvider);
  if (draft == null) throw const BookingFlowFailed('No booking in progress.');

  // **The package is part of the price** (28-11-2026). Quoting without it
  // priced one session for one person at the full rate, so page 20 showed a
  // figure the create then disagreed with. `participantCount` may only be the
  // package's own `persons` — anything else is a 400.
  final result = await ref
      .watch(bookingRepositoryProvider)
      .quote(
        serviceId: draft.serviceId,
        packageId: draft.packageId,
        sessionCount: draft.sessionCount,
        participantCount: draft.persons,
        couponCode: draft.couponCode,
      );

  return switch (result) {
    ApiSuccess(:final data) => data,
    ApiFailure(:final message) => throw BookingFlowFailed(message),
  };
}, retry: noAutoRetry);
