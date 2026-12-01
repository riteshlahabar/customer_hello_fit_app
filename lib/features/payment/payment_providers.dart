import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_result.dart';
import '../../core/providers.dart';
import 'data/payment_models.dart';

/// `GET /app/customer/wallet` — the balance pages 22 and 23 show against the
/// wallet option.
///
/// `autoDispose`, because a settlement spends it: the next screen that asks
/// must re-read rather than draw the pre-payment figure.
///
/// **A failure is a null balance, not an error.** The wallet is one of two
/// payment options; a customer who has never had a refund should still see
/// the gateway option rather than an error screen, so the row renders
/// disabled with no figure.
final walletBalanceProvider = FutureProvider.autoDispose<WalletBalance?>((
  ref,
) async {
  final result = await ref.watch(paymentRepositoryProvider).wallet();

  return switch (result) {
    ApiSuccess(:final data) => data,
    ApiFailure() => null,
  };
});
