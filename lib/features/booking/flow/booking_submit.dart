import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_result.dart';
import '../../../core/providers.dart';
import '../../payment/checkout_screen.dart';
import '../../questionnaire/data/question_models.dart';
import '../../questionnaire/presentation/after_booking_screen.dart';
import '../../questionnaire/presentation/questionnaire_providers.dart';
import '../bookings_controller.dart';
import '../data/booking_repository.dart';
import 'booking_draft.dart';
import 'booking_flow_providers.dart';

/// `POST /app/customer/bookings` — the one write the whole flow exists for,
/// and the first call in this app that reaches §3.6.
///
/// **The slot is re-validated inside the server's transaction**, so a start
/// time taken while the customer was reviewing fails here rather than
/// double-booking; the server's own message is what the customer reads.
///
/// `instructorId` makes it a DIRECT request the provider accepts or rejects
/// (§4.7, already live on the API and on the trainer app's pages 33/34).
/// Omitted — when the flow did not start from a trainer profile — the booking
/// falls to the ranked auto-assign cascade.
///
/// **It lands on page 22 Checkout** (28-11-2026), which is where §3.7 takes
/// over: the booking is created PENDING_PAYMENT and only a settled payment
/// offers its sessions to a provider for §4.7. Page 25 Booking Success is the
/// end of that leg, not of this one.
Future<void> submitBooking(BuildContext context, WidgetRef ref) async {
  final draft = ref.read(bookingDraftProvider);
  final address = draft?.address;
  final date = draft?.date;
  final slot = draft?.slot;

  if (draft == null || address == null || date == null || slot == null) return;

  // The BEFORE_TRAINER answers given for this service, if any.
  final before = ref
      .read(beforeTrainerAnswersProvider.notifier)
      .forService(draft.serviceId);

  final result = await ref
      .read(bookingRepositoryProvider)
      .create(
        serviceId: draft.serviceId,
        addressId: address.id,
        sessionDate: date,
        fromMinute: slot.fromMinute,
        toMinute: slot.toMinute,
        instructorId: draft.instructorId,
        // The package the flow started on. `participantCount` must be its own
        // `persons` or the DTO refuses the create.
        packageId: draft.packageId,
        sessionCount: draft.sessionCount,
        participantCount: draft.persons,
        couponCode: draft.couponCode,
        answers: [...?before?.answers.map((a) => a.toJson())],
      );

  if (!context.mounted) return;

  switch (result) {
    case ApiSuccess(:final data):
      ref.read(bookingDraftProvider.notifier).clear();
      ref.read(beforeTrainerAnswersProvider.notifier).clear();
      for (final filter in BookingFilter.values) {
        ref.invalidate(bookingsProvider(filter));
      }
      ref.invalidate(bookingsProvider(null));

      // Read before the pop: this screen's `ref` goes with it.
      final askAfter = await _hasAfterBookingQuestions(ref);
      if (!context.mounted) return;
      final nav = Navigator.of(context);

      // The flow's three screens come off the stack: the booking exists now,
      // and going "back" into a picker for it would offer an edit no route
      // supports.
      nav.popUntil((route) => route.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Booking ${data.code} created. Payment next.'),
          duration: const Duration(seconds: 3),
        ),
      );

      // **Checkout, not the booking detail** (28-11-2026). The booking lands
      // PENDING_PAYMENT holding the slot, and §3.7's settlement is what
      // releases its sessions to a provider for §4.7 — so stopping on page 29
      // left a request nobody was ever offered. Page 22 is the next step; the
      // booking is still in My Bookings with its own Pay Now if the customer
      // backs out here.
      //
      // **AFTER_BOOKING questions first** (client, 10-12-2026), skippable
      // (`q?`), and they hand on to Checkout either way.
      Widget checkout() => CheckoutScreen(bookingId: data.id);
      await nav.push(
        MaterialPageRoute<void>(
          builder: (_) => askAfter
              ? AfterBookingScreen(
                  bookingId: data.id,
                  categoryId: draft.categoryId,
                  next: checkout,
                )
              : checkout(),
        ),
      );

    case ApiFailure(:final code, :final details, :final message):
      if (_timeRefused(code, details)) {
        ref.read(bookingDraftProvider.notifier).clearSlot();
        ref.invalidate(bookingSlotsProvider);
        ref.invalidate(bookingOpenDatesProvider);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 4)),
      );
  }
}

/// Whether the server refused the time itself: 409 for a slot somebody took,
/// or a plain 400 when the trainer is not open for one of the sessions. A 400
/// about a field of the request carries `details`.
bool _timeRefused(String code, Object? details) =>
    code == ApiErrorCode.duplicateResource ||
    (code == ApiErrorCode.validationFailed && details == null);

/// Whether there is an AFTER_BOOKING set to ask. A failed read still shows
/// the screen, which offers its own retry and a skip.
Future<bool> _hasAfterBookingQuestions(WidgetRef ref) async {
  try {
    final questions = await ref.read(
      questionsProvider(QuestionStage.afterBooking).future,
    );
    return questions.isNotEmpty;
  } catch (_) {
    return true;
  }
}
