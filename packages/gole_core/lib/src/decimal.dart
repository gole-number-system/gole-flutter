/// A plain decimal number split into its parts. No exponent, no grouping.
class DecimalParts {
  /// Creates the parts of a decimal number.
  const DecimalParts({this.sign = '', required this.integer, this.fraction});

  /// `''`, `'-'`, `'+'` or `'−'` (U+2212), exactly as given.
  final String sign;

  /// Digits before the decimal point. May be empty (`'.5'`). Leading zeros are kept.
  final String integer;

  /// Digits after the decimal point, or `null` when there is no decimal point.
  final String? fraction;

  @override
  bool operator ==(Object other) =>
      other is DecimalParts && other.sign == sign && other.integer == integer && other.fraction == fraction;

  @override
  int get hashCode => Object.hash(sign, integer, fraction);

  @override
  String toString() =>
      'DecimalParts(sign: "$sign", integer: "$integer", fraction: ${fraction == null ? null : '"$fraction"'})';
}

final _numeric = RegExp(r'^([+\-−]?)(\d*)(?:\.(\d*))?(?:[eE]([+-]?\d+))?$');
// A number written with thousands separators: 1,234,567 · 12,34,567 · 1_000 · 1 234.5
final _grouped = RegExp(r"^[+\-−]?\d{1,3}(?:[,_'’\s]\d{2,3})+(?:\.\d*)?$");
final _grouping = RegExp(r"[,_'’\s]");
final _leadingZeros = RegExp(r'^0+(?=\d)');

/// The text of a value that can be written in Gole.
///
/// Throws an [ArgumentError] when [value] is not an [int], a [double],
/// a [BigInt] or a [String]. Not part of the public API.
String valueText(Object value) {
  if (value is String) return value;
  if (value is BigInt) return value.toString();
  if (value is num) {
    if (value == 0) return '0';
    // 12.0 is written as 12, as it is on the web, where int and double are one type.
    final text = value.toString();
    return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
  }
  throw ArgumentError.value(value, 'value', 'Must be an int, a double, a BigInt or a String');
}

/// Move the decimal point of `integer.fraction` by [exponent] places.
(String, String) _shift(String integer, String fraction, int exponent) {
  if (exponent > 0) {
    final moved = fraction.padRight(exponent, '0');
    return (integer + moved.substring(0, exponent), moved.substring(exponent));
  }
  final moved = integer.padLeft(-exponent, '0');
  final cut = moved.length + exponent;
  return (moved.substring(0, cut), moved.substring(cut) + fraction);
}

/// Split one decimal number into sign, integer digits and fraction digits.
///
/// Accepts an [int], a [double], a [BigInt] or a numeric [String]; anything
/// else throws an [ArgumentError]. Thousands separators (`,` `_` `'` or a
/// space between groups of two or three digits) are removed and exponents are
/// expanded, so `'1,00,000'` → `100000` and `1e21` → `1000000000000000000000`.
///
/// Returns `null` when the value is not a single finite number
/// (`double.nan`, `'12:05'`, `'abc'`).
DecimalParts? parseDecimal(Object value) {
  if (value is double && !value.isFinite) return null;
  final text = valueText(value).trim();
  final match = _numeric.firstMatch(_grouped.hasMatch(text) ? text.replaceAll(_grouping, '') : text);
  if (match == null) return null;

  final sign = match[1] ?? '';
  var integer = match[2] ?? '';
  var fraction = match[3];
  if (integer.isEmpty && (fraction == null || fraction.isEmpty)) return null; // '', '.', '-', 'e5'

  final exponent = match[4] == null ? 0 : int.tryParse(match[4]!);
  if (exponent == null || exponent.abs() > 10000) return null;
  if (exponent != 0) {
    (integer, fraction) = _shift(integer, fraction ?? '', exponent);
    integer = integer.replaceFirst(_leadingZeros, '');
    if (fraction.isEmpty) fraction = null;
  }
  return DecimalParts(sign: sign, integer: integer, fraction: fraction);
}

/// Add one to a string of digits: `'199'` → `'200'`, `'99'` → `'100'`.
String _increment(String digits) {
  final out = digits.codeUnits.toList();
  for (var i = out.length - 1; i >= 0; i--) {
    if (out[i] != 0x39 /* 9 */) {
      out[i]++;
      return String.fromCharCodes(out);
    }
    out[i] = 0x30;
  }
  return '1${String.fromCharCodes(out)}';
}

/// Round to a fixed number of fraction digits, working on the digits
/// themselves so long values keep every digit and nothing passes through a
/// [double]. Ties round away from zero: `1.005` → `1.01`.
///
/// Throws a [RangeError] when [decimals] is negative.
DecimalParts roundDecimal(DecimalParts parts, int decimals) {
  if (decimals < 0) {
    throw RangeError.value(decimals, 'decimals', 'Must be a non-negative integer');
  }
  final fraction = parts.fraction ?? '';
  var integer = parts.integer.isEmpty ? '0' : parts.integer;
  var kept = (fraction.length > decimals ? fraction.substring(0, decimals) : fraction).padRight(decimals, '0');

  if (fraction.length > decimals && fraction.codeUnitAt(decimals) >= 0x35 /* 5 */) {
    final width = integer.length;
    final bumped = _increment(integer + kept);
    integer = bumped.substring(0, bumped.length - decimals).padLeft(width, '0');
    kept = bumped.substring(bumped.length - decimals);
  }
  return DecimalParts(sign: parts.sign, integer: integer, fraction: decimals == 0 ? null : kept);
}

/// Join the parts back into a plain decimal string.
String formatDecimal(DecimalParts parts) =>
    parts.sign + parts.integer + (parts.fraction == null ? '' : '.${parts.fraction}');
