import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/network/api_result.dart';
import '../profile/data/profile_models.dart';
import 'data/payment_models.dart';
import 'data/payment_repository.dart';
import 'gateway/razorpay_gateway.dart';
import 'pay_method.dart';
import 'pay_outcome.dart';

/// Longer than the client's own timeouts put together, a renewed login
/// included. Only a call that would never end meets it.
const payCallLimit = Duration(minutes: 2);

const _notConfirmed =
    'We could not confirm your payment yet. Please do not pay again. Your '
    'booking updates by itself in a few minutes.';

/// The sheet and the verify behind it. **The only failures here are the ones
/// somebody states**: the gateway that nothing was paid, or the server that
/// the payment is not genuine. No answer, or one that cannot be read, is not
/// a failure: the webhook settles it.
Future<PayOutcome> payThroughSheet({
  required PaymentRepository payments,
  required String bookingId,
  required PaymentOrder order,
  required CustomerProfile payer,
  required RazorpayGateway gateway,
}) async {
  var paymentId = order.paymentId;

  try {
    final receipt = await gateway.open(
      order: order,
      name: payer.name,
      email: payer.email ?? '',
      mobile: payer.mobile,
    );
    paymentId = receipt.paymentId;

    final verified = await payments
        .verify(
          bookingId: bookingId,
          gatewayOrderId: receipt.orderId,
          gatewayPaymentId: receipt.paymentId,
          signature: receipt.signature,
          // Keyed on the gateway payment, so a retried verify returns the
          // original result instead of settling twice.
          idempotencyKey: 'app-${receipt.paymentId}',
        )
        .timeout(payCallLimit);

    switch (verified) {
      case ApiSuccess(:final data):
        return PaidOutcome(data);

      case final ApiFailure<PaymentResult> failure
          when failure.code == ApiErrorCode.validationFailed ||
              failure.code == ApiErrorCode.paymentPending ||
              failure.code == ApiErrorCode.paymentRefunded:
        return refusedOutcome(
          failure,
          // Money may well have left the account — never tell the customer it
          // did not. The webhook reconciles it, so point them at My Bookings.
          then:
              ' If an amount was debited it will be reconciled — check My '
              'Bookings shortly.',
          paymentId: paymentId,
          methodLabel: PayMethod.online.title,
        );

      case ApiFailure():
        break;
    }
  } on GatewayFailed catch (failure) {
    return FailedOutcome(
      failure.message,
      cancelled: failure.cancelled,
      paymentId: paymentId,
      methodLabel: PayMethod.online.title,
    );
  } catch (error) {
    debugPrint('Payment not confirmed: ${error.runtimeType}');
  }

  return PendingOutcome(
    _notConfirmed,
    refunded: false,
    methodLabel: PayMethod.online.title,
    paymentId: paymentId,
  );
}
