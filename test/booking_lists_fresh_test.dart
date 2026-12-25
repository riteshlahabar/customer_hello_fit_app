import 'package:customer_app/core/providers.dart';
import 'package:customer_app/core/theme/app_theme.dart';
import 'package:customer_app/features/booking/flow/booking_draft.dart';
import 'package:customer_app/features/booking/flow/booking_location_screen.dart';
import 'package:customer_app/features/booking/start/booking_start_screen.dart';
import 'package:customer_app/features/booking/start/trainer_pick_screen.dart';
import 'package:customer_app/features/booking/start/widgets/package_option.dart';
import 'package:customer_app/features/booking/start/widgets/trainer_choice_tile.dart';
import 'package:customer_app/features/profile/data/profile_models.dart';
import 'package:customer_app/features/profile/profile_providers.dart';
import 'package:customer_app/features/providers/data/provider_models.dart';
import 'package:customer_app/features/providers/widgets/trainer_services_block.dart';
import 'package:customer_app/features/questionnaire/data/question_models.dart';
import 'package:customer_app/features/questionnaire/presentation/questionnaire_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_catalog.dart';
import 'fake_providers.dart';

/// A price the admin changed, or a trainer they approved, stayed unseen until
/// the app was restarted. Each new booking reads both lists again; the steps
/// inside one booking do not.
void main() {
  late FakeCatalog catalog;
  late FakeProviders providers;
  late ProviderContainer container;
  late NavigatorState nav;

  Future<void> back(WidgetTester tester) async {
    nav.pop();
    await tester.pumpAndSettle();
  }

  Future<void> push(WidgetTester tester, Widget page) async {
    nav.push(MaterialPageRoute<void>(builder: (_) => page));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, Widget page) async {
    container = ProviderContainer(
      overrides: [
        catalogRepositoryProvider.overrideWithValue(catalog),
        providerRepositoryProvider.overrideWithValue(providers),
        questionsProvider(
          QuestionStage.beforeTrainer,
        ).overrideWith((ref) async => const <Question>[]),
        customerAddressesProvider.overrideWith((ref) async => <Address>[]),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: AppTheme.light(), home: const Scaffold()),
      ),
    );
    nav = tester.state(find.byType(Navigator));
    await push(tester, page);
  }

  bool packChosen(WidgetTester tester) =>
      tester.widget<PackageOption>(find.byType(PackageOption)).selected;

  setUp(() {
    catalog = FakeCatalog();
    providers = FakeProviders();
  });

  group('the booking start', () {
    const start = BookingStartScreen();

    Future<void> toTrainers(WidgetTester tester) async {
      await tap(tester, find.text('Hatha Yoga'));
      await tap(tester, find.byType(PackageOption));
      await tap(tester, find.text('Choose Trainer'));
      expect(find.byType(TrainerPickScreen), findsOneWidget);
    }

    testWidgets('opened again, it shows the packages and trainers of now', (
      tester,
    ) async {
      await open(tester, start);
      await toTrainers(tester);
      expect(find.text('Asha Rao'), findsOneWidget);

      catalog.packageName = 'Monthly';
      providers.trainerNames = ['Asha Rao', 'Ravi Kale'];
      await back(tester);
      await back(tester);
      await push(tester, start);
      await toTrainers(tester);

      expect(find.byType(TrainerChoiceTile), findsNWidgets(2));
      expect(providers.reads, 2);
      await back(tester);
      expect(find.text('Monthly'), findsOneWidget);
      expect(find.text('Starter'), findsNothing);
      expect(catalog.packageReads, 2);
    });

    testWidgets('steps forward and back read nothing again, keep the choices', (
      tester,
    ) async {
      await open(tester, start);
      await toTrainers(tester);
      await tap(tester, find.text('SELECT'));
      expect(find.byType(BookingLocationScreen), findsOneWidget);

      await back(tester);
      expect(find.text('Asha Rao'), findsOneWidget);
      await back(tester);
      expect(packChosen(tester), isTrue);
      expect(container.read(bookingDraftProvider)?.instructorId, 'Asha Rao');

      await tap(tester, find.text('Choose Trainer'));
      expect(find.text('Asha Rao'), findsOneWidget);
      expect(catalog.packageReads, 1);
      expect(providers.reads, 1);
    });

    testWidgets('scrolled away and back, the packages are not read again', (
      tester,
    ) async {
      catalog.serviceNames = [for (var i = 0; i < 40; i++) 'Service $i'];
      await open(tester, start);
      await tap(tester, find.text('Service 0'));
      final list = find.byType(ListView);
      await tester.drag(list, const Offset(0, -6000));
      await tester.pumpAndSettle();
      await tap(tester, find.byType(PackageOption));

      await tester.drag(list, const Offset(0, 6000));
      await tester.pumpAndSettle();
      expect(find.byType(PackageOption, skipOffstage: false), findsNothing);
      await tester.drag(list, const Offset(0, -6000));
      await tester.pumpAndSettle();

      expect(packChosen(tester), isTrue);
      expect(catalog.packageReads, 1);
    });
  });

  group('a trainer profile', () {
    final trainer = ProviderDetail.fromJson(const {
      'id': 't',
      'name': 'Asha Rao',
      'services': [
        {'id': 's', 'name': 'Hatha Yoga', 'price': 500},
      ],
    });
    final profile = Scaffold(
      body: ListView(children: [TrainerServicesBlock(trainer: trainer)]),
    );

    testWidgets('opened again, it shows the packages of now', (tester) async {
      await open(tester, profile);
      await tap(tester, find.text('Hatha Yoga'));
      expect(find.text('Starter'), findsOneWidget);

      catalog.packageName = 'Monthly';
      await back(tester);
      await push(tester, profile);
      await tap(tester, find.text('Hatha Yoga'));

      expect(find.text('Monthly'), findsOneWidget);
      expect(find.text('Starter'), findsNothing);
    });

    testWidgets('a step forward and back keeps the packages and the choice', (
      tester,
    ) async {
      await open(tester, profile);
      await tap(tester, find.text('Hatha Yoga'));
      await tap(tester, find.byType(PackageOption));
      await tap(tester, find.text('Book Session'));
      expect(find.byType(BookingLocationScreen), findsOneWidget);

      await back(tester);
      expect(packChosen(tester), isTrue);
      expect(catalog.packageReads, 1);
    });
  });
}
