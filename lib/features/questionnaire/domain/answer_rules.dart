import '../data/question_models.dart';

/// What the customer has entered for one question so far. Pure, no Flutter.
class AnswerValue {
  const AnswerValue({this.choice, this.text = '', this.picked = const {}});

  /// `Yes` / `No` for the two Yes/No types.
  final String? choice;

  /// TEXT's answer, or YES_NO_DETAILS's details.
  final String text;

  /// MULTI_CHOICE's ticked options.
  final Set<String> picked;

  AnswerValue copyWith({String? choice, String? text, Set<String>? picked}) =>
      AnswerValue(
        choice: choice ?? this.choice,
        text: text ?? this.text,
        picked: picked ?? this.picked,
      );
}

/// What the form opens with: the previous answers, for the customer to check
/// and edit. A question without one stays blank and must be answered.
Map<String, AnswerValue> previousValues(List<Question> questions) => {
  for (final q in questions)
    if (q.previousAnswer case final previous?)
      q.id: switch (q.answerType) {
        AnswerType.yesNo || AnswerType.yesNoDetails => AnswerValue(
          choice: previous.answer,
          text: previous.details ?? '',
        ),
        AnswerType.text => AnswerValue(text: previous.answer),
        AnswerType.multiChoice => AnswerValue(
          picked: previous.choices.toSet(),
        ),
      },
};

const answerYes = 'Yes';
const answerNo = 'No';

/// "None of the above" and its kin: an option that means "nothing applies".
bool isNoneOption(String option) =>
    option.trim().toLowerCase().startsWith('none');

/// Ticking [option]: a "none" option clears the rest, any other clears the
/// "none" options.
Set<String> toggleOption(Set<String> current, String option) {
  if (current.contains(option)) return {...current}..remove(option);
  if (isNoneOption(option)) return {option};
  return {...current.where((o) => !isNoneOption(o)), option};
}

/// The client-side check, the same rules as `answer.rules.ts`. Returns the
/// message per question id; empty means every answer is complete.
Map<String, String> validateAnswers(
  List<Question> questions,
  Map<String, AnswerValue> values,
) {
  final errors = <String, String>{};
  for (final q in questions) {
    final v = values[q.id] ?? const AnswerValue();
    final message = switch (q.answerType) {
      AnswerType.yesNo => v.choice == null ? 'Please answer Yes or No' : null,
      AnswerType.yesNoDetails =>
        v.choice == null
            ? 'Please answer Yes or No'
            : v.choice == answerYes && v.text.trim().isEmpty
            ? 'Please describe, since you answered Yes'
            : null,
      AnswerType.text =>
        v.text.trim().isEmpty ? 'This answer is required' : null,
      AnswerType.multiChoice =>
        v.picked.isEmpty ? 'Please choose at least one option' : null,
    };
    if (message != null) errors[q.id] = message;
  }
  return errors;
}

/// The wire form, in question order. Call after [validateAnswers] is empty.
List<QuestionAnswer> toAnswers(
  List<Question> questions,
  Map<String, AnswerValue> values,
) => [
  for (final q in questions)
    if (values[q.id] case final v?)
      switch (q.answerType) {
        AnswerType.yesNo => QuestionAnswer(questionId: q.id, answer: v.choice!),
        AnswerType.yesNoDetails => QuestionAnswer(
          questionId: q.id,
          answer: v.choice!,
          details: v.choice == answerYes ? v.text.trim() : null,
        ),
        AnswerType.text => QuestionAnswer(
          questionId: q.id,
          answer: v.text.trim(),
        ),
        // Option order, not tap order, so the stored list reads like the form.
        AnswerType.multiChoice => QuestionAnswer(
          questionId: q.id,
          answer: [
            for (final o in q.options)
              if (v.picked.contains(o)) o,
          ],
        ),
      },
];

/// Ids of the questions answered Yes whose `allowedExperienceOptions` is
/// non-empty — sent as `questionIds` on the trainer search, so the server
/// works out the same qualified trainers the booking create will enforce.
List<String> restrictingQuestionIds(
  List<Question> questions,
  Map<String, AnswerValue> values,
) => [
  for (final q in questions)
    if (q.allowedExperienceOptions.isNotEmpty &&
        values[q.id]?.choice == answerYes)
      q.id,
];
