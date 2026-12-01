import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_result.dart';
import '../../../core/providers.dart';
import '../../payment/checkout_screen.dart';
import '../bookings_controller.dart';
import '../data/booking_repository.dart';
import 'booking_draft.dart';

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
      );

  if (!context.mounted) return;

  switch (result) {
    case ApiSuccess(:final data):
      ref.read(bookingDraftProvider.notifier).clear();
      for (final filter in BookingFilter.values) {
        ref.invalidate(bookingsProvider(filter));
      }
      ref.invalidate(bookingsProvider(null));

      // The flow's three screens come off the stack: the booking exists now,
      // and going "back" into a picker for it would offer an edit no route
      // supports.
      Navigator.of(context).popUntil((route) => route.isFirst);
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
      await CheckoutScreen.push(context, data.id);

    case ApiFailure(:final message):
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 4)),
      );
  }
}
