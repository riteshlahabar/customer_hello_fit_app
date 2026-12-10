import 'package:customer_app/app/customer_tab.dart';
import 'package:customer_app/app/widgets/customer_drawer.dart';
import 'package:customer_app/app/widgets/hf_customer_header.dart';
import 'package:customer_app/core/theme/app_theme.dart';
import 'package:customer_app/core/widgets/hf_logo.dart';
import 'package:customer_app/features/home/home_controller.dart';
import 'package:customer_app/features/profile/data/profile_models.dart';
import 'package:customer_app/features/profile/profile_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

/// One app bar and one sidebar, common to every screen (client, 27-11-2026).
///
/// The shell itself is not pumped here: its `IndexedStack` builds all five
/// tabs at once, so a test of the chrome would have to answer every feed in
/// the app. The bar and the drawer are what the instruction was about, and
/// they are pumped directly.
void main() {
  final profile = CustomerProfile.fromJson(const {
    'id': 'c1',
    'name': 'Aditi Kulkarni',
    'user': {'mobile': '9000000001'},
    'isComplete': true,
  });

  // Riverpod 3 exports Override from misc.dart, not the main library.
  final overrides = <Override>[
    homeUnreadCountProvider.overrideWith((_) async => 3),
    customerProfileProvider.overrideWith(() => _FakeProfile(profile)),
  ];

  Future<void> pumpBar(WidgetTester tester, {VoidCallback? onBack}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            drawer: const CustomerDrawer(),
            body: HFCustomerHeader(title: 'My Bookings', onBack: onBack),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  group('the app bar', () {
    testWidgets('carries the heading, upper-cased, and no logo', (
      tester,
    ) async {
      await pumpBar(tester);

      expect(find.text('MY BOOKINGS'), findsOneWidget);
      // The whole point of the instruction: the mark is out of the bar.
      expect(find.byType(HFLogo), findsNothing);
    });

    testWidgets('every tab has a heading for it', (tester) async {
      for (final tab in CustomerTab.values) {
        expect(tab.heading, isNotEmpty, reason: '${tab.name} has no heading');
      }
    });

    testWidgets('the menu button opens the sidebar', (tester) async {
      await pumpBar(tester);

      expect(find.byType(CustomerDrawer), findsNothing);

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      expect(find.byType(CustomerDrawer), findsOneWidget);
      expect(find.text('Saved Trainers'), findsOneWidget);
      expect(find.text('Help & Support'), findsOneWidget);
    });

    testWidgets('a pushed screen adds a back arrow; the menu stays right', (
      tester,
    ) async {
      var popped = 0;
      await pumpBar(tester, onBack: () => popped++);

      // Client, 10-12-2026: the menu sits beside the bell on every bar.
      expect(find.byIcon(Icons.menu), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pump();

      expect(popped, 1);
    });

    testWidgets('the unread dot follows the real count', (tester) async {
      await pumpBar(tester);

      // Three unread, so the bell is labelled for a screen reader as well as
      // dotted — the badge is not the only carrier of the information.
      expect(
        find.bySemanticsLabel('Notifications, 3 unread'),
        findsOneWidget,
      );
    });
  });

  group('the sidebar', () {
    testWidgets('names who is signed in, and carries Log Out', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: CustomerDrawer()),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Aditi Kulkarni'), findsOneWidget);
      expect(find.text('9000000001'), findsOneWidget);
      // Client, 10-12-2026: the Profile screen's menu, Log Out included,
      // moved into the drawer.
      expect(find.text('Edit Profile'), findsOneWidget);
      expect(find.text('LOG OUT'), findsOneWidget);
    });
  });
}

/// `customerProfileProvider` became an `AsyncNotifier` on 27-11-2026 so a
/// write could publish its own reply (the photo). Overriding one means
/// supplying a notifier, not a future.
class _FakeProfile extends CustomerProfileNotifier {
  _FakeProfile(this._profile);

  final CustomerProfile _profile;

  @override
  Future<CustomerProfile> build() async => _profile;
}
