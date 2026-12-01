import 'package:flutter/material.dart';

import '../../../core/text/money.dart';
import '../../../core/theme/tokens.dart';
import '../data/payment_models.dart';
import '../pay_method.dart';

/// The `.method` / `.option` rows pages 22 and 23 both draw — one widget, not
/// two, because the two designs differ only in their padding.
///
/// The wallet row carries its balance and goes **disabled when it is short**:
/// `POST /payments/wallet` has no partial payment, so offering it would only
/// produce a server error the customer cannot act on.
class MethodOptions extends StatelessWidget {
  const MethodOptions({
    super.key,
    required this.selected,
    required this.onPick,
    required this.payable,
    this.wallet,
  });

  final PayMethod selected;
  final ValueChanged<PayMethod> onPick;
  final double payable;
  final WalletBalance? wallet;

  bool get _walletCovers => (wallet?.balance ?? 0) >= payable;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final method in PayMethod.values)
          _Option(
            method: method,
            selected: method == selected,
            enabled: method != PayMethod.wallet || _walletCovers,
            note: method == PayMethod.wallet ? _walletNote() : null,
            onTap: () => onPick(method),
          ),
      ],
    );
  }

  String _walletNote() {
    final balance = wallet?.balance;

    if (balance == null) return 'Balance unavailable';
    if (_walletCovers) return 'Balance ${rupees(balance)}';

    return 'Balance ${rupees(balance)} — not enough for this booking';
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.method,
    required this.selected,
    required this.enabled,
    required this.onTap,
    this.note,
  });

  final PayMethod method;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final on = selected && enabled;

    return Opacity(
      opacity: enabled ? 1 : .55,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Container(
          margin: const EdgeInsets.only(bottom: 9),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: on ? HFColors.iconWash : HFColors.cardFill,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: on ? HFColors.primary : HFColors.cardBorder,
              width: on ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: HFColors.searchFill,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  method == PayMethod.wallet
                      ? Icons.account_balance_wallet_outlined
                      : Icons.lock_outline,
                  size: 19,
                  color: HFColors.primary,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method.title,
                      style: const TextStyle(
                        fontFamily: HFFonts.body,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: HFColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      note ?? method.subtitle,
                      style: const TextStyle(
                        fontFamily: HFFonts.body,
                        fontSize: 9,
                        height: 1.4,
                        color: HFColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _Radio(on: on),
            ],
          ),
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: on ? HFColors.primary : HFColors.searchOutline,
          width: on ? 5 : 1.5,
        ),
      ),
    );
  }
}
