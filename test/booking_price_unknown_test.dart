import 'dart:async';

import 'package:customer_app/core/providers.dart';
import 'package:customer_app/core/theme/app_theme.dart';
import 'package:customer_app/features/booking/flow/booking_draft.dart';
import 'package:customer_app/features/booking/flow/booking_summary_screen.dart';
import 'package:customer_app/features/booking/flow/widgets/flow_failed.dart';
import 'package:customer_app/features/booking/flow/widgets/price_details.dart';
import 'package:customer_app/features/booking/flow/widgets/summary_body.dart';
import 'package:customer_app/features/payment/coupon_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_booking.dart';
import 'fake_catalog.dart';

/// A coupon change makes the last total wrong until the price is read again.
/// Page 20 must not offer "Send Request" on it, and page 21 must be able to
/// ask for the price again.
void main() {
  late FakeBooking booking;
  late ProviderContainer container;

  Future<void> open(WidgetTester tester, Widget screen) async {
    container = ProviderContainer(
      overrides: [bookingRepositoryProvider.overrideWithValue(booking)],
    );
    addTearDown(container.dispose);
    container.read(bookingDraftProvider.notifier).start(fakeDraft());
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: AppTheme.light(), home: screen),
      ),
    );
    await tester.pumpAndSettle();
  }

  void changeCoupon() =>
      container.read(bookingDraftProvider.notifier).setCoupon('FIT');

  final send = find.text('Send Request  →');

  setUp(() => booking = FakeBooking());

  testWidgets('summary: a total that could not be read again is not sendable', (
    tester,
  ) async {
    await open(tester, const BookingSummaryScreen());
    expect(send, findsOneWidget);
    expect(find.text('₹1180'), findsWidgets);

    booking.quoteDown = true;
    changeCoupon();
    await tester.pumpAndSettle();
    expect(find.byType(FlowFailed), findsOneWidget);
    expect(send, findsNothing);
    expect(find.text('₹1180'), findsNothing);

    booking
      ..quoteDown = false
      ..payable = 900;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(SummaryBody), findsOneWidget);
    expect(send, findsOneWidget);
    expect(find.text('₹900'), findsWidgets);
  });

  testWidgets('summary: nothing is sendable while the price is read again', (
    tester,
  ) async {
    await open(tester, const BookingSummaryScreen());

    final answer = Completer<void>();
    booking
      ..quoteWait = answer.future
      ..payable = 900;
    changeCoupon();
    await tester.pump();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(send, findsNothing);

    answer.complete();
    await tester.pumpAndSettle();
    expect(send, findsOneWidget);
    expect(find.text('₹900'), findsWidgets);
  });

  testWidgets('coupon: a failed price can be tried again', (tester) async {
    booking.quoteDown = true;
    await open(tester, const CouponScreen());
    expect(find.byType(FlowFailed), findsOneWidget);
    expect(find.text(FakeCatalog.down), findsOneWidget);

    booking.quoteDown = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(FlowFailed), findsNothing);
    expect(find.byType(PriceDetails), findsOneWidget);
  });

  testWidgets('coupon: the footer never shows a total that is out of date', (
    tester,
  ) async {
    final next = find.text('Continue  →');
    await open(tester, const CouponScreen());
    expect(next, findsOneWidget);
    expect(find.text('₹1180'), findsWidgets);

    booking.quoteDown = true;
    changeCoupon();
    await tester.pumpAndSettle();
    expect(find.text(FakeCatalog.down), findsOneWidget);
    expect(next, findsNothing);
    expect(find.text('₹1180'), findsNothing);

    final answer = Completer<void>();
    booking
      ..quoteDown = false
      ..quoteWait = answer.future
      ..payable = 900;
    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump();
    expect(next, findsNothing);
    expect(find.text('₹1180'), findsNothing);

    answer.complete();
    await tester.pumpAndSettle();
    expect(next, findsOneWidget);
    expect(find.text('₹900'), findsWidgets);
  });
}
