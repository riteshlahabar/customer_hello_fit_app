import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// Page 20's card shell and its fact row.
///
/// The design's `.card` is one shape used four times, so it is one widget here
/// with a heading row that optionally carries the orange "Change" / "Edit"
/// control — each of which pops back to the screen that owns that answer
/// rather than opening an editor of its own.
class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.child,
    this.title,
    this.actionLabel,
    this.onAction,
  });

  final Widget child;
  final String? title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: HFColors.cardFill,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: HFColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Row(
              children: [
                Expanded(
                  child: Text(
                    title!,
                    style: const TextStyle(
                      fontFamily: HFFonts.display,
                      fontWeight: FontWeight.w400,
                      fontSize: 17,
                      color: HFColors.ink,
                    ),
                  ),
                ),
                if (actionLabel != null && onAction != null)
                  GestureDetector(
                    onTap: onAction,
                    child: Text(
                      actionLabel!,
                      style: const TextStyle(
                        fontFamily: HFFonts.body,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: HFColors.primary,
                      ),
                    ),
                  ),
              ],
            ),
          if (title != null) const SizedBox(height: 11),
          child,
        ],
      ),
    );
  }
}

/// A `.row` of the Session Details card: icon, label, value.
class SummaryFactRow extends StatelessWidget {
  const SummaryFactRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.last = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: 9, bottom: last ? 0 : 9),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: HFColors.cardLine)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: HFColors.searchFill,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 15, color: HFColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 9,
                color: HFColors.muted,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: HFColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
