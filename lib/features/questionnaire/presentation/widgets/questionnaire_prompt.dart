import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/tokens.dart';
import '../../data/question_models.dart';
import '../after_booking_screen.dart';
import '../questionnaire_providers.dart';

/// "Complete your questions" on My Bookings' card and the booking detail,
/// highlighted (client, 22-12-2026) until the AFTER_BOOKING set is in. Hidden while the questions load, when there are
/// none, on a cancelled booking, and once answered — by `BE`'s flag or by a
/// submit from this app.
class QuestionnairePrompt extends ConsumerWidget {
  const QuestionnairePrompt({
    super.key,
    required this.bookingId,
    required this.categoryId,
    required this.answered,
    required this.cancelled,
  });

  final String bookingId;
  final String categoryId;
  final bool answered;
  final bool cancelled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doneHere = ref.watch(afterBookingDoneProvider).contains(bookingId);
    final questions = ref
        .watch(questionsProvider(QuestionStage.afterBooking))
        .value;
    if (answered || cancelled || doneHere) return const SizedBox.shrink();
    if (questions == null || questions.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Material(
        color: HFColors.iconWash,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => AfterBookingScreen.push(
            context,
            bookingId,
            categoryId: categoryId,
          ),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: HFColors.primary, width: 1.5),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.assignment_outlined,
                  size: 20,
                  color: HFColors.primary,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Complete your questions',
                    style: TextStyle(
                      fontFamily: HFFonts.body,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: HFColors.ink,
                    ),
                  ),
                ),
                _AnswerNow(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The filled pill on the right. The whole box is the tap target.
class _AnswerNow extends StatelessWidget {
  const _AnswerNow();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: HFColors.primary,
        borderRadius: BorderRadius.circular(9),
      ),
      child: const Text(
        'Answer now',
        style: TextStyle(
          fontFamily: HFFonts.body,
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}
