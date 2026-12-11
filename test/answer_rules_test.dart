import 'package:customer_app/features/questionnaire/data/question_models.dart';
import 'package:customer_app/features/questionnaire/domain/answer_rules.dart';
import 'package:flutter_test/flutter_test.dart';

Question q(String id, AnswerType type, {List<String> allowed = const []}) =>
    Question(
      id: id,
      question: id,
      answerType: type,
      options: const ['Back pain', 'Diabetes', 'None of the above'],
      allowedExperienceOptions: allowed,
      sortOrder: 0,
    );

void main() {
  final questions = [
    q('a', AnswerType.yesNo, allowed: const ['Tier 3']),
    q('b', AnswerType.yesNoDetails),
    q('c', AnswerType.text),
    q('d', AnswerType.multiChoice),
  ];

  test('every question is mandatory', () {
    expect(validateAnswers(questions, {}).keys, ['a', 'b', 'c', 'd']);
  });

  test('Yes on YES_NO_DETAILS needs details', () {
    final errors = validateAnswers(questions, {
      'a': const AnswerValue(choice: answerNo),
      'b': const AnswerValue(choice: answerYes),
      'c': const AnswerValue(text: 'x'),
      'd': const AnswerValue(picked: {'Diabetes'}),
    });
    expect(errors.keys, ['b']);
  });

  test('None of the above clears the rest, and the rest clear it', () {
    var picked = toggleOption({}, 'Back pain');
    picked = toggleOption(picked, 'Diabetes');
    picked = toggleOption(picked, 'None of the above');
    expect(picked, {'None of the above'});
    expect(toggleOption(picked, 'Diabetes'), {'Diabetes'});
  });

  test(
    'a Yes on a restricting question restricts; details ride only on Yes',
    () {
      final values = {
        'a': const AnswerValue(choice: answerYes),
        'b': const AnswerValue(choice: answerNo, text: 'ignored'),
        'c': const AnswerValue(text: ' fine '),
        'd': const AnswerValue(picked: {'Diabetes', 'Back pain'}),
      };
      expect(restrictingQuestionIds(questions, values), ['a']);
      final wire = toAnswers(questions, values).map((a) => a.toJson()).toList();
      expect(wire[1].containsKey('details'), isFalse);
      expect(wire[2]['answer'], 'fine');
      expect(wire[3]['answer'], ['Back pain', 'Diabetes']);
    },
  );
}
