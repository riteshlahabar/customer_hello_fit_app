import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_result.dart';
import '../../core/network/no_auto_retry.dart';
import '../../core/providers.dart';
import '../../core/theme/tokens.dart';
import '../favourites/saved_trainers_controller.dart';
import 'data/provider_models.dart';
import 'data/provider_review_models.dart';
import 'widgets/trainer_profile_head.dart';
import 'widgets/trainer_reviews_block.dart';
import 'widgets/trainer_services_block.dart';

/// `GET /providers/:id`. Public, so it answers before sign-in.
///
/// Read afresh each time the profile opens, so a rate the admin changed is
/// seen. The page holds it while a booking started from it is on top.
final trainerProfileProvider = FutureProvider.autoDispose
    .family<ProviderDetail, String>((ref, id) async {
      final result = await ref.watch(providerRepositoryProvider).provider(id);

      return switch (result) {
        ApiSuccess(:final data) => data,
        ApiFailure(:final message) => throw Exception(message),
      };
    }, retry: noAutoRetry);

/// `GET /instructors/:id/reviews` — page 16, drawn inside page 15.
///
/// Separate from the profile so a dead review feed cannot take the profile
/// down with it: the reviews block shows nothing, and the booking information
/// above it still stands.
final trainerReviewsProvider = FutureProvider.family<ProviderReviews, String>((
  ref,
  id,
) async {
  final result = await ref.watch(providerRepositoryProvider).reviews(id);

  return switch (result) {
    ApiSuccess(:final data) => data,
    ApiFailure(:final message) => throw Exception(message),
  };
});

/// Page 15, Trainer Profile — **the destination every trainer card in the app
/// was missing** (client, 27-11-2026: *"can saved trainers link to real time,
/// link it"*).
///
/// Until now the rail on page 09, the tiles on page 10 and the cards on page
/// 43 all opened a stand-in naming this page. The API has been ready since
/// the data layer was written; this is the screen.
///
/// **Page 16 Trainer Reviews is drawn inside this one**, not pushed: the
/// design is the same list with the same aggregate, and `GET
/// /instructors/:id/reviews` is one call. A separate screen would be a second
/// copy of the same block.
///
/// **The services block books** (client, 04-12-2026). Tapping a service opens
/// the packages it is sold on, and `Book Session` there starts the flow on
/// this trainer, this service and that package — page 17 onwards, with the
/// trainer step skipped because the trainer is already known. Page 27's pill
/// still runs the service-first flow unchanged. →
/// `widgets/trainer_services_block.dart`, `trainer_booking_start.dart`
class TrainerProfileScreen extends ConsumerWidget {
  const TrainerProfileScreen({super.key, required this.providerId});

  final String providerId;

  static Future<void> push(BuildContext context, String providerId) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TrainerProfileScreen(providerId: providerId),
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(trainerProfileProvider(providerId));
    final saved = ref.watch(savedTrainerIdsProvider).value ?? const <String>{};

    return Scaffold(
      backgroundColor: HFColors.ivory,
      appBar: AppBar(
        backgroundColor: HFColors.ivory,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: HFColors.ink,
        title: const Text(
          'TRAINER PROFILE',
          style: TextStyle(
            fontFamily: HFFonts.display,
            fontWeight: FontWeight.w400,
            fontSize: 19,
            letterSpacing: .3,
          ),
        ),
      ),
      body: RefreshIndicator(
        color: HFColors.primary,
        onRefresh: () async {
          ref.invalidate(trainerProfileProvider(providerId));
          ref.invalidate(trainerReviewsProvider(providerId));
          // The page shows its own failure; the pull only has to end.
          try {
            await ref.read(trainerProfileProvider(providerId).future);
          } catch (_) {}
        },
        child: switch (profile) {
          AsyncData(:final value) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, HFSpacing.xl),
            children: [
              TrainerProfileHead(
                trainer: value,
                saved: saved.contains(value.id),
                onToggleSaved: () =>
                    ref.read(savedTrainerIdsProvider.notifier).toggle(value.id),
              ),
              TrainerServicesBlock(trainer: value),
              TrainerReviewsBlock(providerId: providerId),
            ],
          ),
          AsyncError(:final error) => _Failed(
            message: error.toString().replaceFirst('Exception: ', ''),
          ),
          _ => const Center(
            child: CircularProgressIndicator(color: HFColors.primary),
          ),
        },
      ),
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(28, 70, 28, 28),
      children: [
        Text(
          // A 404 here means the provider is no longer publicly visible —
          // suspended, KYC lapsed, or no approved service — which is a real
          // answer and is worth saying as the server words it.
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 11,
            height: 1.7,
            color: HFColors.muted,
          ),
        ),
        const SizedBox(height: HFSpacing.sm),
        const Text(
          'Pull down to try again.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 10,
            color: HFColors.softMuted,
          ),
        ),
      ],
    );
  }
}
