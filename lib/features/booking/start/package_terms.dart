import '../../catalog/data/package_models.dart';

/// "12 sessions · 2 free · 2 people per session · valid 90 days · 10% below
/// the session rate" — the website's `ChosenService.terms()`, word for word,
/// so the two surfaces describe the same package the same way.
String packageTerms(ServicePackage pack) => [
  '${pack.sessionCount} ${pack.sessionCount == 1 ? 'session' : 'sessions'}',
  if (pack.freeSessionCount > 0) '${pack.freeSessionCount} free',
  if (pack.persons > 1) '${pack.persons} people per session',
  'valid ${pack.validityDays} days',
  percentLine(pack.percentAdjust),
].join(' · ');

/// The percent on its own, which the summary row also prints.
String percentLine(double percentAdjust) {
  if (percentAdjust == 0) return 'at the session rate';

  final magnitude = percentAdjust.abs();
  final whole = magnitude == magnitude.roundToDouble()
      ? magnitude.round().toString()
      : magnitude.toStringAsFixed(1);

  return '$whole% ${percentAdjust < 0 ? 'below' : 'above'} the session rate';
}
