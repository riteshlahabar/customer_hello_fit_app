import 'package:customer_app/core/providers.dart';
import 'package:customer_app/features/home/home_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_catalog.dart';

/// The category read throws since Explore shows its failure. On Home a dead
/// feed still only hides its section, so the pull must not throw.
void main() {
  testWidgets('a home pull with no network ends quietly', (tester) async {
    late WidgetRef ref;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogRepositoryProvider.overrideWithValue(
            FakeCatalog()..offline = true,
          ),
          homeTopTrainersProvider.overrideWith((ref) async => []),
        ],
        child: Consumer(
          builder: (_, r, _) {
            ref = r;
            return const SizedBox();
          },
        ),
      ),
    );

    await expectLater(refreshHome(ref), completes);
  });
}
