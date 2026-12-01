import 'package:customer_app/features/booking/data/booking_detail_models.dart';
import 'package:customer_app/features/booking/widgets/book_session_button.dart';
import 'package:customer_app/features/booking/widgets/booking_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Page 27's card is the one widget here whose decoration is read from the
/// booking, so it is the one that can paint differently per row.
///
/// **The regression this pins:** the status edge used to be a `BorderSide` on
/// a `Border` whose other three sides were a different colour, under an 18
/// radius. That asserts in `paint`, not in `build` — so the list built fine
/// and then painted nothing, and page 27 looked empty however many bookings
/// the customer had. A test that only pumps and finds text would have passed;
/// these assert on `takeException`.
BookingSummary summary({String paymentStatus = 'PAID', String status = 'CONFIRMED'}) {
  return BookingSummary.fromJson({
    'id': 'b1',
    'code': 'HF-2026-000123',
    'type': 'SINGLE',
    'payable': 1324,
    'paymentStatus': paymentStatus,
    'service': {'name': 'Personal Training', 'durationMin': 60},
    'sessions': [
      {
        'id': 's0',
        'sequence': 1,
        'fromMinute': 510,
        'toMinute': 570,
        'status': status,
        'sessionDate': '11-11-2026',
      },
    ],
  });
}

Future<void> pumpCard(WidgetTester tester, BookingSummary booking) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: BookingCard(booking: booking)),
        ),
      ),
    ),
  );
}

void main() {
  group('BookingCard paints', () {
    testWidgets('a confirmed booking', (tester) async {
      await pumpCard(tester, summary());

      expect(tester.takeException(), isNull);
      expect(find.text('Personal Training'), findsOneWidget);
    });

    testWidgets('a pending booking, whose edge is a different ink', (
      tester,
    ) async {
      await pumpCard(tester, summary(paymentStatus: 'UNPAID'));

      expect(tester.takeException(), isNull);
    });

    testWidgets('a completed booking', (tester) async {
      await pumpCard(tester, summary(status: 'COMPLETED'));

      expect(tester.takeException(), isNull);
    });
  });

  group('BookSessionButton', () {
    testWidgets('is the label alone — no arrow (client, 28-11-2026)', (
      tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(body: Center(child: BookSessionButton())),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Book Session'), findsOneWidget);
      expect(find.text('→'), findsNothing);
    });

    testWidgets('stays small enough for a corner', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(body: Center(child: BookSessionButton())),
          ),
        ),
      );

      final size = tester.getSize(find.byType(BookSessionButton));

      expect(size.height, lessThan(BookSessionButton.reservedHeight));
      expect(size.width, lessThan(200));
    });
  });
}
