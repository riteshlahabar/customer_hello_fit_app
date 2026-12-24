import 'package:customer_app/core/theme/app_theme.dart';
import 'package:customer_app/features/booking/data/booking_session_models.dart';
import 'package:customer_app/features/booking/widgets/session_code_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The Start OTP and End OTP on the customer's side (client, 24-12-2026).
///
/// They are the only thing that lets a trainer start and end a session, so
/// the rules about which one is drawn are worth holding down.
void main() {
  BookingSessionRow row({
    required String status,
    String? code = '4821',
    String? endCode,
    int sequence = 1,
  }) => BookingSessionRow.fromJson({
    'id': 'ses-$sequence',
    'sequence': sequence,
    'fromMinute': 450,
    'toMinute': 510,
    'status': status,
    'sessionDate': '02-12-2026',
    'checkInOtp': code,
    'checkOutOtp': endCode,
  });

  Future<void> pump(
    WidgetTester tester,
    List<BookingSessionRow> sessions, {
    bool compact = false,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: SingleChildScrollView(
          child: SessionCodeCard(sessions: sessions, compact: compact),
        ),
      ),
    ),
  );

  testWidgets('a confirmed session shows its four digits', (tester) async {
    await pump(tester, [row(status: 'CONFIRMED')]);

    for (final digit in ['4', '8', '2', '1']) {
      expect(find.text(digit), findsOneWidget);
    }
    expect(find.text('START OTP'), findsOneWidget);
    expect(
      find.text('Give this OTP to your trainer at the start of the session.'),
      findsOneWidget,
    );
  });

  testWidgets('a started session shows the End OTP and not the Start OTP', (
    tester,
  ) async {
    // Even if a server sent both, only the one that is due is drawn.
    await pump(tester, [row(status: 'IN_PROGRESS', endCode: '7360')]);

    for (final digit in ['7', '3', '6', '0']) {
      expect(find.text(digit), findsOneWidget);
    }
    expect(find.text('4'), findsNothing);
    expect(find.text('END OTP'), findsOneWidget);
    expect(find.text('START OTP'), findsNothing);
    expect(
      find.text('Give this OTP to your trainer at the end of the session.'),
      findsOneWidget,
    );
  });

  testWidgets('an End OTP that arrived early is never drawn', (tester) async {
    await pump(tester, [row(status: 'ASSIGNED', endCode: '7360')]);

    expect(find.text('7'), findsNothing);
    expect(find.text('END OTP'), findsNothing);
  });

  testWidgets('a started session with no End OTP shows nothing', (
    tester,
  ) async {
    await pump(tester, [row(status: 'IN_PROGRESS')]);

    expect(find.text('4'), findsNothing);
    expect(find.text('END OTP'), findsNothing);
  });

  testWidgets('the compact form follows the running session', (tester) async {
    await pump(tester, [
      row(status: 'CONFIRMED', code: '2222'),
      row(status: 'IN_PROGRESS', code: null, endCode: '7360', sequence: 2),
    ], compact: true);

    expect(find.text('END OTP'), findsOneWidget);
    expect(find.text('7360'), findsOneWidget);
    expect(find.text('2222'), findsNothing);
  });

  testWidgets('a completed session shows nothing', (tester) async {
    // The code has been used. Leaving it on screen reads as something still
    // to do.
    await pump(tester, [row(status: 'COMPLETED')]);

    expect(find.text('4'), findsNothing);
  });

  testWidgets('a cancelled or no-show session shows nothing', (tester) async {
    for (final status in [
      'CANCELLED_BY_CUSTOMER',
      'CANCELLED_BY_TEACHER',
      'NO_SHOW_CUSTOMER',
    ]) {
      await pump(tester, [row(status: status)]);
      expect(find.text('4'), findsNothing, reason: status);
    }
  });

  testWidgets('a session with no code shows nothing', (tester) async {
    await pump(tester, [row(status: 'CONFIRMED', code: null)]);

    expect(find.byType(SizedBox), findsWidgets);
    expect(find.text('START OTP'), findsNothing);
  });

  testWidgets('a package dates every code it draws', (tester) async {
    await pump(tester, [
      row(status: 'COMPLETED', code: '1111'),
      row(status: 'CONFIRMED', code: '2222', sequence: 2),
      row(status: 'CONFIRMED', code: '3333', sequence: 3),
    ]);

    // The spent one is gone; the two live ones each carry their own date, in
    // dd-mm-yyyy (hard rule 4).
    expect(find.text('1'), findsNothing);
    expect(find.textContaining('Start OTP · 02-12-2026'), findsNWidgets(2));
  });

  testWidgets('the compact form is the next live code only', (tester) async {
    await pump(
      tester,
      [
        row(status: 'CONFIRMED', code: '2222'),
        row(status: 'CONFIRMED', code: '3333', sequence: 2),
      ],
      compact: true,
    );

    expect(find.text('2222'), findsOneWidget);
    expect(find.text('3333'), findsNothing);
  });
}
