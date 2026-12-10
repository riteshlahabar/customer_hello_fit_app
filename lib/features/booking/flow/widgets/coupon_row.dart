import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/tokens.dart';
import '../../../payment/coupon_screen.dart';
import '../booking_draft.dart';

/// Page 20's `.coupon` row — **a tap target, not an input** (28-11-2026).
///
/// It used to validate a code inline. Page 21 Apply Coupon is the supplied
/// design for that job and it is built now, so the row opens it and shows
/// what came back, the same way page 09's search box hands off to page 10
/// rather than typing in place. One entry point, one place the code is
/// checked.
class CouponRow extends ConsumerWidget {
  const CouponRow({super.key, required this.amount});

  /// What page 21 checks the code against — the current payable.
  final double amount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final applied = ref.watch(bookingDraftProvider)?.couponCode;

    return GestureDetector(
      onTap: () => CouponScreen.push(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: HFColors.tileFill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: HFColors.searchBorder),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.local_offer_outlined,
              size: 16,
              color: HFColors.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                applied == null ? 'Have a coupon?' : '$applied applied',
                style: TextStyle(
                  fontFamily: HFFonts.body,
                  fontSize: 10,
                  fontWeight: applied == null
                      ? FontWeight.w400
                      : FontWeight.w700,
                  color: applied == null
                      ? HFColors.softMuted
                      : HFColors.bookingOkInk,
                ),
              ),
            ),
            Text(
              applied == null ? 'APPLY' : 'CHANGE',
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: HFColors.primary,
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: HFColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}
