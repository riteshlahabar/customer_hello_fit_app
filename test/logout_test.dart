import 'package:customer_app/core/theme/app_theme.dart';
import 'package:customer_app/features/auth/auth_controller.dart';
import 'package:customer_app/features/auth/data/auth_models.dart';
import 'package:customer_app/features/profile/widgets/profile_logout_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Log Out on page 40 (client, 27-11-2026).
///
/// The button is the first and only way out of a customer session, so what is
/// worth testing is not that it renders — it is that pressing it actually
/// ends the session rather than looking like it did. `_AuthGate` in
/// `main.dart` picks the root screen off this state, so a state that does not
/// change is a button that does nothing.
class _FakeAuth extends AuthController {
  var logoutCalls = 0;

  /// Overridden so the test never touches the keystore or the API client:
  /// the real `build` wires `onSessionExpired` and kicks off a restore.
  @override
  AuthState build() => const AuthSignedIn(
    user: AuthUser(
      id: 'u1',
      mobile: '9000000001',
      roles: [],
      language: 'en',
      isNewAccount: false,
      hasCustomerProfile: true,
      hasInstructorProfile: false,
    ),
    mode: AppMode.customer,
  );

  @override
  Future<void> logout() async {
    logoutCalls++;
    state = const AuthSignedOut();
  }
}

void main() {
  late _FakeAuth auth;

  Future<ProviderContainer> pumpButton(WidgetTester tester) async {
    auth = _FakeAuth();
    final container = ProviderContainer(
      overrides: [authControllerProvider.overrideWith(() => auth)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(body: ProfileLogoutButton()),
        ),
      ),
    );

    return container;
  }

  testWidgets('the profile screen offers a way out', (tester) async {
    await pumpButton(tester);

    expect(find.text('LOG OUT'), findsOneWidget);
  });

  testWidgets('pressing it ends the session', (tester) async {
    final container = await pumpButton(tester);

    expect(container.read(authControllerProvider), isA<AuthSignedIn>());

    await tester.tap(find.text('LOG OUT'));
    await tester.pump();

    expect(auth.logoutCalls, 1);
    // What `_AuthGate` reads to put the login screen back up. The repository
    // clears all six keystore keys on its own, so the next launch cannot
    // restore the session that was just ended.
    expect(container.read(authControllerProvider), isA<AuthSignedOut>());
  });
}
