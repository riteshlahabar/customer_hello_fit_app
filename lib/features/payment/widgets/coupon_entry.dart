import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Page 21's `.entry` — the code field with the orange APPLY, and the REMOVE
/// it becomes once a code is on the draft.
///
/// The code is upper-cased as it is typed, as the design does
/// (`text-transform:uppercase`), so what the customer sees is what is sent.
class CouponEntry extends StatefulWidget {
  const CouponEntry({
    super.key,
    required this.busy,
    required this.applied,
    required this.onApply,
    required this.onRemove,
  });

  final bool busy;
  final String? applied;
  final ValueChanged<String> onApply;
  final VoidCallback onRemove;

  @override
  State<CouponEntry> createState() => _State();
}

class _State extends State<CouponEntry> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _apply() {
    final code = _code.text.trim().toUpperCase();
    if (code.isNotEmpty) widget.onApply(code);
  }

  void _remove() {
    _code.clear();
    widget.onRemove();
  }

  @override
  Widget build(BuildContext context) {
    final applied = widget.applied;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
        color: HFColors.tileFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: HFColors.searchBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.local_offer_outlined,
              size: 16, color: HFColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: applied == null
                ? TextField(
                    controller: _code,
                    textCapitalization: TextCapitalization.characters,
                    onSubmitted: (_) => _apply(),
                    style: const TextStyle(
                      fontFamily: HFFonts.body,
                      fontSize: 11,
                      letterSpacing: .6,
                      color: HFColors.ink,
                    ),
                    decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: 'Enter coupon code',
                      hintStyle: TextStyle(
                        fontFamily: HFFonts.body,
                        fontSize: 11,
                        letterSpacing: 0,
                        color: HFColors.softMuted,
                      ),
                    ),
                  )
                : Text(
                    '$applied applied',
                    style: const TextStyle(
                      fontFamily: HFFonts.body,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: HFColors.bookingOkInk,
                    ),
                  ),
          ),
          if (applied == null)
            GestureDetector(
              onTap: widget.busy ? null : _apply,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                decoration: BoxDecoration(
                  color: HFColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: widget.busy
                    ? const SizedBox.square(
                        dimension: 11,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.6,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'APPLY',
                        style: TextStyle(
                          fontFamily: HFFonts.body,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
              ),
            )
          else
            GestureDetector(
              onTap: _remove,
              child: const Text(
                'REMOVE',
                style: TextStyle(
                  fontFamily: HFFonts.body,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: HFColors.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
