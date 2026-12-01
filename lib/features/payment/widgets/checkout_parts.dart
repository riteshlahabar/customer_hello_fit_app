import 'package:flutter/material.dart';

import '../../../core/dates/hf_date.dart';

import '../../../core/theme/tokens.dart';
import '../../booking/data/booking_detail_models.dart';
import '../../profile/data/profile_models.dart';
import '../../profile/edit_profile_screen.dart';

/// Page 22's three cards: the booking, who is paying, and the bill.

/// `.card` — the shell all three share.
class CheckoutCard extends StatelessWidget {
  const CheckoutCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: HFColors.cardFill,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: HFColors.cardBorder),
      ),
      child: child,
    );
  }
}

/// The design's "🏋 Personal Training with Arjun · Wed, 11 Nov 2026 · 08:30 AM
/// · 60 min" strip, in `dd-mm-yyyy` (rule 4).
///
/// A package has more than one session, so the first session dates the
/// booking and the count says how many follow — the design assumes one.
class CheckoutBookingCard extends StatelessWidget {
  const CheckoutBookingCard({super.key, required this.booking});

  final BookingDetail booking;

  @override
  Widget build(BuildContext context) {
    final session = booking.sessions.isEmpty ? null : booking.sessions.first;
    final date = session?.sessionDate;
    final provider = session?.instructorName;

    final line = [
      if (date != null) HfDate.format(date),
      if (session != null) session.slotLabel,
      '${booking.durationMin} min',
      if (booking.sessions.length > 1) '${booking.sessions.length} sessions',
    ].join(' · ');

    return CheckoutCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            provider == null
                ? booking.serviceName
                : '${booking.serviceName} with $provider',
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: HFColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            line,
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 9,
              height: 1.5,
              color: HFColors.muted,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Booking ${booking.code}',
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: .5,
              color: HFColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Name, email and mobile as facts, with `Edit` going to page 41 — the only
/// screen that can actually change them.
class CheckoutContactCard extends StatelessWidget {
  const CheckoutContactCard({super.key, required this.profile});

  final CustomerProfile? profile;

  @override
  Widget build(BuildContext context) {
    if (profile == null) {
      return const CheckoutCard(
        child: Text(
          'Loading your details…',
          style: TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 10,
            color: HFColors.muted,
          ),
        ),
      );
    }

    final rows = <(String, String)>[
      ('Full name', profile!.name),
      ('Email address', profile!.email ?? 'Not added'),
      ('Mobile number', profile!.mobile),
    ];

    return CheckoutCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (label, value) in rows) _Fact(label: label, value: value),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () => EditProfileScreen.push(context, profile!),
            child: const Text(
              'EDIT MY DETAILS',
              style: TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: HFColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: HFColors.labelInk,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 10,
              color: HFColors.bodyMuted,
            ),
          ),
        ],
      ),
    );
  }
}
