import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../data/profile_models.dart';

/// One saved address on page 42.
///
/// The area and city are shown but never editable — the server resolves both
/// from the pincode (`address-geo.ts`), so they are an answer, not a field.
class AddressCard extends StatelessWidget {
  const AddressCard({
    super.key,
    required this.address,
    required this.onEdit,
    required this.onDelete,
    this.onMakeDefault,
  });

  final Address address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  /// Null on the address that already is the default.
  final VoidCallback? onMakeDefault;

  @override
  Widget build(BuildContext context) {
    final place = [
      address.areaName,
      address.cityName,
    ].where((part) => part != null && part.isNotEmpty).join(', ');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: HFColors.listCardFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: address.isDefault ? HFColors.primary : HFColors.listCardBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  address.label,
                  style: const TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: HFColors.ink,
                  ),
                ),
              ),
              if (address.isDefault)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: HFColors.bookingOkWash,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'DEFAULT',
                    style: TextStyle(
                      fontFamily: HFFonts.body,
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .4,
                      color: HFColors.bookingOkInk,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            address.line1,
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 10,
              height: 1.6,
              color: HFColors.bodyMuted,
            ),
          ),
          if (address.landmark case final landmark?
              when landmark.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              'Near $landmark',
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 9,
                color: HFColors.muted,
              ),
            ),
          ],
          const SizedBox(height: 3),
          Text(
            place.isEmpty
                ? 'PIN ${address.pincode}'
                : '$place · ${address.pincode}',
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: HFColors.softMuted,
            ),
          ),
          const Divider(height: 19, color: HFColors.cardLine),
          Row(
            children: [
              _Action(label: 'Edit', onTap: onEdit),
              if (onMakeDefault case final makeDefault?) ...[
                const SizedBox(width: 14),
                _Action(label: 'Make default', onTap: makeDefault),
              ],
              const Spacer(),
              _Action(label: 'Remove', onTap: onDelete, destructive: true),
            ],
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 2),
        child: Text(
          label.toUpperCase(),
          style: TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: .4,
            color: destructive ? HFColors.logoutInk : HFColors.primary,
          ),
        ),
      ),
    );
  }
}
