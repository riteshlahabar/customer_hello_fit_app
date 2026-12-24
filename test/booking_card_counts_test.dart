import 'package:customer_app/features/booking/data/booking_detail_models.dart';
import 'package:customer_app/features/booking/widgets/booking_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Page 27's card with the session counts (client, 24-12-2026). Session `n`
/// is on the n-th of January 2099 with the code `000n`.
Future<void> pumpCard(
  WidgetTester tester,
  List<String> statuses, {
  double width = 360,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 800);
  addTearDown(tester.view.reset);

  final booking = BookingSummary.fromJson({
    'id': 'b1',
    'code': 'HF-2026-000123',
    'payable': 4800,
    'paymentStatus': 'PAID',
    'service': {'name': 'Yoga Single, 1 month', 'durationMin': 60},
    'sessions': [
      for (final (index, status) in statuses.indexed)
        {
          'id': 's$index',
          'fromMinute': 420,
          'toMinute': 480,
          'status': status,
          'sessionDate': '0${index + 1}-01-2099',
          'checkInOtp': '000${index + 1}',
          'instructor': {'id': 't$index', 'name': 'Trainer ${index + 1}'},
        },
    ],
  });

  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: BookingCard(booking: booking)),
        ),
      ),
    ),
  );
  expect(tester.takeException(), isNull);
}

const done = 'COMPLETED';
const open = 'ASSIGNED';
const off = 'CANCELLED_BY_CUSTOMER';

void main() {
  testWidgets('a package part done', (tester) async {
    await pumpCard(tester, [done, done, open, open, open, open]);

    for (final label in ['Pending 4', 'Completed 2', 'Total 6']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.textContaining('Cancelled'), findsNothing);
    expect(find.text('60 minutes'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      closeTo(2 / 6, .001),
    );
    // The next session's date, trainer and code — not the first one's.
    expect(find.text('03-01-2099'), findsOneWidget);
    expect(find.text('Trainer 3'), findsOneWidget);
    expect(find.text('0003'), findsOneWidget);
  });

  testWidgets('four labels fit a narrow phone', (tester) async {
    await pumpCard(tester, [done, off, open, open], width: 320);

    for (final label in [
      'Pending 2',
      'Completed 1',
      'Cancelled 1',
      'Total 4',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('nothing left says Completed, with no number', (tester) async {
    await pumpCard(tester, [done, done, 'NO_SHOW_CUSTOMER']);

    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Cancelled 1'), findsOneWidget);
    expect(find.text('Total 3'), findsOneWidget);
    expect(find.textContaining('Pending'), findsNothing);
  });

  testWidgets('every session cancelled keeps its status', (tester) async {
    await pumpCard(tester, [off, off]);

    expect(find.text('CANCELLED'), findsOneWidget);
    expect(find.text('Cancelled 2'), findsOneWidget);
    expect(find.text('Total 2'), findsOneWidget);
    expect(find.textContaining('Completed'), findsNothing);
  });

  testWidgets('one session shows no counts', (tester) async {
    await pumpCard(tester, [open]);

    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.textContaining('Total'), findsNothing);
    expect(find.text('60 minutes'), findsOneWidget);
  });
}
