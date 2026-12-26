import 'dart:async';

import 'package:customer_app/core/providers.dart';
import 'package:customer_app/core/theme/app_theme.dart';
import 'package:customer_app/features/payment/pay_method.dart';
import 'package:customer_app/features/payment/payment_processing_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_booking.dart';
import 'fake_payments.dart';

/// The real gateway class over a pretended phone: whatever the sheet answers,
/// and when it answers nothing, the processing page must leave.
void main() {
  const channel = MethodChannel('razorpay_flutter');

  Future<void> payNow(
    WidgetTester tester,
    Future<Object?> Function() sheet, {
    HeldAt? heldAt,
    FakeProfile? profile,
  }) async {
    tester.view.physicalSize = const Size(1200, 3000);
    addTearDown(tester.view.reset);
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      channel,
      (call) async => call.method == 'open' ? sheet() : null,
    );
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          bookingRepositoryProvider.overrideWithValue(FakeBooking()),
          paymentRepositoryProvider.overrideWithValue(
            FakePayments(heldAt: heldAt, code: 'NETWORK_ERROR', razorpay: true),
          ),
          profileRepositoryProvider.overrideWithValue(profile ?? FakeProfile()),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => PaymentProcessingScreen.push(
                context,
                bookingId: 'b1',
                method: PayMethod.online,
                amount: 1180,
              ),
              child: const Text('Pay now'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Pay now'));
    // Not pumpAndSettle: the processing page never settles.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  void expectPending() {
    expect(find.text('Confirming Payment'), findsOneWidget);
    expect(find.textContaining('Failed'), findsNothing);
    expect(find.textContaining('Try Again'), findsNothing);
    expect(find.text('My Bookings  →'), findsOneWidget);
  }

  void expectFailed() {
    expect(find.text('Payment Failed'), findsOneWidget);
    expect(find.text('Try Again  →'), findsOneWidget);
  }

  const paid = {
    'type': 0,
    'data': {
      'razorpay_payment_id': 'g1',
      'razorpay_order_id': 'o1',
      'razorpay_signature': 's',
    },
  };

  Future<void> phone(WidgetTester tester, List<AppLifecycleState> states) async {
    for (final state in states) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
  }

  const away = [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ];
  const back = [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ];

  testWidgets('no profile: failed, and Try Again', (tester) async {
    final profile = FakeProfile()..down = true;
    await payNow(tester, () async => paid, profile: profile);
    expectFailed();
  });

  testWidgets('paid, then the server is gone: being confirmed', (tester) async {
    await payNow(tester, () async => paid, heldAt: HeldAt.verify);
    expectPending();
  });

  testWidgets('the phone cannot open the sheet: failed', (tester) async {
    await payNow(tester, () => throw PlatformException(code: 'error'));
    expectFailed();
  });

  testWidgets('the customer closes the sheet: back to the method', (
    tester,
  ) async {
    await payNow(
      tester,
      () async => {
        'type': 1,
        'data': {'code': 2, 'message': 'x'},
      },
    );
    expect(find.text('Pay now'), findsOneWidget);
  });

  for (final (name, answer) in <(String, Object?)>[
    ('nothing', null),
    ('an unknown answer', {'type': 9, 'data': <String, Object?>{}}),
    ('a payment without its facts', {'type': 0}),
    (
      'an unsigned payment',
      {
        'type': 0,
        'data': {'razorpay_payment_id': 'g1'},
      },
    ),
  ]) {
    testWidgets('the sheet closes with $name: being confirmed', (tester) async {
      await payNow(tester, () async => answer);
      expectPending();
    });
  }

  testWidgets('the sheet is gone without an answer: being confirmed', (
    tester,
  ) async {
    await payNow(tester, () => Completer<Object?>().future);
    await phone(tester, away);
    await tester.pump(const Duration(minutes: 10));
    expect(find.text('Confirming Payment'), findsNothing);

    await phone(tester, back);
    await tester.pump(const Duration(seconds: 9));
    await tester.pump(const Duration(seconds: 1));
    expectPending();
  });

  testWidgets('a slow answer after the sheet is still taken', (tester) async {
    final sheet = Completer<Object?>();
    await payNow(tester, () => sheet.future);
    await phone(tester, [...away, ...back]);
    await tester.pump(const Duration(seconds: 3));
    sheet.complete(paid);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Confirming Payment'), findsNothing);
    expect(find.textContaining('Failed'), findsNothing);
    expect(find.byType(PaymentProcessingScreen), findsNothing);
  });

  testWidgets('a sheet that never answers ends by itself, iOS too', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await payNow(tester, () => Completer<Object?>().future);
    // iOS: back from a UPI app with the sheet still open.
    await phone(tester, [...away, ...back]);
    await tester.pump(const Duration(minutes: 15));
    expect(find.text('Confirming Payment'), findsNothing);

    await tester.pump(const Duration(minutes: 6));
    await tester.pump(const Duration(seconds: 1));
    debugDefaultTargetPlatformOverride = null;
    expectPending();
  });
}
