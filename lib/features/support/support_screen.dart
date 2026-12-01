import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/hf_page_title.dart';
import 'support_providers.dart';
import 'widgets/support_contact_card.dart';
import 'widgets/support_faq_list.dart';
import 'widgets/support_search_field.dart';
import 'widgets/support_topics.dart';

/// Page 50, Help & Support — the fifth tab since 27-11-2026, in place of
/// Profile, which the client moved to the app bar and the sidebar.
///
/// **Contact-only** (client, 27-11-2026). §3.11 asks for two things:
/// support contact information, and an inquiry entry point. The first is
/// here, live from `GET /support/contact`. The second would need a
/// `support_inquiries` table, a create route, the booking picker §3.11 names
/// and an admin screen to answer them — none of which exists, and the client
/// chose contact-only rather than building it. So there is no form on this
/// screen and nothing here pretends a message can be sent.
///
/// Pages 51 Contact Support and 52 Support Tickets stay unbuilt for the same
/// reason: 51 is that form, and 52 reads a ticket list that no table backs.
class SupportScreen extends ConsumerWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // No `SafeArea` here: `CustomerShell` owns the status-bar inset for
    // every tab (client, 27-11-2026 — one app bar for all screens).
    return RefreshIndicator(
      color: HFColors.primary,
      onRefresh: () async {
        ref.invalidate(supportContactProvider);
        await ref.read(supportContactProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, HFSpacing.lg),
        children: const [
          HFPageTitle(
            eyebrow: 'WE’RE HERE TO HELP',
            sub:
                'Find answers, explore helpful topics, or get in touch with '
                'our team.',
          ),
          SupportSearchField(),
          SupportTopics(),
          SupportFaqList(),
          SupportContactCard(),
        ],
      ),
    );
  }
}
