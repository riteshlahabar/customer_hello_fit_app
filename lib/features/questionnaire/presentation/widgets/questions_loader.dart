import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/tokens.dart';
import '../../../booking/flow/widgets/flow_failed.dart';
import '../../data/question_models.dart';
import '../questionnaire_providers.dart';

/// Loads one stage's questions and hands them to [builder]; a failed read
/// offers a retry rather than letting the customer past a mandatory step.
class QuestionsLoader extends ConsumerWidget {
  const QuestionsLoader({
    super.key,
    required this.stage,
    required this.categoryId,
    required this.builder,
  });

  final QuestionStage stage;

  /// The category being booked, whose last answers fill the form in.
  final String categoryId;
  final Widget Function(List<Question> questions) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final questions = bookingQuestionsProvider((
      stage: stage,
      categoryId: categoryId,
    ));

    return switch (ref.watch(questions)) {
      AsyncData(:final value) => builder(value),
      AsyncError(:final error) => ListView(
        children: [
          FlowFailed(
            message: error.toString().replaceFirst('Exception: ', ''),
            onRetry: () => ref.invalidate(questions),
          ),
        ],
      ),
      _ => const Center(
        child: CircularProgressIndicator(color: HFColors.primary),
      ),
    };
  }
}
