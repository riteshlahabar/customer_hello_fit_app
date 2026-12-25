import 'package:customer_app/app/session_scope.dart';
import 'package:customer_app/core/network/api_result.dart';
import 'package:customer_app/core/providers.dart';
import 'package:customer_app/features/auth/auth_controller.dart';
import 'package:customer_app/features/auth/auth_restore.dart';
import 'package:customer_app/features/auth/data/auth_models.dart';
import 'package:customer_app/features/auth/data/auth_repository.dart';
import 'package:customer_app/features/profile/data/profile_models.dart';
import 'package:customer_app/features/profile/data/profile_repository.dart';
import 'package:customer_app/features/profile/profile_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _user = AuthUser(
  id: 'u1',
  mobile: '9000000001',
  roles: [],
  language: 'en',
  isNewAccount: false,
  hasCustomerProfile: true,
  hasInstructorProfile: false,
);

class _Restorer implements SessionRestorer {
  @override
  Future<AuthState> firstState() async =>
      const AuthSignedIn(user: _user, mode: AppMode.customer);

  @override
  Future<AuthState?> reconcile(AuthUser user) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Auth implements AuthRepository {
  @override
  Future<void> logout() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Profiles implements ProfileRepository {
  @override
  Future<ApiResult<List<Address>>> addresses() async => ApiSuccess([
    Address.fromJson(const {
      'id': 'a1',
      'label': 'Home',
      'line1': 'Flat 4, Lake View',
      'pincode': '411038',
      'isDefault': true,
    }),
  ]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// One customer must never see what the last one loaded (client, 25-12-2026).
void main() {
  testWidgets('logging out drops the addresses held in memory', (tester) async {
    await tester.pumpWidget(
      SessionScope(
        overrides: [
          sessionRestorerProvider.overrideWithValue(_Restorer()),
          authRepositoryProvider.overrideWithValue(_Auth()),
          profileRepositoryProvider.overrideWithValue(_Profiles()),
        ],
        child: MaterialApp(
          home: Consumer(
            builder: (context, ref, _) =>
                switch (ref.watch(authControllerProvider)) {
                  AuthSignedIn() => Text(
                    ref.watch(customerAddressesProvider).value?.first.line1 ??
                        '-',
                  ),
                  AuthSignedOut() => const Text('login'),
                  _ => const Text('splash'),
                },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Flat 4, Lake View'), findsOneWidget);

    ProviderContainer container() =>
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    final before = container();

    await before.read(authControllerProvider.notifier).logout();
    await tester.pumpAndSettle();

    // Straight to the login page: no splash, and no slides again.
    expect(find.text('login'), findsOneWidget);
    expect(container(), isNot(same(before)));
    // Nothing carried over: the next read starts from nothing.
    expect(container().read(customerAddressesProvider).value, isNull);
    await tester.pumpAndSettle();
  });
}
