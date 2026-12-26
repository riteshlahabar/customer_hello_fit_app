import 'dart:async';

import 'package:flutter/services.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../data/payment_models.dart';
import 'sheet_watch.dart';

/// What the sheet reported. **Proof of nothing** — the caller must send it to
/// `POST /app/customer/payments/verify`, which is the only thing that settles
/// a booking (§3.7: "prevent incorrect confirmation based solely on an
/// unverified client-side payment response").
class GatewayReceipt {
  const GatewayReceipt({
    required this.orderId,
    required this.paymentId,
    required this.signature,
  });

  final String orderId;
  final String paymentId;
  final String signature;
}

/// The customer dismissed the sheet, or it failed before any money moved.
///
/// `cancelled` separates "closed the window" from "the bank declined": the
/// first is an ordinary outcome that returns to the method screen, the second
/// is page 26.
class GatewayFailed implements Exception {
  const GatewayFailed(this.message, {this.cancelled = false, this.code});

  final String message;
  final bool cancelled;
  final int? code;

  @override
  String toString() => message;
}

/// The sheet was open and gave no answer, or one that says nothing about the
/// money. **Not a failure**: a payment may have been made.
class GatewayUnanswered implements Exception {
  const GatewayUnanswered();
}

/// Opens Razorpay's own sheet for an order the server created.
///
/// Mirrors the website's `openGateway` in
/// `hellofit_customer_web/src/lib/payments.ts`, so both surfaces hand the
/// gateway the same options and the same `verify` payload afterwards.
///
/// **`amount` goes in paise.** The API quotes rupees; Razorpay takes the
/// smallest unit, and an un-multiplied figure charges a hundredth of the
/// booking.
class RazorpayGateway {
  RazorpayGateway() : _razorpay = Razorpay();

  final Razorpay _razorpay;
  SheetWatch? _watch;

  /// Ends in a receipt, [GatewayFailed] or [GatewayUnanswered], always.
  Future<GatewayReceipt> open({
    required PaymentOrder order,
    required String name,
    required String email,
    required String mobile,
  }) {
    final done = Completer<GatewayReceipt>();

    void unanswered() {
      if (!done.isCompleted) done.completeError(const GatewayUnanswered());
    }

    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse r) {
      if (done.isCompleted) return;

      final paymentId = r.paymentId;
      final signature = r.signature;

      if (paymentId == null || signature == null) {
        // Razorpay answers without a signature only when the order was not
        // created server-side. Verify would reject the half payload, but the
        // gateway did report a payment.
        return unanswered();
      }

      done.complete(
        GatewayReceipt(
          orderId: r.orderId ?? order.orderId,
          paymentId: paymentId,
          signature: signature,
        ),
      );
    });

    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse r) {
      if (done.isCompleted) return;

      done.completeError(
        GatewayFailed(
          _reason(r),
          cancelled: r.code == Razorpay.PAYMENT_CANCELLED,
          code: r.code,
        ),
      );
    });

    // An external wallet hands the payment off to another app and reports no
    // payment id, so there is nothing to verify. Treated as a dismissal.
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (ExternalWalletResponse _) {
      if (done.isCompleted) return;

      done.completeError(
        const GatewayFailed(
          'That wallet completes outside HelloFit. Please pay with UPI, a '
          'card or net banking.',
          cancelled: true,
        ),
      );
    });

    // The plugin's own event for an answer it does not know.
    _razorpay.on('error', (Object? _) => unanswered());

    final options = <String, dynamic>{
      'key': order.publicKey,
      'order_id': order.orderId,
      'amount': (order.amount * 100).round(),
      'currency': order.currency,
      'name': 'HelloFit',
      'description': 'Fitness session booking',
      'prefill': {'name': name, 'email': email, 'contact': mobile},
      'theme': {'color': '#E33E29'},
    };

    // `open` returns nothing to wait for, so what goes wrong inside it can
    // only be caught by a zone.
    runZonedGuarded(() => _razorpay.open(options), (error, _) {
      if (done.isCompleted) return;

      // The phone refused to open the sheet; anything else went wrong while
      // the sheet's answer was read.
      if (error is PlatformException || error is MissingPluginException) {
        done.completeError(
          const GatewayFailed('The payment gateway could not be opened.'),
        );
      } else {
        unanswered();
      }
    });

    _watch?.stop();
    final watch = _watch = SheetWatch(unanswered);

    return done.future.whenComplete(watch.stop);
  }

  /// Razorpay's `message` is sometimes a JSON blob rather than a sentence.
  /// The customer reads this, so a blob is replaced with plain words.
  static String _reason(PaymentFailureResponse r) {
    if (r.code == Razorpay.PAYMENT_CANCELLED) {
      return 'Payment cancelled.';
    }
    if (r.code == Razorpay.NETWORK_ERROR) {
      return 'The payment gateway could not be reached.';
    }

    final message = r.message?.trim() ?? '';

    return message.isEmpty || message.startsWith('{')
        ? 'The payment did not go through.'
        : message;
  }

  /// Must be called when the screen that opened the sheet goes away, or the
  /// plugin keeps its listeners and a second payment fires the first one too.
  void dispose() {
    _watch?.stop();
    _razorpay.clear();
  }
}
