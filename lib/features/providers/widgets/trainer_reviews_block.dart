import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/dates/hf_date.dart';
import '../../../core/theme/tokens.dart';
import '../data/provider_review_models.dart';
import '../trainer_profile_screen.dart';

/// Page 16 Trainer Reviews, drawn inside page 15.
///
/// **Reviews are published anonymously** — the payload carries no author
/// name, and the app must not invent one, so a row is the stars, the date and
/// the words.
///
/// A failed review read shows nothing at all rather than an error: the
/// profile above it is the screen's job, and "no reviews yet" and "the review
/// feed is down" look the same to a customer deciding on a trainer. The
/// aggregate is the one thing that would mislead, and it is only drawn when
/// it was really read.
class TrainerReviewsBlock extends ConsumerWidget {
  const TrainerReviewsBlock({super.key, required this.providerId});

  final String providerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviews = ref.watch(trainerReviewsProvider(providerId));

    return switch (reviews) {
      AsyncData(:final value) => _Loaded(reviews: value),
      _ => const SizedBox.shrink(),
    };
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({required this.reviews});

  final ProviderReviews reviews;

  @override
  Widget build(BuildContext context) {
    final rows = reviews.reviews;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 9),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Reviews',
                  style: TextStyle(
                    fontFamily: HFFonts.display,
                    fontWeight: FontWeight.w400,
                    fontSize: 18,
                    color: HFColors.ink,
                  ),
                ),
              ),
              if (reviews.aggregate.ratingCount > 0)
                Text(
                  '${reviews.aggregate.ratingAvg.toStringAsFixed(1)} '
                  'from ${reviews.aggregate.ratingCount}',
                  style: const TextStyle(
                    fontFamily: HFFonts.body,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: HFColors.softMuted,
                  ),
                ),
            ],
          ),
        ),
        if (rows.isEmpty)
          const Text(
            'No reviews yet. Be the first to train with them.',
            style: TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 10,
              height: 1.7,
              color: HFColors.muted,
            ),
          )
        else
          for (final review in rows) _Review(review: review),
      ],
    );
  }
}

class _Review extends StatelessWidget {
  const _Review({required this.review});

  final PublishedReview review;

  @override
  Widget build(BuildContext context) {
    final published = review.publishedAt;

    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: HFColors.panelSoft,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: HFColors.cardLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var star = 1; star <= 5; star++)
                Icon(
                  star <= review.overallRating.round()
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  size: 13,
                  color: HFColors.ratingStar,
                ),
              const Spacer(),
              Text(
                // dd-mm-yyyy, hard rule 4.
                published == null ? '' : HfDate.format(published),
                style: const TextStyle(
                  fontFamily: HFFonts.body,
                  fontSize: 8,
                  color: HFColors.softMuted,
                ),
              ),
            ],
          ),
          if (review.comment case final comment? when comment.isNotEmpty) ...[
            const SizedBox(height: 7),
            Text(
              comment,
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 10,
                height: 1.7,
                color: HFColors.bodyMuted,
              ),
            ),
          ],
          if (review.tags.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final tag in review.tags)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: HFColors.chipBorder),
                    ),
                    child: Text(
                      tag,
                      style: const TextStyle(
                        fontFamily: HFFonts.body,
                        fontSize: 8,
                        fontWeight: FontWeight.w600,
                        color: HFColors.chipInk,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (review.hasReply) ...[
            const SizedBox(height: 9),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: HFColors.cardFill,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TRAINER’S REPLY',
                    style: TextStyle(
                      fontFamily: HFFonts.body,
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .8,
                      color: HFColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    review.reply!,
                    style: const TextStyle(
                      fontFamily: HFFonts.body,
                      fontSize: 9,
                      height: 1.7,
                      color: HFColors.bodyMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
