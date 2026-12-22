import '../../../core/network/json.dart';

/// When a question is asked (`QuestionStage` in the Prisma schema).
enum QuestionStage {
  beforeTrainer('BEFORE_TRAINER'),
  afterBooking('AFTER_BOOKING');

  const QuestionStage(this.wire);

  final String wire;
}

/// How a question is answered (`QuestionAnswerType`).
enum AnswerType {
  yesNo('YES_NO'),
  yesNoDetails('YES_NO_DETAILS'),
  text('TEXT'),
  multiChoice('MULTI_CHOICE');

  const AnswerType(this.wire);

  final String wire;

  /// An unknown type is drawn as free text, so a new type on the server
  /// still leaves the customer a way to answer.
  static AnswerType fromWire(Object? value) => AnswerType.values.firstWhere(
    (t) => t.wire == value,
    orElse: () => AnswerType.text,
  );
}

/// What the customer answered the last time they booked in the category.
class PreviousAnswer {
  const PreviousAnswer({
    required this.answer,
    this.choices = const [],
    this.details,
  });

  /// Null when the row carries none, so the question opens blank.
  static PreviousAnswer? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    return PreviousAnswer(
      answer: asString(json['answer']),
      choices: asStringList(json['choices']),
      details: json['details'] as String?,
    );
  }

  /// `Yes` / `No`, or TEXT's answer.
  final String answer;

  /// MULTI_CHOICE's options, empty on every other type.
  final List<String> choices;
  final String? details;
}

/// One row of `GET /app/questions?stage=`.
class Question {
  const Question({
    required this.id,
    required this.question,
    required this.answerType,
    required this.options,
    this.allowedExperienceOptions = const [],
    required this.sortOrder,
    this.previousAnswer,
  });

  factory Question.fromJson(Map<String, dynamic> json) => Question(
    id: json['id'] as String,
    question: (json['question'] as String?) ?? '',
    answerType: AnswerType.fromWire(json['answerType']),
    options: asStringList(json['options']),
    allowedExperienceOptions: asStringList(json['allowedExperienceOptions']),
    sortOrder: asInt(json['sortOrder']),
    previousAnswer: PreviousAnswer.fromJson(json['previousAnswer']),
  );

  final String id;
  final String question;
  final AnswerType answerType;
  final List<String> options;

  /// Experience options a trainer needs when this is answered Yes; empty =
  /// the question does not restrict trainers.
  final List<String> allowedExperienceOptions;
  final int sortOrder;

  /// Null on a first booking, and when the old answer no longer fits.
  final PreviousAnswer? previousAnswer;
}

/// One element of `answers: [...]` — `AnswerDto` on the server. `answer` is
/// a string, or a list of strings for MULTI_CHOICE.
class QuestionAnswer {
  const QuestionAnswer({
    required this.questionId,
    required this.answer,
    this.details,
  });

  final String questionId;
  final Object answer;
  final String? details;

  Map<String, dynamic> toJson() => {
    'questionId': questionId,
    'answer': answer,
    'details': ?details,
  };
}
