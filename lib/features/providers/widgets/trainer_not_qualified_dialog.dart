import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Page 15's answer when the health questions call for special care and this
/// trainer is not qualified for it. "Pick another trainer" leaves page 15 for
/// the list the customer came from.
///
/// [couldNotCheck]: the qualified-trainer search itself failed, so the
/// customer is asked to try again rather than told the trainer is unfit.
Future<void> showTrainerNotQualified(
  BuildContext context, {
  required bool couldNotCheck,
}) async {
  final pickAnother = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      backgroundColor: HFColors.ivory,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(HFRadius.card),
      ),
      title: Text(
        couldNotCheck ? 'Could not check this trainer' : 'Special care needed',
        style: const TextStyle(
          fontFamily: HFFonts.body,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: HFColors.ink,
        ),
      ),
      content: Text(
        couldNotCheck
            ? 'Please check your connection and try again.'
            : 'Based on your answers, this trainer is not qualified for the '
                  'special care you need. Please pick another trainer.',
        style: const TextStyle(
          fontFamily: HFFonts.body,
          fontSize: 12,
          height: 1.5,
          color: HFColors.bodyMuted,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(false),
          child: Text(
            couldNotCheck ? 'OK' : 'Cancel',
            style: const TextStyle(color: HFColors.muted),
          ),
        ),
        if (!couldNotCheck)
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text(
              'Pick another trainer',
              style: TextStyle(
                color: HFColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    ),
  );

  if (pickAnother == true && context.mounted) {
    Navigator.of(context).maybePop();
  }
}
