import '../../questionnaire/data/question_models.dart';

/// A service's tier, read from its name — services carry no tier field, and
/// the admin may name one (`Category – Basic / Standard / Premium / Elite
/// Trainer`) or not (`Yoga – Single`). Keys are the trainer
/// `experienceOption` values a question's `allowedExperienceOptions` holds
/// (`experience-tiers.ts` on the server).
const _tierWord = {
  'PT_UPTO_2Y': 'basic',
  'PT_2Y_PLUS': 'standard',
  'PT_SP_1Y_PLUS': 'premium',
  'PT_SP_3Y_PLUS': 'elite',
};

/// The experience options allowed by every question in [restrictIds] — the
/// intersection, as `allowedExperienceFor` works it out on the server. Null
/// when none of them restricts.
Set<String>? allowedTiers(List<Question> questions, List<String> restrictIds) {
  Set<String>? allowed;
  for (final q in questions) {
    if (!restrictIds.contains(q.id) || q.allowedExperienceOptions.isEmpty) {
      continue;
    }
    final own = q.allowedExperienceOptions.toSet();
    allowed = allowed == null ? own : allowed.intersection(own);
  }
  return allowed;
}

/// Whether [serviceName] fits the [allowed] tiers. A name with no tier word
/// (e.g. "Yoga – Single") is not tiered, so it always does — its trainers
/// decide, in `categoryServicesProvider`.
bool serviceInTiers(String serviceName, Set<String> allowed) {
  final name = serviceName.toLowerCase();
  bool names(String word) => RegExp('\\b$word\\b').hasMatch(name);

  if (!_tierWord.values.any(names)) return true;
  return allowed.any((key) {
    final word = _tierWord[key];
    return word != null && names(word);
  });
}
