import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_result.dart';
import '../../core/providers.dart';
import 'data/support_repository.dart';

/// `GET /support/contact`.
///
/// It **throws** on failure rather than failing soft. A dashboard may hide a
/// dead section; a support screen that quietly shows no way to reach anyone is
/// the one screen where silence is the worst answer, so the failure is drawn
/// with a retry.
final supportContactProvider = FutureProvider<SupportContact>((ref) async {
  final result = await ref.watch(supportRepositoryProvider).contact();

  return switch (result) {
    ApiSuccess(:final data) => data,
    ApiFailure(:final message) => throw Exception(message),
  };
});

/// What the customer typed into page 50's `SEARCH` box, and what the topic
/// rows write into it.
///
/// The design's own JS filters the questions in the page — `searchFaq()` hides
/// `.q` elements and `topic()` fills the same box — so this filters locally
/// too. There is no FAQ endpoint and the client has not asked for one.
class SupportQuery extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

final supportQueryProvider = NotifierProvider<SupportQuery, String>(
  SupportQuery.new,
);
