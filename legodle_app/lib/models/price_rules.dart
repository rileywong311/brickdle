import 'dart:math';

/// Price mode rules. All money is whole cents. Tune the three numbers here.
const double kPriceTolerancePercent = 0.02; // 2% of the price
const int kPriceToleranceMinCents = 100; // never tighter than $1
const int kPriceToleranceMaxCents = 1000; // never looser than $10

/// A guess wins when it is within max($1, min(2% of price, $10)) of the price.
bool isWinningPriceGuess(int guessCents, int priceCents) {
  final double tolerance = max(
      kPriceToleranceMinCents.toDouble(),
      min(priceCents * kPriceTolerancePercent,
          kPriceToleranceMaxCents.toDouble()));
  return (guessCents - priceCents).abs() <= tolerance;
}

/// "29.99" or "30" to cents. Null when empty, not a number, or not above zero.
int? parseDollarsToCents(String text) {
  final double? d = double.tryParse(text.trim());
  if (d == null || d.isNaN || d.isInfinite) return null;
  final int cents = (d * 100).round();
  return cents >= 1 ? cents : null;
}

/// 2999 to "$29.99".
String formatCents(int cents) {
  final String digits = cents.abs().toString().padLeft(3, '0');
  final String dollars = digits.substring(0, digits.length - 2);
  final String rest = digits.substring(digits.length - 2);
  return '${cents < 0 ? '-' : ''}\$$dollars.$rest';
}
