import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_result.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_page_title.dart';
import '../../booking/flow/widgets/flow_parts.dart';
import '../data/question_models.dart';
import '../data/questionnaire_repository.dart';
import 'questionnaire_providers.dart';
import 'widgets/question_form.dart';
import 'widgets/questions_loader.dart';

/// The AFTER_BOOKING questions → `POST /app/bookings/:id/answers`.
///
/// Shown straight after a booking is created, and again from the booking
/// detail's "Complete health questionnaire" prompt. **Skippable** — the
/// default until the client rules (`q?`): skip, then finish it later from the
/// booking detail.
///
/// [next] is where the customer goes once done or skipped (Checkout, right
/// after a create); null pops back to whoever opened it.
class AfterBookingScreen extends ConsumerWidget {
  const AfterBookingScreen({
    super.key,
    required this.bookingId,
    required this.categoryId,
    this.next,
  });

  final String bookingId;

  /// The category of the booked service.
  final String categoryId;
  final Widget Function()? next;

  static Future<void> push(
    BuildContext context,
    String bookingId, {
    required String categoryId,
    Widget Function()? next,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => AfterBookingScreen(
        bookingId: bookingId,
        categoryId: categoryId,
        next: next,
      ),
    ),
  );

  void _leave(BuildContext context) {
    final nav = Navigator.of(context);
    if (next case final build?) {
      nav.pushReplacement(MaterialPageRoute<void>(builder: (_) => build()));
    } else {
      nav.pop();
    }
  }

  Future<Map<String, String>> _submit(
    BuildContext context,
    WidgetRef ref,
    List<QuestionAnswer> answers,
  ) async {
    final result = await ref
        .read(questionnaireRepositoryProvider)
        .submitAfterBooking(bookingId, answers);
    if (!context.mounted) return const {};

    switch (result) {
      case ApiSuccess():
        ref.read(afterBookingDoneProvider.notifier).markDone(bookingId);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Health questionnaire submitted')),
        );
        _leave(context);
        return const {};
      case ApiFailure() && final failure:
        final errors = answerFieldErrors(failure);
        return errors.isEmpty ? {'': failure.message} : errors;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: HFColors.ivory,
      appBar: flowAppBar('HEALTH QUESTIONNAIRE'),
      body: QuestionsLoader(
        stage: QuestionStage.afterBooking,
        categoryId: categoryId,
        builder: (questions) => QuestionForm(
          questions: questions,
          header: const [HFPageTitle(eyebrow: 'BEFORE YOUR FIRST SESSION')],
          submitLabel: 'Submit',
          onSubmit: (answers, _) => _submit(context, ref, answers),
          secondary: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: TextButton(
              onPressed: () => _leave(context),
              child: const Text(
                'Skip for now',
                style: TextStyle(
                  fontFamily: HFFonts.body,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: HFColors.muted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
