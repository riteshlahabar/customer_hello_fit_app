import '../data/question_models.dart';

/// The BEFORE_TRAINER answers for the booking being built. Held until the
/// booking create sends them, then dropped — answers are per booking. A later
/// booking opens the form with them filled in, read back from the server
/// (client, 22-12-2026).
class BeforeTrainerAnswers {
  const BeforeTrainerAnswers({
    required this.serviceId,
    required this.answers,
    this.restrictQuestionIds = const [],
  });

  /// The service they were given for; a different service asks again.
  final String serviceId;
  final List<QuestionAnswer> answers;

  /// Questions answered Yes that restrict trainers — sent as `questionIds`
  /// on the trainer search.
  final List<String> restrictQuestionIds;

  bool get restricted => restrictQuestionIds.isNotEmpty;

  /// The same answers, bound to [id] — an Explore category asks before any
  /// service is picked, then hands them to the service chosen next.
  BeforeTrainerAnswers forServiceId(String id) => BeforeTrainerAnswers(
    serviceId: id,
    answers: answers,
    restrictQuestionIds: restrictQuestionIds,
  );

  /// Comma-joined ids: the `questionIds` param, and a value-comparable
  /// provider family key ('' = no restriction).
  String get questionIdsKey => restrictQuestionIds.join(',');
}
