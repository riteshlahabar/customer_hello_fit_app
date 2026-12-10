import '../data/question_models.dart';

/// The BEFORE_TRAINER answers for the booking being built. Held until the
/// booking create sends them, then dropped — answers are per booking (`q?`
/// with the client whether a later booking may reuse them).
class BeforeTrainerAnswers {
  const BeforeTrainerAnswers({
    required this.serviceId,
    required this.answers,
    required this.restricted,
  });

  /// The service they were given for; a different service asks again.
  final String serviceId;
  final List<QuestionAnswer> answers;

  /// Search trainers with `restricted=true` (Tier 3/4 only).
  final bool restricted;
}
