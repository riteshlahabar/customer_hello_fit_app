import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_result.dart';
import '../../core/providers.dart';
import '../../core/theme/tokens.dart';
import 'profile_providers.dart';
import 'widgets/address_card.dart';
import 'widgets/address_sheet.dart';

/// Page 42, My Addresses — reached from the Personal Information card and
/// from the sidebar.
///
/// Every action here is a route the data layer has had since it was written:
/// list, create, patch, make-default and delete. **Delete is refused by the
/// server while a session is scheduled at that address** (a soft delete with
/// a guard), and that refusal is shown as the server words it rather than
/// pre-empted here — the app does not hold the session list to check.
class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  static Future<void> push(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const AddressesScreen()));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addresses = ref.watch(customerAddressesProvider);

    Future<void> refresh() async {
      ref.invalidate(customerAddressesProvider);
      ref.invalidate(defaultLocationLabelProvider);
      await ref.read(customerAddressesProvider.future);
    }

    Future<void> act(
      Future<ApiResult<Object?>> Function() write,
      String done,
    ) async {
      final result = await write();
      if (!context.mounted) return;

      final message = switch (result) {
        ApiSuccess() => done,
        ApiFailure(:final message) => message,
      };

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
      await refresh();
    }

    return Scaffold(
      backgroundColor: HFColors.ivory,
      appBar: AppBar(
        backgroundColor: HFColors.ivory,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: HFColors.ink,
        title: const Text(
          'MY ADDRESSES',
          style: TextStyle(
            fontFamily: HFFonts.display,
            fontWeight: FontWeight.w400,
            fontSize: 19,
            letterSpacing: .3,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: HFColors.primary,
        foregroundColor: Colors.white,
        onPressed: () async {
          final draft = await AddressSheet.open(context);
          if (draft == null) return;

          await act(
            () => ref
                .read(profileRepositoryProvider)
                .createAddress(
                  label: draft.label,
                  line1: draft.line1,
                  pincode: draft.pincode,
                  landmark: draft.landmark,
                  // The first address a customer saves is their default, or
                  // nothing on the home screen has a location to show.
                  isDefault: addresses.value?.isEmpty ?? true,
                ),
            'Address added',
          );
        },
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        color: HFColors.primary,
        onRefresh: refresh,
        child: switch (addresses) {
          AsyncData(:final value) when value.isEmpty => const _Empty(),
          AsyncData(:final value) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 90),
            children: [
              for (final address in value)
                AddressCard(
                  address: address,
                  onEdit: () async {
                    final draft = await AddressSheet.open(
                      context,
                      existing: address,
                    );
                    if (draft == null) return;

                    await act(
                      () => ref
                          .read(profileRepositoryProvider)
                          .updateAddress(
                            address.id,
                            label: draft.label,
                            line1: draft.line1,
                            pincode: draft.pincode,
                            landmark: draft.landmark,
                          ),
                      'Address updated',
                    );
                  },
                  onMakeDefault: address.isDefault
                      ? null
                      : () => act(
                          () => ref
                              .read(profileRepositoryProvider)
                              .makeDefault(address.id),
                          'Default address changed',
                        ),
                  onDelete: () => act(
                    () => ref
                        .read(profileRepositoryProvider)
                        .deleteAddress(address.id),
                    'Address removed',
                  ),
                ),
            ],
          ),
          AsyncError(:final error) => _Failed(
            message: error.toString().replaceFirst('Exception: ', ''),
          ),
          _ => const Center(
            child: CircularProgressIndicator(color: HFColors.primary),
          ),
        },
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return ListView(
      // Scrollable even when empty, so the pull-to-refresh still fires —
      // the same reason the trainer app's screens carry their own physics.
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(28, 70, 28, 28),
      children: const [
        Icon(Icons.home_outlined, size: 34, color: HFColors.taupe),
        SizedBox(height: HFSpacing.md),
        Text(
          'No addresses saved yet. Add the place you train and it becomes '
          'your default.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 11,
            height: 1.7,
            color: HFColors.muted,
          ),
        ),
      ],
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.message});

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
