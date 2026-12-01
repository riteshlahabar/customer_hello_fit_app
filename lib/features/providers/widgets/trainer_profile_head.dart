import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../data/provider_models.dart';

/// Page 15's hero: the photograph, the name, the rating, and the heart.
///
/// **"Verified" is true by construction**, as on page 10's card: `GET
/// /providers/:id` is a 404 for anyone not publicly visible, so a profile
/// that loads is a provider with an approved service and current KYC. It is
/// not a column.
///
/// A provider nobody has reviewed reads "New on HelloFit" rather than 0.0,
/// which would look like a bad score.
class TrainerProfileHead extends StatelessWidget {
  const TrainerProfileHead({
    super.key,
    required this.trainer,
    required this.saved,
    required this.onToggleSaved,
  });

  final ProviderDetail trainer;
  final bool saved;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final url = trainer.photoUrl;
    final placeholder = Container(
      color: HFColors.taupe,
      alignment: Alignment.center,
      child: const Icon(Icons.person, size: 40, color: Colors.white),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                height: 86,
                width: 86,
                child: url == null || url.isEmpty
                    ? placeholder
                    : Image.network(
                        url,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => placeholder,
                      ),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trainer.name,
                    style: const TextStyle(
                      fontFamily: HFFonts.body,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                      color: HFColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _Rating(trainer: trainer),
                  const SizedBox(height: 5),
                  Text(
                    trainer.experienceYears > 0
                        ? '${trainer.experienceYears} yrs experience · '
                              '${trainer.services.length} services'
                        : '${trainer.services.length} services',
                    style: const TextStyle(
                      fontFamily: HFFonts.body,
                      fontSize: 9,
                      color: HFColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Semantics(
              button: true,
              label: saved ? 'Remove from saved' : 'Save this trainer',
              child: InkWell(
                onTap: onToggleSaved,
                customBorder: const CircleBorder(),
                child: Container(
                  height: 38,
                  width: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: HFColors.roundBorder),
                  ),
                  child: Icon(
                    saved ? Icons.favorite : Icons.favorite_border,
                    size: 17,
                    color: HFColors.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (trainer.specialisations.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 13),
            child: Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                for (final specialism in trainer.specialisations)
                  _Chip(label: specialism),
              ],
            ),
          ),
        if (trainer.bio case final bio? when bio.trim().isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            bio.trim(),
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 10,
              height: 1.8,
              color: HFColors.bodyMuted,
            ),
          ),
        ],
        if (trainer.languages.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              'Speaks ${trainer.languages.join(', ')}',
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 9,
                color: HFColors.softMuted,
              ),
            ),
          ),
      ],
    );
  }
}

class _Rating extends StatelessWidget {
  const _Rating({required this.trainer});

  final ProviderDetail trainer;

  @override
  Widget build(BuildContext context) {
    if (trainer.ratingCount == 0) {
      return const Text(
        'New on HelloFit',
        style: TextStyle(
          fontFamily: HFFonts.body,
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: HFColors.memberVerifiedInk,
        ),
      );
    }

    return Row(
      children: [
        const Icon(Icons.star_rounded, size: 14, color: HFColors.ratingStar),
        const SizedBox(width: 3),
        Text(
          '${trainer.rating.toStringAsFixed(1)} '
          '(${trainer.ratingCount})',
          style: const TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: HFColors.ink,
          ),
        ),
        const SizedBox(width: 8),
        const Icon(Icons.verified, size: 13, color: HFColors.verifiedInk),
        const SizedBox(width: 2),
        const Text(
          'Verified',
          style: TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 8,
            fontWeight: FontWeight.w700,
            color: HFColors.verifiedInk,
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: HFColors.filterPanel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: HFColors.chipBorder),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: HFFonts.body,
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: HFColors.chipInk,
        ),
      ),
    );
  }
}
