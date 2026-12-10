import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../data/question_models.dart';
import '../../domain/answer_rules.dart';
import 'answer_inputs.dart';

/// One question card: the question with its red `*`, the input its
/// `answerType` calls for, and its own inline error.
class QuestionField extends StatefulWidget {
  const QuestionField({
    super.key,
    required this.number,
    required this.question,
    required this.value,
    required this.error,
    required this.onChanged,
  });

  final int number;
  final Question question;
  final AnswerValue value;
  final String? error;
  final ValueChanged<AnswerValue> onChanged;

  @override
  State<QuestionField> createState() => _QuestionFieldState();
}

class _QuestionFieldState extends State<QuestionField> {
  late final _text = TextEditingController(text: widget.value.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Widget _input() {
    final v = widget.value;
    final hasError = widget.error != null;

    return switch (widget.question.answerType) {
      AnswerType.yesNo => YesNoChoice(
        value: v.choice,
        onChanged: (c) => widget.onChanged(v.copyWith(choice: c)),
      ),
      AnswerType.yesNoDetails => Column(
        children: [
          YesNoChoice(
            value: v.choice,
            onChanged: (c) => widget.onChanged(v.copyWith(choice: c)),
          ),
          if (v.choice == answerYes) ...[
            const SizedBox(height: 10),
            AnswerTextBox(
              controller: _text,
              hint: 'Please give details *',
              hasError: hasError,
              onChanged: (t) => widget.onChanged(v.copyWith(text: t)),
            ),
          ],
        ],
      ),
      AnswerType.text => AnswerTextBox(
        controller: _text,
        hint: 'Your answer',
        hasError: hasError,
        onChanged: (t) => widget.onChanged(v.copyWith(text: t)),
      ),
      AnswerType.multiChoice => MultiChoiceField(
        options: widget.question.options,
        picked: v.picked,
        onChanged: (p) => widget.onChanged(v.copyWith(picked: p)),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final error = widget.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: HFColors.listCardFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: error != null ? HFColors.bookingCancelInk : HFColors.cardLine,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: '${widget.number}. ${widget.question.question}',
              children: const [
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: HFColors.primary),
                ),
              ],
            ),
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 12,
              height: 1.5,
              fontWeight: FontWeight.w600,
              color: HFColors.ink,
            ),
          ),
          const SizedBox(height: 10),
          _input(),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                error,
                style: const TextStyle(
                  fontFamily: HFFonts.body,
                  fontSize: 10,
                  color: HFColors.bookingCancelInk,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
