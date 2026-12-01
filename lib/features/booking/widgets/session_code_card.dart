import 'package:flutter/material.dart';

import '../../../core/dates/hf_date.dart';
import '../../../core/theme/tokens.dart';
import '../data/booking_session_models.dart';

/// The session code, which the customer gives the trainer at the end of the
/// session (client, 27-11-2026: *"when booking completed then code come, now
/// the code not shown on customer app, show this code"*).
///
/// It is `BookingSession.checkInOtp`, minted when the booking is made, and it
/// is what `POST app/instructor/bookings/:id/complete` checks — so without it
/// on screen the trainer cannot close the booking at all. **No design draws
/// it**, in either pack: the trainer app has the four boxes to type it into
/// and nothing ever showed the customer what to read out. This is that half.
///
/// Drawn only while the session can still be completed. A code on a finished
/// or cancelled session is noise at best, and at worst reads as something
/// still to do.
class SessionCodeCard extends StatelessWidget {
  const SessionCodeCard({
    super.key,
    required this.sessions,
    this.compact = false,
  });

  final List<BookingSessionRow> sessions;

  /// The one-line form page 27's card carries: the next session's code only.
  final bool compact;

  /// A session whose code still matters: it has one, and it has neither
  /// finished nor been called off.
  static bool _live(BookingSessionRow session) =>
      session.checkInOtp?.isNotEmpty == true &&
      session.status != 'COMPLETED' &&
      !session.isCancelled &&
      !session.status.startsWith('NO_SHOW_');

  @override
  Widget build(BuildContext context) {
    final live = sessions.where(_live).toList();
    if (live.isEmpty) return const SizedBox.shrink();

    if (compact) return _Compact(session: live.first);

    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: HFColors.iconWash,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: HFColors.checkWash),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SESSION CODE',
            style: TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
              color: HFColors.primary,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Give this code to your trainer at the end of the session.',
            style: TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 10,
              height: 1.6,
              color: HFColors.bodyMuted,
            ),
          ),
          for (final session in live)
            _Row(session: session, many: live.length > 1),
        ],
      ),
    );
  }
}

/// One code, as four boxed digits — the shape the trainer app types it into.
class _Row extends StatelessWidget {
  const _Row({required this.session, required this.many});

  final BookingSessionRow session;
  final bool many;

  @override
  Widget build(BuildContext context) {
    final code = session.checkInOtp ?? '';
    final date = session.sessionDate;

    return Padding(
      padding: const EdgeInsets.only(top: 11),
      child: Row(
        children: [
          for (final digit in code.split(''))
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Container(
                height: 38,
                width: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: HFColors.checkWash),
                ),
                child: Text(
                  digit,
                  style: const TextStyle(
                    fontFamily: HFFonts.display,
                    fontWeight: FontWeight.w400,
                    fontSize: 19,
                    color: HFColors.ink,
                  ),
                ),
              ),
            ),
          // A package has one code per session, so each has to say which
          // session it belongs to. dd-mm-yyyy, hard rule 4.
          if (many)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  date == null
                      ? 'Session ${session.sequence}'
                      : '${HfDate.format(date)}\n${session.slotLabel}',
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 9,
                    height: 1.5,
                    color: HFColors.softMuted,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// `CODE · 1234` — page 27's card, where there is no room for four boxes.
class _Compact extends StatelessWidget {
  const _Compact({required this.session});

  final BookingSessionRow session;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 2, bottom: 11),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: HFColors.iconWash,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          const Icon(Icons.vpn_key_outlined, size: 13, color: HFColors.primary),
          const SizedBox(width: 7),
          const Text(
            'SESSION CODE',
            style: TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 8,
              fontWeight: FontWeight.w700,
              letterSpacing: .9,
              color: HFColors.primary,
            ),
          ),
          const Spacer(),
          Text(
            session.checkInOtp ?? '',
            style: const TextStyle(
              fontFamily: HFFonts.display,
              fontWeight: FontWeight.w400,
              fontSize: 15,
              letterSpacing: 2,
              color: HFColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
