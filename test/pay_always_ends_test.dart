import 'package:customer_app/core/providers.dart';
import 'package:customer_app/features/payment/pay_method.dart';
import 'package:customer_app/features/payment/pay_runner.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_catalog.dart';
import 'fake_payments.dart';

/// Page 24 blocks the back button until the payment has an outcome, so every
/// call of it that goes wrong must still end in one. Before the gateway sheet
/// it is a failure; after the gateway reported a payment it never is.
void main() {
  Future<PayOutcome?> pay(
    WidgetTester tester,
    FakePayments payments, {
    PayMethod method = PayMethod.online,
    FakeProfile? profile,
  }) async {
    late WidgetRef ref;
    await tester.pumpWidget(
      ProviderScope(
        // The app's own: a failed profile is re-run by itself.
        overrides: [
          paymentRepositoryProvider.overrideWithValue(payments),
          profileRepositoryProvider.overrideWithValue(profile ?? FakeProfile()),
        ],
        child: Consumer(
          builder: (_, r, _) {
            ref = r;
            return const SizedBox();
          },
        ),
      ),
    );

    PayOutcome? outcome;
    Object? thrown;
    runPayment(
      ref: ref,
      bookingId: 'b1',
      method: method,
      gateway: FakeGateway(),
    ).then((o) => outcome = o, onError: (Object e) => thrown = e);
    await tester.pump(const Duration(seconds: 1));
    if (outcome == null) await tester.pump(const Duration(minutes: 3));
    await tester.pumpWidget(const SizedBox());
    // Riverpod's own re-runs of the failed profile.
    await tester.pump(const Duration(minutes: 5));

    expect(thrown, isNull);
    return outcome;
  }

  testWidgets('no profile before the sheet: a failure, with the reason', (
    tester,
  ) async {
    final outcome = await pay(
      tester,
      FakePayments(razorpay: true),
      profile: FakeProfile()..down = true,
    );

    expect(outcome, isA<FailedOutcome>());
    expect((outcome! as FailedOutcome).message, FakeCatalog.down);
    expect((outcome as FailedOutcome).cancelled, isFalse);
  });

  for (final held in [Held.unreadable, Held.silent]) {
    for (final (heldAt, method) in [
      (HeldAt.order, PayMethod.online),
      (HeldAt.devSettle, PayMethod.online),
      (HeldAt.wallet, PayMethod.wallet),
    ]) {
      testWidgets('${held.name} answer at ${heldAt.name}: a failure', (
        tester,
      ) async {
        final outcome = await pay(
          tester,
          FakePayments(heldAt: heldAt, held: held),
          method: method,
        );
        expect(outcome, isA<FailedOutcome>());
        expect((outcome! as FailedOutcome).methodLabel, method.title);
      });
    }

    testWidgets('${held.name} answer at verify: still being confirmed', (
      tester,
    ) async {
      final outcome = await pay(
        tester,
        FakePayments(heldAt: HeldAt.verify, held: held),
      );
      expect(outcome, isA<PendingOutcome>());
      expect((outcome! as PendingOutcome).refunded, isFalse);
      expect((outcome as PendingOutcome).paymentId, 'g1');
    });
  }

  for (final code in ['NETWORK_ERROR', 'INTERNAL_ERROR', 'TOKEN_EXPIRED']) {
    testWidgets('$code at verify: still being confirmed', (tester) async {
      final outcome = await pay(
        tester,
        FakePayments(heldAt: HeldAt.verify, code: code),
      );
      expect(outcome, isA<PendingOutcome>());
      expect(
        (outcome! as PendingOutcome).message,
        contains('Please do not pay again'),
      );
    });
  }

  testWidgets('a payment the server calls not genuine is a failure', (
    tester,
  ) async {
    final outcome = await pay(
      tester,
      FakePayments(heldAt: HeldAt.verify, code: 'VALIDATION_FAILED'),
    );
    expect(outcome, isA<FailedOutcome>());
  });

  testWidgets('a wallet answer lost on the way says where to look', (
    tester,
  ) async {
    final outcome = await pay(
      tester,
      FakePayments(heldAt: HeldAt.wallet, code: 'NETWORK_ERROR'),
      method: PayMethod.wallet,
    );
    expect(
      (outcome! as FailedOutcome).message,
      contains('My Bookings shows this booking as paid'),
    );
  });
}
