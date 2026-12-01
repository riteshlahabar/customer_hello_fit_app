/// The one place a figure becomes `₹1,474`.
///
/// The designs write money three ways — `₹1,200`, `₹1,474` and `₹49` — all of
/// them whole rupees with a thousands comma, so the app does the same rather
/// than let each screen call `toStringAsFixed`. Paise are never shown: every
/// amount the API returns for a booking is a whole rupee, and a stray `.00`
/// on a payment screen reads like a bug.
///
/// Pure, so the payment leg's arithmetic-free screens stay unit-testable.
library;

/// `₹1,474`. Negative amounts keep the sign outside the symbol: `−₹150`.
String rupees(num amount) {
  final whole = amount.abs().round();
  final sign = amount < 0 ? '−' : '';

  return '$sign₹${_grouped(whole)}';
}

/// Indian grouping is 2,2,3 from the right (`12,34,567`), not 3,3,3 — the
/// designs show four-figure amounts only, where the two agree, but a package
/// of ten sessions passes a lakh and `100,000` would be wrong on this screen.
String _grouped(int value) {
  final digits = value.toString();
  if (digits.length <= 3) return digits;

  final last3 = digits.substring(digits.length - 3);
  var rest = digits.substring(0, digits.length - 3);
  final parts = <String>[];

  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);

  return '${parts.join(',')},$last3';
}
