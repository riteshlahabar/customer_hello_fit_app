import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../booking/booking_detail_screen.dart';
import '../booking/data/booking_detail_models.dart';
import '../booking/flow/widgets/flow_failed.dart';
import '../profile/profile_providers.dart';
import 'payment_providers.dart';

/// The booking pages 22 and 23 are about to charge: read, failed, read again.
mixin BookingToPay<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  String get bookingId;

  @override
  void initState() {
    super.initState();
    // A read that failed earlier is still in memory, and nothing else asks
    // again once Riverpod has given up on it.
    final failed = ref.read(bookingDetailProvider(bookingId)).hasError;
    if (!failed) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _readAgain();
    });
  }

  void _readAgain() => ref.invalidate(bookingDetailProvider(bookingId));

  /// The booking, or null while there is no amount to charge.
  BookingDetail? watchBooking() {
    final booking = bookingDetailProvider(bookingId);

    ref.listen(booking, (before, now) {
      if (before?.hasError != true || now.hasError) return;
      // The network is back: these two failed with it.
      ref.invalidate(walletBalanceProvider);
      if (ref.read(customerProfileProvider).hasError) {
        ref.invalidate(customerProfileProvider);
      }
    });

    final read = ref.watch(booking);
    return read.hasError ? null : read.value;
  }

  /// What the page shows while [watchBooking] is null. `hasError` is true
  /// from the first failure, so the message is up while Riverpod tries again
  /// behind it.
  Widget unread() => Center(
    child: switch (ref.watch(bookingDetailProvider(bookingId))) {
      AsyncValue(:final error?) => FlowFailed(
        message: error.toString().replaceFirst('Exception: ', ''),
        onRetry: _readAgain,
      ),
      _ => const CircularProgressIndicator(strokeWidth: 2),
    },
  );
}
