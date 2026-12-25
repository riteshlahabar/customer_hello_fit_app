import 'package:customer_app/core/providers.dart';
import 'package:customer_app/core/theme/app_theme.dart';
import 'package:customer_app/features/booking/flow/booking_location_screen.dart';
import 'package:customer_app/features/booking/start/widgets/package_option.dart';
import 'package:customer_app/features/favourites/saved_trainers_controller.dart';
import 'package:customer_app/features/profile/data/profile_models.dart';
import 'package:customer_app/features/profile/profile_providers.dart';
import 'package:customer_app/features/providers/data/provider_review_models.dart';
import 'package:customer_app/features/providers/trainer_profile_screen.dart';
import 'package:customer_app/features/questionnaire/data/question_models.dart';
import 'package:customer_app/features/questionnaire/presentation/questionnaire_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_catalog.dart';
import 'fake_providers.dart';

/// A trainer's rates stayed as first read until the app was restarted. Each
/// opening of the profile reads them again; a booking started from it and
/// stepped back out of does not.
void main() {
  late FakeProviders providers;
  late NavigatorState nav;

  Future<void> openProfile(WidgetTester tester) async {
    nav.push(
      MaterialPageRoute<void>(
        builder: (_) => const TrainerProfileScreen(providerId: 't'),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    nav.pop();
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> start(WidgetTester tester) async {
    providers = FakeProviders();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogRepositoryProvider.overrideWithValue(FakeCatalog()),
          providerRepositoryProvider.overrideWithValue(providers),
          savedTrainerIdsProvider.overrideWith(_NoneSaved.new),
          trainerReviewsProvider(
            't',
          ).overrideWith((ref) async => ProviderReviews.fromJson(const {})),
          questionsProvider(
            QuestionStage.beforeTrainer,
          ).overrideWith((ref) async => const <Question>[]),
          customerAddressesProvider.overrideWith((ref) async => <Address>[]),
        ],
        child: MaterialApp(theme: AppTheme.light(), home: const Scaffold()),
      ),
    );
    nav = tester.state(find.byType(Navigator));
    await openProfile(tester);
  }

  testWidgets('opened again, the profile shows the rates of now', (
    tester,
  ) async {
    await start(tester);
    expect(find.textContaining('500'), findsOneWidget);

    providers.rate = 650;
    await back(tester);
    await openProfile(tester);

    expect(providers.profileReads, 2);
    expect(find.textContaining('650'), findsOneWidget);
    expect(find.textContaining('500'), findsNothing);
  });

  testWidgets('a booking step forward and back keeps the profile and choice', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('Hatha Yoga'));
    await tap(tester, find.byType(PackageOption));
    await tap(tester, find.text('Book Session'));
    expect(find.byType(BookingLocationScreen), findsOneWidget);

    await back(tester);
    expect(
      tester.widget<PackageOption>(find.byType(PackageOption)).selected,
      isTrue,
    );
    expect(providers.profileReads, 1);
  });

  testWidgets('a failed read shows at once, and a pull recovers', (
    tester,
  ) async {
    await start(tester);
    await back(tester);
    providers.offline = true;
    await openProfile(tester);
    expect(find.text(FakeCatalog.down), findsOneWidget);
    expect(providers.profileReads, 2);

    Future<void> pull() async {
      await tester.fling(
        find.text('Pull down to try again.'),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();
    }

    await pull();
    expect(tester.takeException(), isNull);
    expect(find.text(FakeCatalog.down), findsOneWidget);

    providers.offline = false;
    await pull();
    expect(find.text('Hatha Yoga'), findsOneWidget);
  });

  testWidgets('pulled down, the open profile is read again', (tester) async {
    await start(tester);
    providers.rate = 650;
    await tester.fling(find.text('Services'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(providers.profileReads, 2);
    expect(find.textContaining('650'), findsOneWidget);
  });
}

class _NoneSaved extends SavedTrainerIds {
  @override
  Future<Set<String>> build() async => const {};
}
