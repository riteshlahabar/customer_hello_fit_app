import 'package:customer_app/features/payment/data/payment_models.dart';
import 'package:customer_app/features/payment/pay_method.dart';
import 'package:customer_app/features/payment/widgets/method_options.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pages 22 and 23 offer the two methods the backend actually serves, and the
/// wallet row has to refuse a balance that cannot cover the booking —
/// `POST /payments/wallet` has no partial payment.
void main() {
  Widget host({required double payable, WalletBalance? wallet}) => MaterialApp(
        home: Scaffold(
          body: MethodOptions(
            selected: PayMethod.online,
            onPick: (_) {},
            payable: payable,
            wallet: wallet,
          ),
        ),
      );

  testWidgets('both methods are offered, and no third one', (tester) async {
    await tester.pumpWidget(host(payable: 1324));

    expect(find.text('Pay online'), findsOneWidget);
    expect(find.text('HelloFit Wallet'), findsOneWidget);
    // The designs' other two rows have no endpoint behind them.
    expect(find.textContaining('Cash'), findsNothing);
    expect(find.textContaining('Net Banking'), findsNothing);
  });

  testWidgets('a wallet that covers the booking shows its balance', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        payable: 1324,
        wallet: const WalletBalance(balance: 2000, currency: 'INR'),
      ),
    );

    expect(find.text('Balance ₹2,000'), findsOneWidget);
  });

  testWidgets('a short wallet says so rather than offering a failed pay', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        payable: 1324,
        wallet: const WalletBalance(balance: 300, currency: 'INR'),
      ),
    );

    expect(
      find.text('Balance ₹300 — not enough for this booking'),
      findsOneWidget,
    );
  });

  testWidgets('no wallet read at all is not an error', (tester) async {
    await tester.pumpWidget(host(payable: 1324));

    expect(find.text('Balance unavailable'), findsOneWidget);
  });

  test('every method names itself and what it does', () {
    for (final method in PayMethod.values) {
      expect(method.title, isNotEmpty);
      expect(method.subtitle, isNotEmpty);
    }
  });
}
