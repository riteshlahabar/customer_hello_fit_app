import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_result.dart';
import '../../../core/providers.dart';
import '../data/question_models.dart';
import '../domain/before_trainer_answers.dart';
import 'before_trainer_screen.dart';
import 'questionnaire_providers.dart';

/// Asks the BEFORE_TRAINER questions for [serviceId] and holds the answers
/// for the booking create. Null when the customer backed out. The form opens
/// with the answers of the customer's last booking in [categoryId].
///
/// With [reuse], answers already held for this service are returned without
/// asking again — the Explore card asks first, then page "Book a session"
/// must not ask twice in the same flow.
Future<BeforeTrainerAnswers?> askBeforeTrainer(
  BuildContext context,
  WidgetRef ref, {
  required String serviceId,
  required String serviceName,
  required String categoryId,
  bool reuse = false,
}) async {
  final store = ref.read(beforeTrainerAnswersProvider.notifier);
  if (reuse) {
    if (store.forService(serviceId) case final held?) return held;
  }

  // No active question → nothing to ask, nothing to restrict.
  try {
    final questions = await ref.read(
      questionsProvider(QuestionStage.beforeTrainer).future,
    );
    if (questions.isEmpty) {
      final none = BeforeTrainerAnswers(
        serviceId: serviceId,
        answers: const [],
      );
      store.set(none);
      return none;
    }
  } catch (_) {
    // The screen itself shows the failure with a retry.
  }

  if (!context.mounted) return null;
  final answers = await BeforeTrainerScreen.push(
    context,
    serviceId: serviceId,
    serviceName: serviceName,
    categoryId: categoryId,
  );
  if (answers != null) store.set(answers);
  return answers;
}

/// Whether [trainerId] is in the list `GET /providers?questionIds=` returns
/// for [serviceId]. Null when the search could not be made.
Future<bool?> trainerQualifiedForRestricted(
  WidgetRef ref, {
  required String serviceId,
  required String questionIds,
  required String trainerId,
}) async {
  final repo = ref.read(providerRepositoryProvider);
  // `limit` is capped at 48 by the DTO; ten pages is far past any roster.
  for (var page = 1; page <= 10; page++) {
    final result = await repo.search(
      serviceId: serviceId,
      questionIds: questionIds,
      page: page,
      limit: 48,
    );
    switch (result) {
      case ApiFailure():
        return null;
      case ApiSuccess(:final data):
        if (data.any((t) => t.id == trainerId)) return true;
        if (data.length < 48) return false;
    }
  }
  return false;
}
