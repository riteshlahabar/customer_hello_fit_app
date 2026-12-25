import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../catalog/data/catalog_models.dart';

/// What the icon tile of a category row shows: the icon the admin's `icon`
/// text names, that text itself when it is an emoji, else the name's first
/// letter. A word that names no known icon is never printed — it was being
/// cut off as "yog" and "fla" (client, 25-12-2026).
class CategoryGlyph extends StatelessWidget {
  const CategoryGlyph({super.key, required this.category, required this.color});

  final ServiceCategory category;
  final Color color;

  static const _icons = {
    'yoga': Icons.self_improvement_rounded,
    'flame': Icons.local_fire_department_rounded,
    'lotus': Icons.spa_rounded,
    'heart': Icons.favorite_rounded,
    'stethoscope': Icons.medical_services_rounded,
    'child': Icons.child_care_rounded,
    'pilates': Icons.sports_gymnastics_rounded,
    'dumbbell': Icons.fitness_center_rounded,
  };

  static final _word = RegExp(r'^[A-Za-z0-9 _-]+$');

  @override
  Widget build(BuildContext context) {
    final text = category.icon?.trim() ?? '';
    final icon = _icons[text.toLowerCase()];
    if (icon != null) return Icon(icon, size: 22, color: color);

    final letter = category.name.isEmpty ? '?' : category.name[0].toUpperCase();

    return Text(
      text.isEmpty || _word.hasMatch(text) ? letter : text,
      style: TextStyle(
        fontFamily: HFFonts.body,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );
  }
}
