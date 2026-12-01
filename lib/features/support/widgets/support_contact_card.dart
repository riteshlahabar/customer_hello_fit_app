import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../data/support_repository.dart';
import '../support_providers.dart';

/// Page 50's `.contact` bar — "Still need a hand?" — as the live channels.
///
/// **A row copies its value rather than dialling it.** `tel:`, `mailto:` and
/// `wa.me` need `url_launcher`, and on Android 11+ that also needs a
/// `<queries>` block in the manifest or every launch silently fails in a
/// release build — the same class of defect that cost this app its network on
/// release until 26-11-2026. So the number is shown in full and one tap puts
/// it on the clipboard, which works everywhere and cannot fail quietly.
/// Dialling is a small follow-up once the manifest change is made.
class SupportContactCard extends ConsumerWidget {
  const SupportContactCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contact = ref.watch(supportContactProvider);

    return switch (contact) {
      AsyncData(:final value) => _Loaded(contact: value),
      AsyncError(:final error) => _Failed(
        message: error.toString().replaceFirst('Exception: ', ''),
        onRetry: () => ref.invalidate(supportContactProvider),
      ),
      _ => const _Waiting(),
    };
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({required this.contact});

  final SupportContact contact;

  @override
  Widget build(BuildContext context) {
    return _Shell(
      children: [
        const _Heading(),
        if (!contact.hasAnyChannel)
          const Padding(
            padding: EdgeInsets.only(top: HFSpacing.sm),
            child: Text(
              'Support contact details have not been published yet.',
              style: TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 10,
                height: 1.6,
                color: HFColors.muted,
              ),
            ),
          ),
        if (contact.phone case final phone?)
          _Row(icon: Icons.call_outlined, label: 'Call us', value: phone),
        if (contact.whatsapp case final whatsapp?)
          _Row(
            icon: Icons.chat_bubble_outline,
            label: 'WhatsApp',
            value: whatsapp,
          ),
        if (contact.email case final email?)
          _Row(icon: Icons.mail_outline, label: 'Email us', value: email),
        if (contact.address case final address?)
          _Row(
            icon: Icons.location_on_outlined,
            label: 'Office',
            value: address,
          ),
        if (contact.hours case final hours?)
          Padding(
            padding: const EdgeInsets.only(top: HFSpacing.sm),
            child: Text(
              hours,
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 9,
                color: HFColors.softMuted,
              ),
            ),
          ),
      ],
    );
  }
}

class _Shell extends StatelessWidget {
  const _Shell({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 15, bottom: HFSpacing.sm),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: HFColors.cardFill,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: HFColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Still need a hand?',
          style: TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: HFColors.ink,
          ),
        ),
        SizedBox(height: 2),
        Text(
          'Our support team is ready to assist.',
          style: TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 9,
            color: HFColors.muted,
          ),
        ),
      ],
    );
  }
}

/// One channel. Tapping copies the value and says so.
class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 11),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () async {
          await Clipboard.setData(ClipboardData(text: value));
          if (!context.mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$label copied: $value'),
              duration: const Duration(seconds: 2),
            ),
          );
        },
        child: Row(
          children: [
            Icon(icon, size: 16, color: HFColors.primary),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: HFFonts.body,
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .8,
                      color: HFColors.softMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontFamily: HFFonts.body,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                      color: HFColors.ink,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.copy_rounded, size: 14, color: HFColors.taupe),
          ],
        ),
      ),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) {
    return const _Shell(
      children: [
        _Heading(),
        Padding(
          padding: EdgeInsets.only(top: HFSpacing.md),
          child: Center(
            child: SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: HFColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _Shell(
      children: [
        const _Heading(),
        const SizedBox(height: HFSpacing.sm),
        Text(
          message,
          style: const TextStyle(
            fontFamily: HFFonts.body,
            fontSize: 10,
            height: 1.6,
            color: HFColors.muted,
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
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
        ),
      ],
    );
  }
}
