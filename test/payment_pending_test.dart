import 'package:customer_app/app/customer_tab.dart';
import 'package:customer_app/core/providers.dart';
import 'package:customer_app/core/theme/app_theme.dart';
import 'package:customer_app/features/payment/pay_method.dart';
import 'package:customer_app/features/payment/pay_runner.dart';
import 'package:customer_app/features/payment/payment_processing_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_booking.dart';
import 'fake_payments.dart';

/// `PAYMENT_PENDING`: the gateway holds the money and has not captured it.
/// `PAYMENT_REFUNDED`: it came too late and is sent back. In both the customer
/// must not read "failed", and must not be able to pay again.
void main() {
  Future<ProviderContainer> open(
    WidgetTester tester,
    HeldAt heldAt,
    Widget home, {
    String code = 'PAYMENT_PENDING',
  }) async {
    tester.view.physicalSize = const Size(1200, 3000);
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        bookingRepositoryProvider.overrideWithValue(FakeBooking()),
        paymentRepositoryProvider.overrideWithValue(
          FakePayments(heldAt: heldAt, code: code),
        ),
        profileRepositoryProvider.overrideWithValue(FakeProfile()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: AppTheme.light(), home: home),
      ),
    );
    return container;
  }

  // Page 22 stands under the processing page, as in the app.
  Widget payNow(PayMethod method) => Builder(
    builder: (context) => TextButton(
      onPressed: () => PaymentProcessingScreen.push(
        context,
        bookingId: 'b1',
        method: method,
        amount: 1180,
      ),
      child: const Text('Pay now'),
    ),
  );

  Widget shell(PayMethod method) => Builder(
    builder: (context) => TextButton(
      onPressed: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => payNow(method))),
      child: const Text('The tabs'),
    ),
  );

  const pending = 'PAYMENT_PENDING';
  const refunded = 'PAYMENT_REFUNDED';

  for (final (heldAt, method, code, title) in [
    (HeldAt.order, PayMethod.online, pending, 'Confirming Payment'),
    (HeldAt.devSettle, PayMethod.online, pending, 'Confirming Payment'),
    (HeldAt.wallet, PayMethod.wallet, pending, 'Confirming Payment'),
    (HeldAt.devSettle, PayMethod.online, refunded, 'Payment Refunded'),
  ]) {
    testWidgets('$code at ${heldAt.name}: "$title", no way to pay again', (
      tester,
    ) async {
      final container = await open(tester, heldAt, shell(method), code: code);
      await tester.tap(find.text('The tabs'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pay now'));
      await tester.pumpAndSettle();

      expect(find.text(FakePayments.words), findsOneWidget);
      expect(find.text(title), findsOneWidget);
      expect(find.text('HF-1'), findsOneWidget);
      expect(find.textContaining('Failed'), findsNothing);
      expect(
        find.textContaining(RegExp('try again', caseSensitive: false)),
        findsNothing,
      );

      await tester.tap(find.text('My Bookings  →'));
      await tester.pumpAndSettle();
      expect(find.text('The tabs'), findsOneWidget);
      expect(container.read(customerTabProvider), CustomerTab.bookings);
    });
  }

  testWidgets('the back button skips the page with Pay now', (tester) async {
    final container = await open(tester, HeldAt.order, shell(PayMethod.online));
    await tester.tap(find.text('The tabs'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pay now'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Pay now'), findsNothing);
    expect(find.text('The tabs'), findsOneWidget);
    expect(container.read(customerTabProvider), CustomerTab.bookings);
  });

  for (final code in [pending, refunded]) {
    testWidgets('$code at verify is not a failure', (tester) async {
      late WidgetRef ref;
      await open(
        tester,
        HeldAt.verify,
        Consumer(
          builder: (_, r, _) {
            ref = r;
            return const SizedBox();
          },
        ),
        code: code,
      );

      final outcome = await runPayment(
        ref: ref,
        bookingId: 'b1',
        method: PayMethod.online,
        gateway: FakeGateway(),
      );
      expect(outcome, isNot(isA<FailedOutcome>()));
      expect(outcome, isNot(isA<PaidOutcome>()));
    });
  }
}
