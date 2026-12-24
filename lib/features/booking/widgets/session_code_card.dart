import 'package:flutter/material.dart';

import '../../../core/dates/hf_date.dart';
import '../../../core/theme/tokens.dart';
import '../data/booking_session_models.dart';

/// The OTP the customer reads out to the trainer (client, 24-12-2026): the
/// **Start OTP** before a session, then the **End OTP** once the trainer has
/// started it. Never both — the API sends only the one that is due, and
/// [BookingSessionRow.dueOtp] is the one rule here.
///
/// Drawn only while the session still needs one. A code on a finished or
/// cancelled session is noise at best, and at worst reads as something still
/// to do.
class SessionCodeCard extends StatelessWidget {
  const SessionCodeCard({
    super.key,
    required this.sessions,
    this.compact = false,
  });

  final List<BookingSessionRow> sessions;

  /// The one-line form page 27's card carries: one session's code only — the
  /// running session's if there is one, else the next.
  final bool compact;

  static bool _live(BookingSessionRow session) =>
      session.dueOtp?.isNotEmpty == true;

  @override
  Widget build(BuildContext context) {
    final live = sessions.where(_live).toList();
    if (live.isEmpty) return const SizedBox.shrink();

    if (compact) {
      return _Compact(
        session: live.firstWhere(
          (session) => session.isInProgress,
          orElse: () => live.first,
        ),
      );
    }

    final many = live.length > 1;
    final when = live.first.isInProgress ? 'end' : 'start';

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
          Text(
            many ? 'SESSION OTPS' : live.first.otpLabel.toUpperCase(),
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
              color: HFColors.primary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            many
                ? 'Give each OTP to your trainer when that session starts or ends.'
                : 'Give this OTP to your trainer at the $when of the session.',
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 10,
              height: 1.6,
              color: HFColors.bodyMuted,
            ),
          ),
          for (final session in live) _Row(session: session, many: many),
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
    final code = session.dueOtp ?? '';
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
                      ? '${session.otpLabel}\nSession ${session.sequence}'
                      : '${session.otpLabel} · ${HfDate.format(date)}\n'
                            '${session.slotLabel}',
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
          Text(
            session.otpLabel.toUpperCase(),
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 8,
              fontWeight: FontWeight.w700,
              letterSpacing: .9,
              color: HFColors.primary,
            ),
          ),
          const Spacer(),
          Text(
            session.dueOtp ?? '',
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
