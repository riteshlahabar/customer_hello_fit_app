import 'package:flutter/material.dart';

import '../../../../core/text/money.dart';
import '../../../../core/theme/tokens.dart';
import '../../../catalog/data/catalog_models.dart';
import '../../../catalog/data/package_models.dart';
import '../package_terms.dart';

/// "You are booking `service` · `package`" — the website's `BookingContext`.
///
/// Without it the narrowing is invisible: the list quietly shows only the
/// providers approved for one service and nothing on the screen says which,
/// so a short list reads as "hardly any trainers on HelloFit" rather than
/// "these are the ones who teach this".
///
/// The way back is the app bar's own arrow — one screen back is the service
/// and package picker, so the website's two "Change" links have no work to do
/// here.
class BookingContextStrip extends StatelessWidget {
  const BookingContextStrip({
    super.key,
    required this.service,
    required this.pack,
  });

  final ServiceSummary service;
  final ServicePackage pack;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 4, bottom: 6),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: HFColors.panelSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: HFColors.cardLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'YOU ARE BOOKING',
            style: TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 8,
              fontWeight: FontWeight.w700,
              letterSpacing: .9,
              color: HFColors.muted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${service.name} · ${pack.name}',
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: HFColors.ink,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${service.durationMin} minutes per session · '
            '${packageTerms(pack)}'
            '${pack.price == null ? '' : ' · ${rupees(pack.price!)} total'}',
            style: const TextStyle(
              fontFamily: HFFonts.body,
              fontSize: 9,
              height: 1.45,
              color: HFColors.softMuted,
            ),
          ),
        ],
      ),
    );
  }
}
