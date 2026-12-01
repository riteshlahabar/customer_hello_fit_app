import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/text/money.dart';
import '../../../core/theme/tokens.dart';
import '../pay_method.dart';

/// Page 24's whole body: the spinner, the amount, a rotating status line and
/// the "do not close this screen" warning.
///
/// **The status line is cosmetic and says so.** The design rotates three
/// captions on a timer; the app has no progress events to report — `verify`
/// is one await — so the same three captions rotate on the same timer rather
/// than claiming to know which step the gateway is on. The wallet path has no
/// gateway at all, so it reads its own single line.
class ProcessingBody extends StatefulWidget {
  const ProcessingBody({
    super.key,
    required this.amount,
    required this.method,
  });

  final double amount;
  final PayMethod method;

  @override
  State<ProcessingBody> createState() => _State();
}

class _State extends State<ProcessingBody> {
  static const _gatewaySteps = [
    'Connecting to payment gateway…',
    'Verifying payment details…',
    'Waiting for bank confirmation…',
  ];

  Timer? _timer;
  int _step = 0;

  @override
  void initState() {
    super.initState();

    if (widget.method == PayMethod.online) {
      _timer = Timer.periodic(const Duration(milliseconds: 2400), (_) {
        if (mounted) {
          setState(() => _step = (_step + 1) % _gatewaySteps.length);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final caption = widget.method == PayMethod.wallet
        ? 'Paying from your HelloFit wallet…'
        : _gatewaySteps[_step];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox.square(
            dimension: 58,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: HFColors.primary,
            ),
          ),
          const SizedBox(height: 26),
          const Text(
            'Processing Payment',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: HFFonts.display,
              fontWeight: FontWeight.w400,
              fontSize: 29,
              color: HFColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Please wait while we securely process your payment. '
            'This may take a few moments.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 11,
              height: 1.7,
              color: HFColors.muted,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: HFColors.searchFill,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                const Text(
                  'PAYMENT AMOUNT',
                  style: TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 9,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w700,
                    color: HFColors.muted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  rupees(widget.amount),
                  style: const TextStyle(
                    fontFamily: HFFonts.display,
                    fontWeight: FontWeight.w400,
                    fontSize: 34,
                    color: HFColors.ink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            caption,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 10,
              color: HFColors.bodyMuted,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Please do not close this screen or press back until the '
            'payment is complete.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 9,
              height: 1.6,
              color: HFColors.softMuted,
            ),
          ),
        ],
      ),
    );
  }
}
