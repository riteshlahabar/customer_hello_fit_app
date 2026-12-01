import 'package:flutter/material.dart';

import '../../../core/widgets/hf_page_title.dart';

/// Page 27's `.eyebrow` / `.sub` block.
///
/// **The brand bar and the `My Bookings` heading are gone from here** (client,
/// 27-11-2026): the heading is in the app bar now and the logo is out of the
/// app altogether bar splash, the intro and login. What is left is the one
/// line the bar does not say.
class BookingsHeader extends StatelessWidget {
  const BookingsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const HFPageTitle(
      eyebrow: 'YOUR FITNESS JOURNEY',
      sub: 'Manage your sessions and keep your fitness plans on track.',
    );
  }
}
