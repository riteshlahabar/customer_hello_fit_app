import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// The round radio of the booking-start cards — service and package alike.
class RadioDot extends StatelessWidget {
  const RadioDot({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 2),
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? HFColors.primary : HFColors.cardLine,
          width: 1.6,
        ),
      ),
      child: selected
          ? Center(
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: HFColors.primary,
                ),
              ),
            )
          : null,
    );
  }
}
