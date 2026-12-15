import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// The design's search box: filters the category rows by name as the
/// customer types, on the device — the list is already loaded.
///
/// The design's filter button beside it is not drawn: the design gives it
/// no behaviour (`q?` with the client).
class ExploreCategorySearch extends StatelessWidget {
  const ExploreCategorySearch({super.key, required this.onChanged});

  final ValueChanged<String> onChanged;

  static const _paper = Color(0xFFFFFDFA);
  static const _line = Color(0xFFEEE4D9);
  static const _hint = Color(0xFF9A9086);

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: _line),
    );

    return SizedBox(
      height: 46,
      child: TextField(
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: const TextStyle(
          fontFamily: HFFonts.body,
          fontSize: 12,
          color: HFColors.ink,
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: _paper,
          hintText: 'Search services or categories...',
          hintStyle: const TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 12,
            color: _hint,
          ),
          prefixIcon: const Icon(Icons.search_rounded, size: 20, color: _hint),
          contentPadding: EdgeInsets.zero,
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: const BorderSide(color: HFColors.primary),
          ),
        ),
      ),
    );
  }
}
