import 'package:customer_app/core/network/api_result.dart';
import 'package:customer_app/core/providers.dart';
import 'package:customer_app/core/theme/app_theme.dart';
import 'package:customer_app/features/booking/flow/widgets/flow_failed.dart';
import 'package:customer_app/features/booking/start/booking_start_screen.dart';
import 'package:customer_app/features/catalog/catalog_providers.dart';
import 'package:customer_app/features/catalog/data/catalog_models.dart';
import 'package:customer_app/features/explore/explore_screen.dart';
import 'package:customer_app/features/providers/data/provider_models.dart';
import 'package:customer_app/features/providers/data/provider_repository.dart';
import 'package:customer_app/features/questionnaire/data/question_models.dart';
import 'package:customer_app/features/questionnaire/domain/before_trainer_answers.dart';
import 'package:customer_app/features/questionnaire/presentation/questionnaire_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_catalog.dart';

/// A read that failed and a catalogue with nothing in it are two answers. The
/// customer with no signal was told "nothing is published".
void main() {
  Future<void> open(
    WidgetTester tester,
    FakeCatalog server,
    Widget screen, [
    List<Override> overrides = const [],
  ]) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogRepositoryProvider.overrideWithValue(server),
          ...overrides,
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(body: screen),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void expectFailed() {
    expect(find.byType(FlowFailed), findsOneWidget);
    expect(find.text(FakeCatalog.down), findsOneWidget);
    expect(find.textContaining('published'), findsNothing);
    expect(find.textContaining('matches your answers'), findsNothing);
  }

  Future<void> tryAgain(WidgetTester tester) async {
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
  }

  group('Explore', () {
    const empty = 'No category is published yet.';

    testWidgets('a failure shows the message, and the retry loads the list', (
      tester,
    ) async {
      final server = FakeCatalog()..offline = true;
      await open(tester, server, const ExploreScreen());

      expectFailed();
      expect(find.text('0 categories'), findsNothing);

      await tryAgain(tester);
      expectFailed();

      server.offline = false;
      await tryAgain(tester);
      expect(find.byType(FlowFailed), findsNothing);
      expect(find.text('Yoga'), findsOneWidget);
      expect(find.text('1 category'), findsOneWidget);
    });

    testWidgets('a real empty answer keeps its own words', (tester) async {
      await open(
        tester,
        FakeCatalog()..categoryNames = [],
        const ExploreScreen(),
      );

      expect(find.text(empty), findsOneWidget);
      expect(find.byType(FlowFailed), findsNothing);
    });

    testWidgets('a pull that fails ends, and keeps the rows', (tester) async {
      final server = FakeCatalog();
      await open(tester, server, const ExploreScreen());

      server.offline = true;
      await tester.fling(find.text('Yoga'), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final scope = ProviderScope.containerOf(
        tester.element(find.byType(ExploreScreen)),
      );
      expect(scope.read(serviceCategoriesProvider).hasError, isTrue);
      expect(find.byType(RefreshProgressIndicator), findsNothing);
      expect(find.text('Yoga'), findsOneWidget);
    });
  });

  const yoga = ServiceCategory(
    id: 'Yoga',
    name: 'Yoga',
    slug: 'yoga',
    serviceCount: 1,
  );
  const answers = BeforeTrainerAnswers(serviceId: 'Yoga', answers: []);
  const starts = {
    'the booking start': (
      screen: BookingStartScreen(),
      empty: 'No service is published yet, so nothing can be booked.',
    ),
    'the booking start of a category': (
      screen: BookingStartScreen(category: yoga, categoryAnswers: answers),
      empty: 'No trainer in this category matches your answers yet.',
    ),
  };

  for (final MapEntry(key: name, value: start) in starts.entries) {
    group(name, () {
      testWidgets('a failure shows the message, and the retry loads it', (
        tester,
      ) async {
        final server = FakeCatalog()..offline = true;
        await open(tester, server, start.screen);
        expectFailed();

        server.offline = false;
        await tryAgain(tester);
        expect(find.byType(FlowFailed), findsNothing);
        expect(find.text('Hatha Yoga'), findsOneWidget);
      });

      testWidgets('a real empty answer keeps its own words', (tester) async {
        await open(tester, FakeCatalog()..serviceNames = [], start.screen);

        expect(find.text(start.empty), findsOneWidget);
        expect(find.byType(FlowFailed), findsNothing);
      });
    });
  }

  testWidgets('the retry also re-reads the questions, when they failed', (
    tester,
  ) async {
    var questionsDown = true;
    await open(
      tester,
      FakeCatalog(),
      BookingStartScreen(
        category: yoga,
        categoryAnswers: const BeforeTrainerAnswers(
          serviceId: 'Yoga',
          answers: [],
          restrictQuestionIds: ['medical'],
        ),
      ),
      [
        providerRepositoryProvider.overrideWithValue(_AnyTrainer()),
        questionsProvider(QuestionStage.beforeTrainer).overrideWith(
          (ref) async => questionsDown
              ? throw Exception(FakeCatalog.down)
              : const <Question>[],
        ),
      ],
    );
    expectFailed();

    questionsDown = false;
    await tryAgain(tester);
    expect(find.text('Hatha Yoga'), findsOneWidget);
  });
}

/// `GET /providers` with one trainer for whatever is asked.
class _AnyTrainer implements ProviderRepository {
  @override
  dynamic noSuchMethod(Invocation call) => call.memberName == #search
      ? Future<ApiResult<List<ProviderSummary>>>.value(
          ApiSuccess([
            ProviderSummary.fromJson(const {'id': 'trainer'}),
          ]),
        )
      : super.noSuchMethod(call);
}
