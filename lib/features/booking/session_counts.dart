import '../../core/dates/hf_date.dart';
import 'data/booking_session_models.dart';

/// How many of a booking's sessions are left, done and lost (client,
/// 24-12-2026). The same rule as the API's `booking/session-counts.ts`,
/// worked out here because the customer's list sends every session and no
/// counts.
class SessionCounts {
  SessionCounts.of(List<BookingSessionRow> sessions)
    : total = sessions.length,
      pending = sessions.where(isSessionLeft).length,
      completed = sessions.where((s) => s.status == 'COMPLETED').length;

  /// Every session not completed, cancelled or missed.
  final int pending;
  final int completed;
  final int total;

  /// Cancelled by anyone, or missed by either side.
  int get cancelled => total - pending - completed;
}

/// Whether a session is still to be delivered.
bool isSessionLeft(BookingSessionRow session) =>
    session.status != 'COMPLETED' &&
    !session.isCancelled &&
    !session.status.startsWith('NO_SHOW_');

/// The session a card is drawn from: the earliest unfinished one that is not
/// before today in India. With none ahead, the last unfinished one, then the
/// last of all.
///
/// The website's `shownSession()`, as its My Bookings uses it: today's session
/// stays until its day is out, because its code is read out once it has ended.
BookingSessionRow? shownSession(
  List<BookingSessionRow> sessions, {
  DateTime? now,
}) {
  final ordered = [...sessions]..sort(_byWhen);
  final open = ordered.where(isSessionLeft).toList();
  final today = HfDate.today(now);

  for (final session in open) {
    final day = session.sessionDate;
    if (day != null && !day.isBefore(today)) return session;
  }
  return open.lastOrNull ?? ordered.lastOrNull;
}

/// A session with no date yet sorts last.
int _byWhen(BookingSessionRow a, BookingSessionRow b) {
  final (dayA, dayB) = (a.sessionDate, b.sessionDate);
  if (dayA == null || dayB == null) {
    return (dayA == null ? 1 : 0) - (dayB == null ? 1 : 0);
  }
  final byDay = dayA.compareTo(dayB);
  return byDay != 0 ? byDay : a.fromMinute - b.fromMinute;
}
