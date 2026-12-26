import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_result.dart';
import '../../core/providers.dart';
import '../profile/data/profile_models.dart';
import '../profile/profile_providers.dart';
import 'data/payment_models.dart';
import 'data/payment_repository.dart';
import 'gateway/razorpay_gateway.dart';
import 'pay_method.dart';
import 'pay_outcome.dart';
import 'pay_through_sheet.dart';

export 'pay_outcome.dart';

const _notStarted = 'Your payment could not be started. Please try again.';

/// §3.7's order of operations, and the only place the app settles a booking.
///
///   create order  →  the gateway's own workflow  →  **verify**
///
/// The third step is what confirms the booking; the sheet's callback proves
/// nothing on its own. The server re-checks the signature, re-fetches the
/// payment from the gateway, and the gateway's webhook settles it again
/// independently — so a phone that dies mid-payment still ends up right.
///
/// Three ways it can settle, matching the website's `usePay.ts` exactly:
///
///   * **Wallet** — one server call, no gateway.
///   * **The development gateway** — a server with no `RAZORPAY_*` issues an
///     order with `gateway: 'MANUAL'` and the placeholder `dev_key`, which
///     the real sheet rejects. Handing that to Razorpay is how the website
///     once made "payment not work" (client, 21-11-2026), so the branch is
///     read and `dev-settle` finishes it. **This is the live path on any
///     machine without credentials, including the current API.**
///   * **Razorpay** — the sheet, then verify.
///
/// **It always answers and never throws**: page 24 blocks the back button
/// until it does. Before the sheet a problem is a plain failure; from the
/// sheet on, money can have left, so it is a [PendingOutcome].
Future<PayOutcome> runPayment({
  required WidgetRef ref,
  required String bookingId,
  required PayMethod method,
  required RazorpayGateway gateway,
}) async {
  try {
    final payments = ref.read(paymentRepositoryProvider);

    if (method == PayMethod.wallet) {
      return await _fromWallet(payments, bookingId);
    }

    final opened = await payments.createOrder(bookingId).timeout(payCallLimit);

    if (opened case final ApiFailure<PaymentOrder> failure) {
      return refusedOutcome(failure, methodLabel: method.title);
    }

    final order = (opened as ApiSuccess<PaymentOrder>).data;

    if (order.isDevelopmentGateway) {
      final settled = await payments.devSettle(bookingId).timeout(payCallLimit);

      return switch (settled) {
        ApiSuccess(:final data) => PaidOutcome(data),
        final ApiFailure<PaymentResult> failure => refusedOutcome(
          failure,
          paymentId: order.paymentId,
          methodLabel: 'Development gateway',
        ),
      };
    }

    final who = await _payer(ref).timeout(payCallLimit);

    return switch (who) {
      ApiSuccess(:final data) => await payThroughSheet(
        payments: payments,
        bookingId: bookingId,
        order: order,
        payer: data,
        gateway: gateway,
      ),
      final ApiFailure<CustomerProfile> failure => refusedOutcome(
        failure,
        paymentId: order.paymentId,
        methodLabel: method.title,
      ),
    };
  } catch (error) {
    debugPrint('Payment not started: ${error.runtimeType}');
    return FailedOutcome(_notStarted, methodLabel: method.title);
  }
}

/// The name and number the sheet is filled with. Read from the server when
/// the app does not hold them: the provider keeps an old failure, and re-runs
/// a new one for minutes before it answers.
Future<ApiResult<CustomerProfile>> _payer(WidgetRef ref) async =>
    switch (ref.read(customerProfileProvider).value) {
      final known? => ApiSuccess(known),
      null => await ref.read(profileRepositoryProvider).profile(),
    };

/// One server call. The server marks the booking paid before it takes the
/// money and refuses a second try, so a lost answer may be tried again; the
/// customer is told where to see whether the first one arrived.
Future<PayOutcome> _fromWallet(
  PaymentRepository payments,
  String bookingId,
) async {
  const seeBookings =
      ' If your wallet was charged, My Bookings shows this booking as paid.';

  try {
    final paid = await payments.payFromWallet(bookingId).timeout(payCallLimit);

    return switch (paid) {
      ApiSuccess(:final data) => PaidOutcome(data),
      final ApiFailure<PaymentResult> failure => refusedOutcome(
        failure,
        methodLabel: PayMethod.wallet.title,
        then: failure.code == ApiErrorCode.network ? seeBookings : '',
      ),
    };
  } catch (error) {
    debugPrint('Wallet payment not answered: ${error.runtimeType}');
    return FailedOutcome(
      'We did not get an answer to your payment.$seeBookings',
      methodLabel: PayMethod.wallet.title,
    );
  }
}
