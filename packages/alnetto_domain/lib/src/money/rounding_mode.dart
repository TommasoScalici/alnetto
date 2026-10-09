/// Rounding strategies for integer-based financial division.
enum RoundingMode {
  /// Rounds toward the nearest neighbor; if equidistant, rounds away from zero.
  ///
  /// This is the standard financial rounding method (HALF_UP).
  halfUp,

  /// Rounds toward positive infinity (up).
  ceil,

  /// Rounds toward negative infinity (down).
  floor,

  /// Rounds toward zero (truncation).
  truncate,
}

/// Performs exact integer division with the specified [RoundingMode].
///
/// Throws an [ArgumentError] if [divisor] is zero.
int roundDivision(int numerator, int divisor, RoundingMode roundingMode) {
  if (divisor == 0) {
    throw ArgumentError.value(divisor, 'divisor', 'Divisor cannot be zero.');
  }

  final isQuotientNegative = (numerator < 0) ^ (divisor < 0);
  final absNumerator = numerator.abs();
  final absDivisor = divisor.abs();

  final quotient = absNumerator ~/ absDivisor;
  final remainder = absNumerator % absDivisor;

  if (remainder == 0) {
    return isQuotientNegative ? -quotient : quotient;
  }

  if (isQuotientNegative) {
    return switch (roundingMode) {
      RoundingMode.halfUp =>
        remainder * 2 >= absDivisor ? -(quotient + 1) : -quotient,
      RoundingMode.ceil => -quotient,
      RoundingMode.floor => -(quotient + 1),
      RoundingMode.truncate => -quotient,
    };
  } else {
    return switch (roundingMode) {
      RoundingMode.halfUp =>
        remainder * 2 >= absDivisor ? quotient + 1 : quotient,
      RoundingMode.ceil => quotient + 1,
      RoundingMode.floor => quotient,
      RoundingMode.truncate => quotient,
    };
  }
}
