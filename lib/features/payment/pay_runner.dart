import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_result.dart';
import '../../core/providers.dart';
import '../profile/profile_providers.dart';
import 'data/payment_models.dart';
import 'gateway/razorpay_gateway.dart';
import 'pay_method.dart';

/// How a settlement ended. Page 24 runs the sequence and reads this once.
sealed class PayOutcome {
  const PayOutcome();
}

/// The server confirmed it. `result` carries the invoice and how many
/// sessions the confirmation offered to a provider (§4.7).
class PaidOutcome extends PayOutcome {
  const PaidOutcome(this.result);

  final PaymentResult result;
}

/// Money did not move: a declined card, a dropped network, a short wallet.
/// `cancelled` means the customer closed the sheet, which page 24 treats as a
/// return to the method screen rather than a failure to report.
class FailedOutcome extends PayOutcome {
  const FailedOutcome(
    this.message, {
    this.cancelled = false,
    this.paymentId,
    this.methodLabel,
  });

  final String message;
  final bool cancelled;
  final String? paymentId;
  final String? methodLabel;
}

/// Neither paid nor failed: the gateway holds the money and captures it by
/// itself, or it came too late and is [refunded]. Never to be paid again.
class PendingOutcome extends PayOutcome {
  const PendingOutcome(
    this.message, {
    required this.methodLabel,
    required this.refunded,
    this.paymentId,
  });

  final String message;
  final bool refunded;
  final String methodLabel;
  final String? paymentId;
}

/// Any of the calls below can be the one that answers `PAYMENT_PENDING` or
/// `PAYMENT_REFUNDED`.
PayOutcome _refused(
  ApiFailure<Object?> failure, {
  required String methodLabel,
  String? paymentId,
  String then = '',
}) => switch (failure.code) {
  ApiErrorCode.paymentPending ||
  ApiErrorCode.paymentRefunded => PendingOutcome(
    failure.message,
    refunded: failure.code == ApiErrorCode.paymentRefunded,
    methodLabel: methodLabel,
    paymentId: paymentId,
  ),
  _ => FailedOutcome(
    '${failure.message}$then',
    methodLabel: methodLabel,
    paymentId: paymentId,
  ),
};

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
Future<PayOutcome> runPayment({
  required WidgetRef ref,
  required String bookingId,
  required PayMethod method,
  required RazorpayGateway gateway,
}) async {
  final payments = ref.read(paymentRepositoryProvider);

  if (method == PayMethod.wallet) {
    final paid = await payments.payFromWallet(bookingId);

    return switch (paid) {
      ApiSuccess(:final data) => PaidOutcome(data),
      final ApiFailure<PaymentResult> failure => _refused(
        failure,
        methodLabel: PayMethod.wallet.title,
      ),
    };
  }

  final opened = await payments.createOrder(bookingId);

  if (opened case final ApiFailure<PaymentOrder> failure) {
    return _refused(failure, methodLabel: PayMethod.online.title);
  }

  final order = (opened as ApiSuccess<PaymentOrder>).data;

  if (order.isDevelopmentGateway) {
    final settled = await payments.devSettle(bookingId);

    return switch (settled) {
      ApiSuccess(:final data) => PaidOutcome(data),
      final ApiFailure<PaymentResult> failure => _refused(
        failure,
        paymentId: order.paymentId,
        methodLabel: 'Development gateway',
      ),
    };
  }

  final GatewayReceipt receipt;

  try {
    final profile = await ref.read(customerProfileProvider.future);

    receipt = await gateway.open(
      order: order,
      name: profile.name,
      email: profile.email ?? '',
      mobile: profile.mobile,
    );
  } on GatewayFailed catch (failure) {
    return FailedOutcome(
      failure.message,
      cancelled: failure.cancelled,
      paymentId: order.paymentId,
      methodLabel: PayMethod.online.title,
    );
  }

  final verified = await payments.verify(
    bookingId: bookingId,
    gatewayOrderId: receipt.orderId,
    gatewayPaymentId: receipt.paymentId,
    signature: receipt.signature,
    // Keyed on the gateway payment, so a retried verify returns the original
    // result instead of settling twice.
    idempotencyKey: 'app-${receipt.paymentId}',
  );

  return switch (verified) {
    ApiSuccess(:final data) => PaidOutcome(data),
    final ApiFailure<PaymentResult> failure => _refused(
      failure,
      // Money may well have left the account — never tell the customer it did
      // not. The webhook reconciles it, so point them at My Bookings.
      then:
          ' If an amount was debited it will be reconciled — check My '
          'Bookings shortly.',
      paymentId: receipt.paymentId,
      methodLabel: PayMethod.online.title,
    ),
  };
}
