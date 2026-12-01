import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../profile/data/profile_models.dart';

/// Page 17's `.nearby` row — the design's radio list.
///
/// **The rows are the customer's saved addresses, not "popular nearby
/// areas".** A session is booked to an `addressId` (`POST /bookings`) and the
/// start times are computed against that address (`GET /slots`), so an area
/// the customer has no address in cannot be booked to. The design's `.distance`
/// cell ("1.2 km") has no field behind it — the same reason page 10 drops
/// "2.5 km away" — so the right-hand cell carries the default badge instead.
class AddressOptionRow extends StatelessWidget {
  const AddressOptionRow({
    super.key,
    required this.address,
    required this.selected,
    required this.onTap,
  });

  final Address address;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final place = [
      address.areaName,
      address.cityName,
    ].whereType<String>().where((p) => p.isNotEmpty).join(', ');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: HFColors.cardLine)),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: HFColors.cardFill,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.home_outlined,
                size: 16,
                color: HFColors.locationInk,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    address.label,
                    style: const TextStyle(
                      fontFamily: HFFonts.body,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: HFColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    place.isEmpty
                        ? '${address.line1} – ${address.pincode}'
                        : '$place – ${address.pincode}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: HFFonts.body,
                      fontSize: 9,
                      height: 1.5,
                      color: HFColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            if (address.isDefault)
              const Padding(
                padding: EdgeInsets.only(left: 6),
                child: Text(
                  'DEFAULT',
                  style: TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .8,
                    color: HFColors.softMuted,
                  ),
                ),
              ),
            const SizedBox(width: 8),
            _Radio(selected: selected),
          ],
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 17,
      height: 17,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? HFColors.primary : HFColors.dotInactive,
          width: selected ? 5 : 1.5,
        ),
      ),
    );
  }
}
