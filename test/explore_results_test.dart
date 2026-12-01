import 'package:customer_app/core/theme/app_theme.dart';
import 'package:customer_app/features/explore/explore_controller.dart';
import 'package:customer_app/features/explore/widgets/explore_results.dart';
import 'package:customer_app/features/explore/widgets/explore_trainer_tile.dart';
import 'package:customer_app/features/favourites/saved_trainers_controller.dart';
import 'package:customer_app/features/providers/data/provider_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

/// "In explore screen, trainer not seen" (client, 27-11-2026).
///
/// The live API answers that search with real rows, so this pins down the
/// half that is ours: given rows, the screen draws a card each. If this stays
/// green and a handset still shows nothing, the fault is the build's API base
/// URL, not the screen.
void main() {
  ProviderSummary trainer(String id, String name) =>
      ProviderSummary.fromJson({
        'id': id,
        'name': name,
        'experienceYears': 3,
        'languages': <String>[],
        'specialisations': ['Gym'],
        'rating': 0,
        'ratingCount': 0,
        'serviceCount': 2,
        'categories': [
          {'id': 'cat-1', 'name': 'Gym'},
        ],
        'fromPrice': 800,
      });

  Future<void> pump(
    WidgetTester tester,
    ExploreResultPage page, {
    Set<String> saved = const {},
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          exploreResultsProvider.overrideWith((_) async => page),
          savedTrainerIdsProvider.overrideWith(() => _FakeSaved(saved)),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            // A ListView, because that is what `ExploreScreen` puts this in.
            body: ListView(children: const [ExploreResults()]),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a card per row, named by the trainer', (tester) async {
    await pump(tester, (
      rows: [trainer('p1', 'Ritesh L.'), trainer('p2', 'Manoj K.')],
      total: 2,
    ));

    expect(find.byType(ExploreTrainerTile), findsNWidgets(2));
    expect(find.text('Ritesh L.'), findsOneWidget);
    expect(find.text('Manoj K.'), findsOneWidget);
  });

  testWidgets('an empty answer says so, and is not a failure', (tester) async {
    await pump(tester, (rows: <ProviderSummary>[], total: 0));

    expect(find.byType(ExploreTrainerTile), findsNothing);
    expect(find.text('No trainers match your search.'), findsOneWidget);
  });

  testWidgets('a photo URL no device can reach still draws the card', (
    tester,
  ) async {
    // One live row carries `http://localhost:4000/...`, left over from a VPS
    // whose PUBLIC_BASE_URL was unset. The card must survive it rather than
    // taking the list down — which is the shape the client's report had.
    final row = ProviderSummary.fromJson({
      'id': 'p3',
      'name': 'Unreachable Photo',
      'experienceYears': 1,
      'languages': <String>[],
      'specialisations': <String>[],
      'rating': 0,
      'ratingCount': 0,
      'serviceCount': 1,
      'categories': <Map<String, dynamic>>[],
      'photoUrl': 'http://localhost:4000/api/v1/files/public/nope.jpg',
    });

    await pump(tester, (rows: [row], total: 1));

    expect(find.text('Unreachable Photo'), findsOneWidget);
  });
}

class _FakeSaved extends SavedTrainerIds {
  _FakeSaved(this._ids);

  final Set<String> _ids;

  @override
  Future<Set<String>> build() async => _ids;
}
