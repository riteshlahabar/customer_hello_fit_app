import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../support_providers.dart';

/// Page 50's `SEARCH` box — a **local** filter over the questions, like page
/// 43's and unlike page 10's: there is no FAQ endpoint, so nothing is being
/// spared by a debounce.
///
/// It is a `ConsumerStatefulWidget` because the topic rows write into the same
/// provider, and the box has to show what they wrote. The controller is
/// therefore corrected from the provider on every build rather than owning
/// the value itself.
class SupportSearchField extends ConsumerStatefulWidget {
  const SupportSearchField({super.key});

  @override
  ConsumerState<SupportSearchField> createState() => _State();
}

class _State extends ConsumerState<SupportSearchField> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(supportQueryProvider);
    final focused = _focus.hasFocus;

    // A topic row (or its second tap, which clears) changed the query behind
    // this box. Only touched when it actually differs, so the caret does not
    // jump while someone is typing.
    if (_controller.text != query) {
      _controller.text = query;
      _controller.selection = TextSelection.collapsed(offset: query.length);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: HFColors.panelSoft,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: focused ? HFColors.primary : HFColors.cardLine,
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, size: 17, color: HFColors.primary),
          const SizedBox(width: 9),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              textInputAction: TextInputAction.search,
              onChanged: ref.read(supportQueryProvider.notifier).set,
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 10,
                color: HFColors.ink,
              ),
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                hintText: 'Search help topics or questions...',
                hintStyle: TextStyle(
                  fontFamily: HFFonts.body,
                  fontSize: 10,
                  color: HFColors.muted,
                ),
              ),
            ),
          ),
          if (query.isNotEmpty)
            Semantics(
              button: true,
              label: 'Clear search',
              child: InkWell(
                onTap: () => ref.read(supportQueryProvider.notifier).set(''),
                customBorder: const CircleBorder(),
                child: const Icon(
                  Icons.close,
                  size: 14,
                  color: HFColors.actionInk,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
