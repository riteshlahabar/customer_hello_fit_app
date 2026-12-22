import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import '../../../core/network/json.dart';
import '../../../core/providers.dart';
import 'question_models.dart';

/// The mandatory questionnaire's two app routes.
///
/// Paths are the agreed contract (10-12-2026): `/app/questions` and
/// `/app/bookings/:id/answers`. Note every other customer booking route sits
/// under `/app/customer/`; if `BE` lands these there too, change the two
/// constants below and nothing else.
class QuestionnaireRepository {
  QuestionnaireRepository({required ApiClient api}) : _api = api;

  static const _questionsPath = '/app/questions';
  static String _answersPath(String bookingId) =>
      '/app/bookings/$bookingId/answers';

  final ApiClient _api;

  /// Active questions of one stage, in the admin's `sortOrder`. With a
  /// [categoryId], each carries the customer's own answer from their last
  /// booking in it.
  Future<ApiResult<List<Question>>> questions(
    QuestionStage stage, {
    String categoryId = '',
  }) => _api.get(
    _questionsPath,
    query: {
      'stage': stage.wire,
      if (categoryId.isNotEmpty) 'categoryId': categoryId,
    },
    parse: (data) {
      final rows = asMapList(data).map(Question.fromJson).toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      return rows;
    },
  );

  /// The AFTER_BOOKING set for one booking.
  Future<ApiResult<void>> submitAfterBooking(
    String bookingId,
    List<QuestionAnswer> answers,
  ) => _api.post(
    _answersPath(bookingId),
    body: {
      'answers': [for (final a in answers) a.toJson()],
    },
    parse: (_) {},
  );
}

final questionnaireRepositoryProvider = Provider<QuestionnaireRepository>(
  (ref) => QuestionnaireRepository(api: ref.watch(apiClientProvider)),
);

/// Per-question messages out of a refused write. `answer.rules.ts` sends
/// `details: [{ field, questionId, message }]`; a plain list of strings (the
/// DTO's own refusal) carries no question id and is returned under `''`.
Map<String, String> answerFieldErrors(ApiFailure<dynamic> failure) {
  final out = <String, String>{};
  final details = failure.details;
  if (details is! List) return out;

  for (final item in details) {
    if (item is Map && item['questionId'] is String) {
      out.putIfAbsent(item['questionId'] as String, () => '${item['message']}');
    } else if (item is String) {
      out.putIfAbsent('', () => item);
    }
  }
  return out;
}
