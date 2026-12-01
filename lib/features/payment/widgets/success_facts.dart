import 'package:flutter/material.dart';

import '../../../core/dates/hf_date.dart';
import '../../../core/text/money.dart';
import '../../../core/theme/tokens.dart';
import '../../booking/data/booking_detail_models.dart';
import '../data/payment_models.dart';
import '../pay_method.dart';
import 'result_parts.dart';
import 'success_rows.dart';

/// Page 25's detail card: the PAID pill, the trainer, the day, the time, the
/// place, and what was paid with what.
///
/// Dates are `dd-mm-yyyy` (rule 4), overriding the design's "Wednesday,
/// 11 November 2026" — the same call page 27 and page 29 already made.
class SuccessFacts extends StatelessWidget {
  const SuccessFacts({
    super.key,
    required this.booking,
    required this.result,
    required this.method,
  });

  final BookingDetail booking;
  final PaymentResult result;
  final PayMethod method;

  @override
  Widget build(BuildContext context) {
    final session = booking.sessions.isEmpty ? null : booking.sessions.first;
    final date = session?.sessionDate;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: HFColors.cardFill,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: HFColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      session?.instructorName ?? booking.serviceName,
                      style: const TextStyle(
                        fontFamily: HFFonts.body,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: HFColors.ink,
                      ),
                    ),
                  ),
                  SuccessPill(label: booking.paymentStatus),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                booking.serviceName,
                style: const TextStyle(
                  fontFamily: HFFonts.body,
                  fontSize: 9,
                  color: HFColors.muted,
                ),
              ),
              const SizedBox(height: 12),
              if (date != null)
                SuccessFactRow(
                  icon: Icons.calendar_today_outlined,
                  value: HfDate.format(date),
                  label: 'Date of session',
                ),
              if (session != null)
                SuccessFactRow(
                  icon: Icons.schedule,
                  value:
                      '${session.slotLabel} · ${booking.durationMin} minutes',
                  label: 'Session time',
                ),
              if (booking.addressLine case final line?)
                SuccessFactRow(
                  icon: Icons.place_outlined,
                  value: line,
                  label: 'Session location',
                ),
              const Divider(height: 24, color: HFColors.cardLine),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Amount paid · ${method.title}',
                      style: const TextStyle(
                        fontFamily: HFFonts.body,
                        fontSize: 10,
                        color: HFColors.bodyMuted,
                      ),
                    ),
                  ),
                  Text(
                    rupees(booking.payable),
                    style: const TextStyle(
                      fontFamily: HFFonts.display,
                      fontWeight: FontWeight.w400,
                      fontSize: 20,
                      color: HFColors.ink,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ResultNote(_offerLine(), icon: Icons.notifications_none),
      ],
    );
  }

  /// §4.7 in one sentence. A shortfall is not an error: the money is taken
  /// and the sessions nobody was free for sit in the admin queue, so the
  /// customer is told plainly rather than shown a confirmed session.
  String _offerLine() {
    if (result.totalSessions == 0) {
      return 'Your trainer will accept or decline this session. You will be '
          'notified as soon as they answer.';
    }
    if (result.offeredSessions == result.totalSessions) {
      final sessions = result.totalSessions == 1
          ? 'this session'
          : 'all ${result.totalSessions} sessions';

      return 'We have sent $sessions to your trainer. You will be notified '
          'as soon as they accept or decline.';
    }

    return '${result.offeredSessions} of ${result.totalSessions} sessions '
        'have reached a trainer. Our team is arranging the rest and will '
        'keep you posted.';
  }
}
