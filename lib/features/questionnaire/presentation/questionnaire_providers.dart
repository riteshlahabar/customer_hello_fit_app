import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_result.dart';
import '../data/question_models.dart';
import '../data/questionnaire_repository.dart';
import '../domain/before_trainer_answers.dart';

/// `GET /app/questions?stage=`. Throws on failure: the questions are
/// mandatory, so an empty-looking list must never stand in for a failed read.
final questionsProvider = FutureProvider.family<List<Question>, QuestionStage>((
  ref,
  stage,
) async {
  final result = await ref
      .watch(questionnaireRepositoryProvider)
      .questions(stage);

  return switch (result) {
    ApiSuccess(:final data) => data,
    ApiFailure(:final message) => throw Exception(message),
  };
});

/// The questions a form opens with, each with the customer's own answer from
/// their last booking in the category (client, 22-12-2026).
///
/// Apart from [questionsProvider], which is cached while the app runs: these
/// are one person's health answers, so they are read afresh for every form and
/// dropped when it closes — never shown stale, or to whoever signs in next.
final bookingQuestionsProvider = FutureProvider.autoDispose
    .family<List<Question>, ({QuestionStage stage, String categoryId})>((
      ref,
      key,
    ) async {
      final result = await ref
          .watch(questionnaireRepositoryProvider)
          .questions(key.stage, categoryId: key.categoryId);

      return switch (result) {
        ApiSuccess(:final data) => data,
        ApiFailure(:final message) => throw Exception(message),
      };
    });

/// The BEFORE_TRAINER answers of the booking in progress.
class BeforeTrainerAnswersNotifier extends Notifier<BeforeTrainerAnswers?> {
  @override
  BeforeTrainerAnswers? build() => null;

  void set(BeforeTrainerAnswers answers) => state = answers;

  void clear() => state = null;

  /// The held answers if they were given for [serviceId], else null.
  BeforeTrainerAnswers? forService(String serviceId) =>
      state?.serviceId == serviceId ? state : null;
}

final beforeTrainerAnswersProvider =
    NotifierProvider<BeforeTrainerAnswersNotifier, BeforeTrainerAnswers?>(
      BeforeTrainerAnswersNotifier.new,
    );

/// Bookings whose AFTER_BOOKING set was submitted from this install this run.
/// Hides the booking-detail prompt at once, before `BE` reports it.
class AfterBookingDoneNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void markDone(String bookingId) => state = {...state, bookingId};
}

final afterBookingDoneProvider =
    NotifierProvider<AfterBookingDoneNotifier, Set<String>>(
      AfterBookingDoneNotifier.new,
    );
