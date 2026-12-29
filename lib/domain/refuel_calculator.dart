/// The liters of a refuel worked out from its total and unit price.
///
/// Returns `ceil(totalPrice / unitPrice * 100) / 100`: the quotient rounded
/// up to two decimals, computed on plain doubles
/// (so one-ULP artefacts of the division are kept, not corrected).
///
/// Returns null, meaning "leave the liters field as it is", when either
/// input is null, when [unitPrice] is zero, or when the result is not a
/// finite number (instead of showing `NaN` or `Infinity`).
double? litersFromTotal({
  required double? totalPrice,
  required double? unitPrice,
}) {
  if (totalPrice == null || unitPrice == null || unitPrice == 0) return null;
  final liters = (totalPrice / unitPrice * 100).ceilToDouble() / 100;
  return liters.isFinite ? liters : null;
}
