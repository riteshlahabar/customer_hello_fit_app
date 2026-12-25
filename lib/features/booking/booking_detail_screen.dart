import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/hf_date.dart';
import '../../core/network/api_result.dart';
import '../../core/providers.dart';
import '../../core/theme/tokens.dart';
import '../questionnaire/presentation/widgets/questionnaire_prompt.dart';
import 'bookings_controller.dart';
import 'data/booking_detail_models.dart';
import 'widgets/booking_detail_failed.dart';
import 'widgets/booking_detail_parts.dart';
import 'widgets/booking_money_block.dart';
import 'widgets/refresh_on_return.dart';
import 'widgets/session_code_card.dart';

/// `GET /app/customer/bookings/:id`, for one booking.
final bookingDetailProvider = FutureProvider.family<BookingDetail, String>((
  ref,
  id,
) async {
  final result = await ref.watch(bookingRepositoryProvider).booking(id);

  return switch (result) {
    ApiSuccess(:final data) => data,
    ApiFailure(:final message) => throw Exception(message),
  };
});

/// Page 29, Booking Details — pushed from a card on page 27.
///
/// **This is where the Start OTP and End OTP are shown** (client, 27-11-2026
/// and 24-12-2026). [SessionCodeCard] sits directly under the trainer, which
/// is who asks for them.
///
/// The design's own action bar — Reschedule and Cancel — is **not** drawn:
/// customer-side reschedule (page 30) is out of scope, and Cancel Booking is
/// page 31, which is unbuilt. A bar with one dead button and one impossible
/// one is worse than the sessions it would cover.
class BookingDetailScreen extends ConsumerStatefulWidget {
  const BookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  static Future<void> push(BuildContext context, String bookingId) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => BookingDetailScreen(bookingId: bookingId),
        ),
      );

  @override
  ConsumerState<BookingDetailScreen> createState() =>
      _BookingDetailScreenState();
}

class _BookingDetailScreenState extends ConsumerState<BookingDetailScreen> {
  @override
  void initState() {
    super.initState();
    // A booking opened before is still in memory, with the OTP it had then.
    final seen = ref.read(bookingDetailProvider(widget.bookingId)).hasValue;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (seen) ref.invalidate(bookingDetailProvider(widget.bookingId));
      expireBookings(ref);
    });
  }

  Future<void> _refresh() {
    expireBookings(ref);
    return ref.refresh(bookingDetailProvider(widget.bookingId).future);
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(bookingDetailProvider(widget.bookingId));

    return Scaffold(
      backgroundColor: HFColors.ivory,
      appBar: AppBar(
        backgroundColor: HFColors.ivory,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: HFColors.ink,
        title: const Text(
          'BOOKING DETAILS',
          style: TextStyle(
            fontFamily: HFFonts.display,
            fontWeight: FontWeight.w400,
            fontSize: 19,
            letterSpacing: .3,
          ),
        ),
      ),
      body: RefreshOnReturn(
        onReturn: () => ref.invalidate(bookingDetailProvider(widget.bookingId)),
        child: RefreshIndicator(
          color: HFColors.primary,
          onRefresh: _refresh,
          child: switch (detail) {
            // Value first: a refresh that fails offline keeps the OTPs up.
            AsyncValue(:final value?) => _Body(detail: value),
            AsyncValue(:final error?) => BookingDetailFailed(
              message: error.toString().replaceFirst('Exception: ', ''),
            ),
            _ => const Center(
              child: CircularProgressIndicator(color: HFColors.primary),
            ),
          },
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.detail});

  final BookingDetail detail;

  @override
  Widget build(BuildContext context) {
    final first = detail.sessions.isEmpty ? null : detail.sessions.first;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, HFSpacing.xl),
      children: [
        BookingDetailHead(detail: detail),
        QuestionnairePrompt(
          bookingId: detail.id,
          categoryId: detail.categoryId,
          answered: detail.afterBookingAnswered == true,
          cancelled: detail.cancelReason?.isNotEmpty == true,
        ),
        BookingTrainerRow(session: first),
        SessionCodeCard(sessions: detail.sessions),
        const BookingSectionHead('Session details'),
        BookingFactGrid(
          facts: [
            ('SERVICE', detail.serviceName),
            ('DURATION', '${detail.durationMin} minutes'),
            (
              'SESSIONS',
              detail.sessionCount > 1
                  ? '${detail.sessionCount} sessions'
                  : '1 session',
            ),
            ('PARTICIPANTS', '${detail.participantCount}'),
            (
              'BOOKED ON',
              detail.createdAt == null
                  ? '--'
                  : HfDate.format(detail.createdAt!),
            ),
            ('PAYMENT', detail.paymentStatus),
          ],
        ),
        if (detail.addressLine case final line? when line.isNotEmpty) ...[
          const BookingSectionHead('Where'),
          BookingNote(icon: Icons.place_outlined, text: line),
        ],
        const BookingSectionHead('Your sessions'),
        for (final session in detail.sessions)
          BookingSessionTile(session: session),
        if (detail.cancelReason case final reason? when reason.isNotEmpty) ...[
          const BookingSectionHead('Cancellation'),
          BookingNote(icon: Icons.info_outline, text: reason),
        ],
        BookingMoneyBlock(detail: detail),
      ],
    );
  }
}
