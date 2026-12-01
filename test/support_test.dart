import 'package:customer_app/app/customer_tab.dart';
import 'package:customer_app/core/network/api_result.dart';
import 'package:customer_app/core/network/api_client.dart';
import 'package:customer_app/core/providers.dart';
import 'package:customer_app/core/storage/token_store.dart';
import 'package:customer_app/core/theme/app_theme.dart';
import 'package:customer_app/features/support/data/support_repository.dart';
import 'package:customer_app/features/support/support_faq.dart';
import 'package:customer_app/features/support/support_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// The Support tab (client, 27-11-2026), contact-only.
class _FakeSupport extends SupportRepository {
  /// The client is never used — every call is overridden below — but the
  /// constructor wants one, and building it touches no platform channel.
  _FakeSupport(this._contact)
    : super(api: ApiClient(tokenStore: TokenStore()));

  final SupportContact _contact;

  @override
  Future<ApiResult<SupportContact>> contact() async => ApiSuccess(_contact);
}

void main() {
  const full = SupportContact(
    phone: '+91 20 0000 0000',
    whatsapp: '919000000001',
    email: 'support@hellofit.in',
    hours: 'Mon-Sat, 8:00 AM - 8:00 PM',
    address: 'Karve Road, Kothrud, Pune 411029',
  );

  group('the bottom bar', () {
    test('has five cells, and Profile is not one of them', () {
      expect(CustomerTab.navItems, hasLength(5));
      expect(CustomerTab.navItems, contains(CustomerTab.support));
      // Client, 27-11-2026: the profile menu is in the app bar already.
      expect(CustomerTab.navItems, isNot(contains(CustomerTab.profile)));
    });

    test('Profile is still a destination of the shell', () {
      // It has to stay in the enum: `IndexedStack` is keyed by it, and the
      // app bar's button and the sidebar both select it.
      expect(CustomerTab.values, contains(CustomerTab.profile));
    });
  });

  group('the FAQ', () {
    test('searching matches the answer as well as the question', () {
      final booking = supportFaqs.firstWhere(
        (faq) => faq.question.contains('book a trainer'),
      );

      expect(booking.matches('confirm your booking'), isTrue);
      expect(booking.matches('BOOK'), isTrue);
      expect(booking.matches('payout'), isFalse);
    });

    test('an empty query matches everything', () {
      for (final faq in supportFaqs) {
        expect(faq.matches(''), isTrue);
        expect(faq.matches('   '), isTrue);
      }
    });

    test('every topic matches at least one question', () {
      // The rule page 43's chips already follow: a filter that can only ever
      // come back empty is not a filter. It is what dropped the design's
      // "Membership" topic, whose screens are out of scope.
      for (final topic in supportTopics) {
        expect(
          supportFaqs.any((faq) => faq.matches(topic.query)),
          isTrue,
          reason: '"${topic.title}" filters to nothing',
        );
      }
    });

    test('no answer sends the customer to an unbuilt screen', () {
      // Payment History (page 47), My Subscription (45/46) and customer-side
      // reschedule (page 30) do not exist, so no answer may name them.
      for (final faq in supportFaqs) {
        final answer = faq.answer.toLowerCase();
        for (final absent in [
          'payment history',
          'my subscription',
          'reschedule',
        ]) {
          expect(
            answer.contains(absent),
            isFalse,
            reason: '"${faq.question}" points at $absent, which is not built',
          );
        }
      }
    });
  });

  group('the contact block', () {
    Future<void> pump(WidgetTester tester, SupportContact contact) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supportRepositoryProvider.overrideWithValue(
              _FakeSupport(contact),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: SupportScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('draws every configured channel', (tester) async {
      await pump(tester, full);

      expect(find.text('+91 20 0000 0000'), findsOneWidget);
      expect(find.text('support@hellofit.in'), findsOneWidget);
      expect(find.text('919000000001'), findsOneWidget);
      expect(find.text('Mon-Sat, 8:00 AM - 8:00 PM'), findsOneWidget);
    });

    testWidgets('hides the rows it has no value for', (tester) async {
      await pump(
        tester,
        const SupportContact(email: 'support@hellofit.in'),
      );

      expect(find.text('support@hellofit.in'), findsOneWidget);
      expect(find.text('CALL US'), findsNothing);
      expect(find.text('WHATSAPP'), findsNothing);
    });

    testWidgets('says so when nothing is configured at all', (tester) async {
      await pump(tester, const SupportContact());

      expect(
        find.text('Support contact details have not been published yet.'),
        findsOneWidget,
      );
    });

    testWidgets('offers no form — Support is contact-only', (tester) async {
      await pump(tester, full);

      // §3.11's inquiry half needs a module the client declined, so there
      // must be no message box pretending otherwise.
      expect(find.byType(TextField), findsOneWidget); // the FAQ search only
      expect(find.text('Send'), findsNothing);
      expect(find.text('Submit'), findsNothing);
    });
  });
}
