import 'package:customer_app/core/network/api_result.dart';
import 'package:customer_app/features/questionnaire/data/question_models.dart';
import 'package:customer_app/features/questionnaire/data/questionnaire_repository.dart';
import 'package:customer_app/features/questionnaire/domain/answer_rules.dart';
import 'package:customer_app/features/questionnaire/presentation/questionnaire_providers.dart';
import 'package:customer_app/features/questionnaire/presentation/widgets/question_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// A repeat booking opens the questions filled in, and editable (client,
/// 22-12-2026).
Question row(
  String id,
  String type, {
  Map<String, dynamic>? previous,
  List<String> options = const [],
  List<String> tiers = const [],
}) => Question.fromJson({
  'id': id,
  'question': 'Question $id',
  'answerType': type,
  'options': options,
  'allowedExperienceOptions': tiers,
  'sortOrder': 1,
  'previousAnswer': previous,
});

Map<String, dynamic> was(
  String answer, {
  List<String>? choices,
  String? details,
}) => {'answer': answer, 'choices': choices, 'details': details};

List<Question> filled() => [
  row('medical', 'YES_NO', previous: was('Yes'), tiers: const ['PT_SP_3Y_PLUS']),
  row('injury', 'YES_NO_DETAILS', previous: was('Yes', details: 'Left knee')),
  row('doctor', 'TEXT', previous: was('Dr Rao')),
  row(
    'list',
    'MULTI_CHOICE',
    options: const ['Asthma', 'Back pain, lower', 'None'],
    previous: was('Back pain, lower', choices: const ['Back pain, lower']),
  ),
];

/// The tick boxes sit on a tinted card, which Flutter reports in debug builds.
/// That is how the form already looked; anything else still fails the test.
Future<void> ignoringTintedTickBoxes(Future<void> Function() body) async {
  final report = FlutterError.onError;
  FlutterError.onError = (details) {
    final known = details.exceptionAsString().startsWith(
      'ListTile background color or ink splashes may be invisible.',
    );
    if (!known) report?.call(details);
  };
  try {
    await body();
  } finally {
    FlutterError.onError = report;
  }
}

class _FakeRepository implements QuestionnaireRepository {
  final asked = <(QuestionStage, String)>[];

  @override
  Future<ApiResult<List<Question>>> questions(
    QuestionStage stage, {
    String categoryId = '',
  }) async {
    asked.add((stage, categoryId));
    return ApiSuccess(filled());
  }

  @override
  Future<ApiResult<void>> submitAfterBooking(
    String bookingId,
    List<QuestionAnswer> answers,
  ) => throw UnimplementedError();
}

void main() {
  test('previous answers open as they were given', () {
    final values = previousValues(filled());
    expect(validateAnswers(filled(), values), isEmpty);
    expect(toAnswers(filled(), values).map((a) => a.toJson()), [
      {'questionId': 'medical', 'answer': 'Yes'},
      {'questionId': 'injury', 'answer': 'Yes', 'details': 'Left knee'},
      {'questionId': 'doctor', 'answer': 'Dr Rao'},
      {
        'questionId': 'list',
        'answer': ['Back pain, lower'],
      },
    ]);
  });

  test('a question with no previous answer is still mandatory', () {
    final questions = [...filled(), row('new', 'TEXT')];
    final errors = validateAnswers(questions, previousValues(questions));
    expect(errors.keys, ['new']);
  });

  group('the form', () {
    late List<QuestionAnswer> sent;
    late List<String> restricted;

    Future<void> pump(WidgetTester tester, List<Question> questions) {
      tester.view.physicalSize = const Size(1200, 4000);
      addTearDown(tester.view.reset);
      return tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuestionForm(
              questions: questions,
              header: const [],
              submitLabel: 'Continue',
              onSubmit: (answers, restrictIds) async {
                sent = answers;
                restricted = restrictIds;
                return const {};
              },
            ),
          ),
        ),
      );
    }

    testWidgets('an unchanged Yes restricts trainers', (tester) async {
      await ignoringTintedTickBoxes(() async {
        await pump(tester, filled());
        expect(find.text('Left knee'), findsOneWidget);
        expect(find.text('Dr Rao'), findsOneWidget);
        expect(
          tester
              .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
              .map((box) => box.value),
          [false, true, false],
        );
        await tester.tap(find.text('Continue'));
        await tester.pump();
      });
      expect(restricted, ['medical']);
      expect(sent.first.answer, 'Yes');
    });

    testWidgets('edited to No, it does not', (tester) async {
      await ignoringTintedTickBoxes(() async {
        await pump(tester, filled());
        await tester.tap(find.text('No').first);
        await tester.pump();
        await tester.enterText(find.byType(TextField).last, 'Dr Shah');
        await tester.tap(find.text('Continue'));
        await tester.pump();
      });
      expect(restricted, isEmpty);
      expect(sent.first.answer, 'No');
      expect(sent[2].answer, 'Dr Shah');
    });

    testWidgets('answers arriving late never replace typing', (tester) async {
      await pump(tester, [row('doctor', 'TEXT')]);
      await tester.enterText(find.byType(TextField), 'Dr Shah');
      await pump(tester, [row('doctor', 'TEXT', previous: was('Dr Rao'))]);
      expect(find.text('Dr Shah'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pump();
      expect(sent.single.answer, 'Dr Shah');
    });
  });

  test('previous answers are read per form and never cached', () async {
    final repository = _FakeRepository();
    final container = ProviderContainer(
      overrides: [questionnaireRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    final form = bookingQuestionsProvider((
      stage: QuestionStage.beforeTrainer,
      categoryId: 'yoga',
    ));

    for (var opened = 0; opened < 2; opened++) {
      final screen = container.listen(form, (_, _) {});
      await container.read(form.future);
      screen.close();
      await container.pump();
    }
    await container.read(questionsProvider(QuestionStage.beforeTrainer).future);

    expect(repository.asked, const [
      (QuestionStage.beforeTrainer, 'yoga'),
      (QuestionStage.beforeTrainer, 'yoga'),
      (QuestionStage.beforeTrainer, ''),
    ]);
  });
}
