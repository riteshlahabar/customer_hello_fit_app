import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// The pieces pages 25 and 26 share — the same layout in two colours.

/// The big round tick or cross at the top of both screens, or a clock while
/// it is neither.
class ResultBadge extends StatelessWidget {
  const ResultBadge({super.key, required bool this.good});
  const ResultBadge.pending({super.key}) : good = null;

  final bool? good;

  @override
  Widget build(BuildContext context) {
    final (icon, ink, wash) = switch (good) {
      true => (
        Icons.check_rounded,
        HFColors.bookingOkInk,
        HFColors.bookingOkWash,
      ),
      false => (
        Icons.close_rounded,
        HFColors.bookingCancelInk,
        HFColors.bookingCancelWash,
      ),
      null => (
        Icons.schedule_rounded,
        HFColors.bookingPendingInk,
        HFColors.bookingPendingWash,
      ),
    };

    return Center(
      child: Container(
        width: 76,
        height: 76,
        decoration: BoxDecoration(shape: BoxShape.circle, color: wash),
        child: Icon(icon, size: 40, color: ink),
      ),
    );
  }
}

/// The eyebrow, the Anton headline and the paragraph under it.
class ResultHeadline extends StatelessWidget {
  const ResultHeadline({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.body,
  });

  final String eyebrow;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        children: [
          Text(
            eyebrow.toUpperCase(),
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 10,
              letterSpacing: 1.7,
              fontWeight: FontWeight.w700,
              color: HFColors.primary,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: HFFonts.display,
              fontWeight: FontWeight.w400,
              fontSize: 31,
              color: HFColors.ink,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 11,
              height: 1.7,
              color: HFColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

/// The boxed `BOOKING ID  HF-2611-0842` strip.
class ResultReference extends StatelessWidget {
  const ResultReference({
    super.key,
    required this.label,
    required this.value,
    this.quiet = false,
  });

  final String label;
  final String value;
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
      decoration: BoxDecoration(
        color: quiet ? HFColors.tileFill : HFColors.searchFill,
        borderRadius: BorderRadius.circular(16),
        border: quiet ? Border.all(color: HFColors.cardLine) : null,
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 9,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w700,
              color: HFColors.muted,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontFamily: HFFonts.display,
              fontWeight: FontWeight.w400,
              fontSize: quiet ? 17 : 21,
              letterSpacing: .4,
              color: HFColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// A line of small print in a flat panel — the designs' `.note` / `.footnote`.
class ResultNote extends StatelessWidget {
  const ResultNote(this.text, {super.key, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: HFColors.filterPanel,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: HFColors.primary),
            const SizedBox(width: 9),
          ],
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 9,
                height: 1.6,
                color: HFColors.bodyMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
