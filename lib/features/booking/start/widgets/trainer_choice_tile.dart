import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../providers/data/provider_models.dart';
import '../../../providers/trainer_profile_screen.dart';

/// A trainer row in the booking flow: tap the card to **read** page 15, tap
/// `SELECT` to **book** them.
///
/// Two targets because page 15 lost its `BOOK` button on 28-11-2026 — the
/// profile is now something you read, not somewhere you book from, so the
/// choice has to be made here. Its own tile rather than page 10's
/// `ExploreTrainerTile`: that one carries the saved heart and opens the
/// profile on tap, and neither is this screen's job.
class TrainerChoiceTile extends StatelessWidget {
  const TrainerChoiceTile({
    super.key,
    required this.trainer,
    required this.onSelect,
  });

  final ProviderSummary trainer;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: HFColors.listCardFill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: HFColors.listCardBorder),
        ),
        child: Row(
          children: [
            _Photo(url: trainer.photoUrl),
            const SizedBox(width: 11),
            Expanded(child: _Detail(trainer: trainer)),
            const SizedBox(width: 9),
            _SelectButton(onTap: onSelect),
          ],
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: 46,
      height: 46,
      color: HFColors.taupe,
      alignment: Alignment.center,
      child: const Icon(Icons.person, size: 22, color: Colors.white),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(11),
      child: url == null || url!.isEmpty
          ? placeholder
          : Image.network(
              url!,
              width: 46,
              height: 46,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.trainer});

  final ProviderSummary trainer;

  @override
  Widget build(BuildContext context) {
    final meta = [
      if (trainer.experienceYears > 0) '${trainer.experienceYears} yrs',
      if (trainer.hasReviews)
        '${trainer.rating.toStringAsFixed(1)} ★ (${trainer.ratingCount})'
      else
        'New on HelloFit',
      if (trainer.languages.isNotEmpty) trainer.languages.take(2).join(', '),
    ].join(' · ');

    return GestureDetector(
      onTap: () => TrainerProfileScreen.push(context, trainer.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            trainer.name,
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: HFColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            meta,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 9,
              color: HFColors.muted,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'View profile',
            style: TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 8,
              fontWeight: FontWeight.w700,
              letterSpacing: .6,
              color: HFColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectButton extends StatelessWidget {
  const _SelectButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: HFColors.primary,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          child: Text(
            'SELECT',
            style: TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: .9,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
