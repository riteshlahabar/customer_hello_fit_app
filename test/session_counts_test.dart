import 'package:customer_app/features/booking/data/booking_session_models.dart';
import 'package:customer_app/features/booking/session_counts.dart';
import 'package:flutter_test/flutter_test.dart';

BookingSessionRow row(
  String status, {
  String id = 's',
  String? date,
  int from = 420,
}) => BookingSessionRow.fromJson({
  'id': id,
  'status': status,
  'sessionDate': ?date,
  'fromMinute': from,
  'toMinute': from + 60,
});

/// pending, completed, cancelled, total.
(int, int, int, int) count(List<String> statuses) {
  final c = SessionCounts.of([for (final s in statuses) row(s)]);
  return (c.pending, c.completed, c.cancelled, c.total);
}

void main() {
  group('SessionCounts', () {
    test('one session', () {
      expect(count(['ASSIGNED']), (1, 0, 0, 1));
      expect(count(['COMPLETED']), (0, 1, 0, 1));
    });

    test('part done', () {
      expect(count(['COMPLETED', 'COMPLETED', 'ASSIGNED', 'CONFIRMED']), (
        2,
        2,
        0,
        4,
      ));
    });

    test('all done', () {
      expect(count(['COMPLETED', 'COMPLETED']), (0, 2, 0, 2));
    });

    test('some cancelled, all cancelled', () {
      expect(count(['COMPLETED', 'CANCELLED_BY_TEACHER', 'ASSIGNED']), (
        1,
        1,
        1,
        3,
      ));
      expect(count(['CANCELLED_BY_CUSTOMER', 'CANCELLED_BY_ADMIN']), (
        0,
        0,
        2,
        2,
      ));
    });

    test('a no-show on either side is cancelled', () {
      expect(count(['COMPLETED', 'NO_SHOW_CUSTOMER', 'NO_SHOW_TEACHER']), (
        0,
        1,
        2,
        3,
      ));
    });

    test('every other status is pending', () {
      const left = [
        'PENDING_PAYMENT',
        'CONFIRMED',
        'ASSIGNED',
        'REASSIGNMENT_NEEDED',
        'EN_ROUTE',
        'IN_PROGRESS',
        'RESCHEDULE_REQUESTED',
      ];
      expect(count(left), (left.length, 0, 0, left.length));
    });
  });

  group('shownSession', () {
    // 24-12-2026, 03:00 PM in India.
    final now = DateTime.utc(2026, 12, 24, 9, 30);
    String? shown(List<BookingSessionRow> rows, {DateTime? at}) =>
        shownSession(rows, now: at ?? now)?.id;

    test('the next one ahead, whatever the order they came in', () {
      expect(
        shown([
          row('ASSIGNED', id: 'later', date: '2026-12-28T00:00:00.000Z'),
          row('COMPLETED', id: 'done', date: '2026-12-22T00:00:00.000Z'),
          row('ASSIGNED', id: 'next', date: '2026-12-26T00:00:00.000Z'),
          row(
            'CANCELLED_BY_CUSTOMER',
            id: 'cancelled',
            date: '2026-12-25T00:00:00.000Z',
          ),
        ]),
        'next',
      );
    });

    test('two on one day go by the clock', () {
      expect(
        shown([
          row('ASSIGNED', id: 'evening', date: '26-12-2026', from: 1080),
          row('ASSIGNED', id: 'morning', date: '26-12-2026'),
        ]),
        'morning',
      );
    });

    test('a session today that has ended stays until its day is out', () {
      final rows = [
        row('ASSIGNED', id: 'today', date: '24-12-2026'),
        row('ASSIGNED', id: 'tomorrow', date: '25-12-2026'),
      ];
      expect(shown(rows), 'today');
      // Midnight in India is 18:30 UTC.
      expect(shown(rows, at: DateTime.utc(2026, 12, 24, 18, 29)), 'today');
      expect(shown(rows, at: DateTime.utc(2026, 12, 24, 18, 30)), 'tomorrow');
    });

    test('one nobody closed does not hide the next', () {
      expect(
        shown([
          row('ASSIGNED', id: 'unclosed', date: '20-12-2026'),
          row('ASSIGNED', id: 'next', date: '27-12-2026'),
        ]),
        'next',
      );
    });

    test('with none left, the last one', () {
      expect(
        shown([
          row('COMPLETED', id: 'last', date: '23-12-2026'),
          row('COMPLETED', id: 'first', date: '21-12-2026'),
        ]),
        'last',
      );
      expect(shown([]), isNull);
    });
  });
}
