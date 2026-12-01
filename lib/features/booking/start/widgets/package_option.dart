import 'package:flutter/material.dart';

import '../../../../core/text/money.dart';
import '../../../../core/theme/tokens.dart';
import '../../../catalog/data/package_models.dart';
import '../package_terms.dart';

/// One package card — the website's `.package-option` button: a radio, the
/// name with its icon, the terms line, and the price with the per-session
/// figure under it.
///
/// The price is the API's, worked for the picked service. It is a label: the
/// amount charged is always `POST /bookings/quote`'s.
class PackageOption extends StatelessWidget {
  const PackageOption({
    super.key,
    required this.pack,
    required this.selected,
    required this.onTap,
  });

  final ServicePackage pack;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Material(
        color: selected ? HFColors.panelSoft : HFColors.listCardFill,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? HFColors.primary : HFColors.listCardBorder,
                width: selected ? 1.4 : 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Radio(selected: selected),
                const SizedBox(width: 11),
                Expanded(child: _Detail(pack: pack)),
                if (pack.price != null) ...[
                  const SizedBox(width: 9),
                  _Price(pack: pack),
                ],
              ],
            ),
          ),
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
      margin: const EdgeInsets.only(top: 2),
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? HFColors.primary : HFColors.cardLine,
          width: 1.6,
        ),
      ),
      child: selected
          ? Center(
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: HFColors.primary,
                ),
              ),
            )
          : null,
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.pack});

  final ServicePackage pack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          pack.icon == null || pack.icon!.isEmpty
              ? pack.name
              : '${pack.icon} ${pack.name}',
          style: const TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: HFColors.ink,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          packageTerms(pack),
          style: const TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 9,
            height: 1.45,
            color: HFColors.muted,
          ),
        ),
      ],
    );
  }
}

class _Price extends StatelessWidget {
  const _Price({required this.pack});

  final ServicePackage pack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          rupees(pack.price!),
          style: const TextStyle(
            fontFamily: HFFonts.display,
            fontWeight: FontWeight.w400,
            fontSize: 17,
            color: HFColors.ink,
          ),
        ),
        if (pack.perSessionPrice != null)
          Text(
            '${rupees(pack.perSessionPrice!)} / session',
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 8,
              color: HFColors.softMuted,
            ),
          ),
      ],
    );
  }
}
