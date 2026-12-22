import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_page_title.dart';
import '../../booking/flow/widgets/flow_parts.dart';
import '../data/question_models.dart';
import '../domain/before_trainer_answers.dart';
import 'widgets/question_form.dart';
import 'widgets/questions_loader.dart';

/// The BEFORE_TRAINER questions — asked once a service is picked and before
/// any trainer list for it is shown (client, 10-12-2026).
///
/// Writes nothing: it pops with the answers, which ride on the booking create.
/// Use `askBeforeTrainer` rather than pushing this directly.
class BeforeTrainerScreen extends StatelessWidget {
  const BeforeTrainerScreen({
    super.key,
    required this.serviceId,
    required this.serviceName,
    required this.categoryId,
  });

  final String serviceId;
  final String serviceName;
  final String categoryId;

  static Future<BeforeTrainerAnswers?> push(
    BuildContext context, {
    required String serviceId,
    required String serviceName,
    required String categoryId,
  }) => Navigator.of(context).push<BeforeTrainerAnswers>(
    MaterialPageRoute(
      builder: (_) => BeforeTrainerScreen(
        serviceId: serviceId,
        serviceName: serviceName,
        categoryId: categoryId,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HFColors.ivory,
      appBar: flowAppBar('HEALTH QUESTIONS'),
      body: QuestionsLoader(
        stage: QuestionStage.beforeTrainer,
        categoryId: categoryId,
        builder: (questions) => QuestionForm(
          questions: questions,
          header: [HFPageTitle(eyebrow: serviceName.toUpperCase())],
          submitLabel: 'Continue',
          onSubmit: (answers, restrictQuestionIds) async {
            Navigator.of(context).pop(
              BeforeTrainerAnswers(
                serviceId: serviceId,
                answers: answers,
                restrictQuestionIds: restrictQuestionIds,
              ),
            );
            return const {};
          },
        ),
      ),
    );
  }
}
