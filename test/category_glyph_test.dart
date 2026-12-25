import 'package:customer_app/features/catalog/data/catalog_models.dart';
import 'package:customer_app/features/explore/widgets/category_glyph.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(WidgetTester tester, String? icon) => tester.pumpWidget(
    MaterialApp(
      home: CategoryGlyph(
        category: ServiceCategory(
          id: 'c1',
          name: 'Power Yoga',
          slug: 'power-yoga',
          serviceCount: 1,
          icon: icon,
        ),
        color: Colors.red,
      ),
    ),
  );

  testWidgets('a known icon name draws the icon, never the word', (t) async {
    await pump(t, 'flame');
    expect(find.byIcon(Icons.local_fire_department_rounded), findsOneWidget);
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('an unknown word or no icon falls back to the letter', (t) async {
    for (final icon in ['some-word', '', null]) {
      await pump(t, icon);
      expect(find.text('P'), findsOneWidget);
    }
  });

  testWidgets('an emoji is shown as it is', (t) async {
    await pump(t, '🧘');
    expect(find.text('🧘'), findsOneWidget);
  });
}
