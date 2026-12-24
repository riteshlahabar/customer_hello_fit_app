import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Page 29 when the booking could not be read: the server's own message.
class BookingDetailFailed extends StatelessWidget {
  const BookingDetailFailed({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(28, 70, 28, 28),
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 11,
            height: 1.7,
            color: HFColors.muted,
          ),
        ),
        const SizedBox(height: HFSpacing.sm),
        const Text(
          'Pull down to try again.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 10,
            color: HFColors.softMuted,
          ),
        ),
      ],
    );
  }
}
