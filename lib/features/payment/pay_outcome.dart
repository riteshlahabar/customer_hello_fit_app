import '../../core/network/api_result.dart';
import 'data/payment_models.dart';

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

/// What a refusal by the server means. Any payment call can be the one that
/// answers `PAYMENT_PENDING` or
/// `PAYMENT_REFUNDED`.
PayOutcome refusedOutcome(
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
