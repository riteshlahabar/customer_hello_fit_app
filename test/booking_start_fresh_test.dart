import 'package:customer_app/core/providers.dart';
import 'package:customer_app/core/theme/app_theme.dart';
import 'package:customer_app/features/booking/start/booking_start_screen.dart';
import 'package:customer_app/features/booking/start/widgets/package_option.dart';
import 'package:customer_app/features/booking/start/widgets/service_radio_list.dart';
import 'package:customer_app/features/catalog/data/catalog_models.dart';
import 'package:customer_app/features/questionnaire/domain/before_trainer_answers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_catalog.dart';

/// A service the admin added stayed unseen until the app was restarted. Each
/// opening of the booking start reads the list again; the steps inside one
/// booking do not.
void main() {
  const yoga = ServiceCategory(
    id: 'Yoga',
    name: 'Yoga',
    slug: 'yoga',
    serviceCount: 1,
  );
  const answers = BeforeTrainerAnswers(serviceId: 'Yoga', answers: []);
  const starts = {
    'the booking start': BookingStartScreen(),
    'the booking start of a category': BookingStartScreen(
      category: yoga,
      categoryAnswers: answers,
    ),
  };

  for (final MapEntry(key: name, value: screen) in starts.entries) {
    group(name, () {
      late FakeCatalog server;
      late NavigatorState nav;

      Future<void> push(WidgetTester tester, Widget page) async {
        nav.push(MaterialPageRoute<void>(builder: (_) => page));
        await tester.pumpAndSettle();
      }

      Future<void> back(WidgetTester tester) async {
        nav.pop();
        await tester.pumpAndSettle();
      }

      Future<void> open(WidgetTester tester) async {
        server = FakeCatalog();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [catalogRepositoryProvider.overrideWithValue(server)],
            child: MaterialApp(theme: AppTheme.light(), home: const Scaffold()),
          ),
        );
        nav = tester.state(find.byType(Navigator));
        await push(tester, screen);
      }

      testWidgets('opened again, it shows what the admin has now', (
        tester,
      ) async {
        await open(tester);
        expect(find.text('Hatha Yoga'), findsOneWidget);

        server.serviceNames = ['Power Yoga'];
        await back(tester);
        await push(tester, screen);

        expect(find.text('Power Yoga'), findsOneWidget);
        expect(find.text('Hatha Yoga'), findsNothing);
        expect(server.serviceReads, 2);
      });

      testWidgets('a step forward and back keeps the list and the choices', (
        tester,
      ) async {
        await open(tester);
        await tester.tap(find.text('Hatha Yoga'));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(PackageOption));
        await tester.pumpAndSettle();

        await push(tester, const Scaffold(body: Text('the trainer list')));
        await back(tester);

        expect(server.serviceReads, 1);
        final list = tester.widget<ServiceRadioList>(
          find.byType(ServiceRadioList),
        );
        expect(list.selected?.name, 'Hatha Yoga');
        final pack = tester.widget<PackageOption>(find.byType(PackageOption));
        expect(pack.selected, isTrue);
      });
    });
  }
}
