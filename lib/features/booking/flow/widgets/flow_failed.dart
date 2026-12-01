import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// The failure panel every flow read needs: the server's words and a retry.
class FlowFailed extends StatelessWidget {
  const FlowFailed({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 8),
      child: Column(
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
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: const Text(
                'Try again',
                style: TextStyle(
                  fontFamily: HFFonts.body,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: HFColors.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
