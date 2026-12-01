import 'package:flutter/material.dart';

import '../../../../core/text/initials.dart';
import '../../../../core/theme/tokens.dart';
import '../../../profile/data/profile_models.dart';

/// Page 20's trainer header and its address block, split out of
/// `summary_parts.dart` under the 200-line rule.
///
/// The avatar is initials when there is no photograph — the same reason pages
/// 09 and 40 draw initials.
class SummaryTrainerRow extends StatelessWidget {
  const SummaryTrainerRow({
    super.key,
    required this.name,
    required this.sub,
    this.photoUrl,
  });

  final String name;
  final String sub;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 55,
          height: 55,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: HFColors.searchFill,
            borderRadius: BorderRadius.circular(15),
          ),
          child: photoUrl == null || photoUrl!.isEmpty
              ? Center(
                  child: Text(
                    hfInitials(name),
                    style: const TextStyle(
                      fontFamily: HFFonts.display,
                      fontWeight: FontWeight.w400,
                      fontSize: 18,
                      color: HFColors.locationInk,
                    ),
                  ),
                )
              : Image.network(photoUrl!, fit: BoxFit.cover),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontFamily: HFFonts.body,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: HFColors.ink,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                sub,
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
      ],
    );
  }
}

/// The `.address` block — the label, then the lines as written.
class SummaryAddress extends StatelessWidget {
  const SummaryAddress({super.key, required this.address});

  final Address address;

  @override
  Widget build(BuildContext context) {
    final lines = [
      address.line1,
      address.line2,
      address.landmark,
      [
        address.areaName,
        address.cityName,
      ].whereType<String>().where((p) => p.isNotEmpty).join(', '),
    ].whereType<String>().where((l) => l.isNotEmpty).join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          address.label,
          style: const TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: HFColors.ink,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          '$lines – ${address.pincode}',
          style: const TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 10,
            height: 1.6,
            color: HFColors.captionInk,
          ),
        ),
      ],
    );
  }
}
