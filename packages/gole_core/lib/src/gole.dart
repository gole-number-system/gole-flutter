import 'decimal.dart';

/// The two builds of the GoleStandard font.
enum GoleBuild {
  /// The text stays ordinary padded digits (`'0123'`); the font joins each
  /// pair into one symbol. Copy, paste and search keep working.
  ligature,

  /// Each pair is one Private Use Area character ([golePuaBase] + pair).
  /// For text engines that do not apply ligatures.
  pua,
}

/// Code point of the PUA character for the pair `00`. The pair `n` is `golePuaBase + n`.
const int golePuaBase = 0xE441;

/// Code point of the PUA character for the pair `99`.
const int golePuaEnd = golePuaBase + 99;

/// Options for writing a value in Gole.
class GoleOptions {
  /// Creates a set of options.
  const GoleOptions({
    this.decimals,
    this.minPairs = 1,
    this.build = GoleBuild.ligature,
    this.grouping = '',
    this.decimalSeparator = '.',
  });

  /// Fixed number of fraction digits, rounded half away from zero.
  /// Only applies when the value is a single number, not mixed text.
  final int? decimals;

  /// Minimum number of Gole symbols in the whole part: `minPairs: 2` writes 7 as `[00][07]`.
  final int minPairs;

  /// Font build the output is for.
  final GoleBuild build;

  /// Thousands separator to remove from numbers in mixed text, for example `','`.
  /// With the default `''`, separators are left alone and each group is padded on its own.
  final String grouping;

  /// Character that starts the fraction in mixed text.
  /// Pass `''` to treat every run of digits as a whole number,
  /// for example in dotted dates such as `1.5.2026`.
  final String decimalSeparator;

  /// A copy of these options with the given fields replaced.
  GoleOptions copyWith({
    int? decimals,
    int? minPairs,
    GoleBuild? build,
    String? grouping,
    String? decimalSeparator,
  }) =>
      GoleOptions(
        decimals: decimals ?? this.decimals,
        minPairs: minPairs ?? this.minPairs,
        build: build ?? this.build,
        grouping: grouping ?? this.grouping,
        decimalSeparator: decimalSeparator ?? this.decimalSeparator,
      );

  @override
  bool operator ==(Object other) =>
      other is GoleOptions &&
      other.decimals == decimals &&
      other.minPairs == minPairs &&
      other.build == build &&
      other.grouping == grouping &&
      other.decimalSeparator == decimalSeparator;

  @override
  int get hashCode => Object.hash(decimals, minPairs, build, grouping, decimalSeparator);
}

/// A piece of converted text: either one Gole number or the plain text between numbers.
sealed class GoleSegment {
  const GoleSegment(this.text);

  /// Text to display.
  final String text;
}

/// Plain text between numbers: a sign, a separator, a unit, words.
/// Show it in the app's own font.
final class GoleTextSegment extends GoleSegment {
  /// Creates a text segment.
  const GoleTextSegment(super.text);

  @override
  String toString() => 'GoleTextSegment("$text")';
}

/// One number written in Gole. [text] is `integer + separator + fraction`.
final class GoleNumberSegment extends GoleSegment {
  /// Creates a number segment.
  const GoleNumberSegment({
    required String text,
    required this.value,
    required this.integer,
    required this.separator,
    required this.fraction,
    required this.pairs,
    required this.integerPairs,
    required this.padLeft,
    required this.padRight,
  }) : super(text);

  /// The decimal number this segment stands for, as it was written: `'12.5'`.
  final String value;

  /// Whole part in the chosen build: padded digits or PUA characters. Set this in the Gole font.
  final String integer;

  /// Decimal separator, or `''` when there is no fraction. Not a Gole glyph.
  final String separator;

  /// Fraction part in the chosen build. Set this in the Gole font.
  final String fraction;

  /// The decimal digit pairs behind the symbols: `['12', '50']`.
  final List<String> pairs;

  /// How many of [pairs] belong to the whole part.
  final int integerPairs;

  /// Zeros added in front of the whole part: 1 for `123`, 0 for `35`, more with `minPairs`.
  final int padLeft;

  /// Zeros added after the fraction: 1 for `12.5`, otherwise 0.
  final int padRight;

  @override
  String toString() => 'GoleNumberSegment("$text", value: "$value", pairs: $pairs)';
}

final _pair = RegExp(r'\d\d');
final _nonDigit = RegExp(r'\D');
final _digits = RegExp(r'\d+');
final _leadingSpace = RegExp(r'^\s*');
final _trailingSpace = RegExp(r'\s*$');
final _special = RegExp(r'[-.*+?^${}()|[\]\\]');

String _padInteger(String digits, int minPairs) =>
    (digits.length.isOdd ? '0$digits' : digits).padLeft((minPairs < 1 ? 1 : minPairs) * 2, '0');

String _padFraction(String digits) => digits.length.isOdd ? '${digits}0' : digits;

String _pairsToPua(String paddedDigits) =>
    paddedDigits.replaceAllMapped(_pair, (match) => String.fromCharCode(golePuaBase + int.parse(match[0]!)));

List<String> _pairsOf(String paddedDigits) => [for (final match in _pair.allMatches(paddedDigits)) match[0]!];

/// Build one number segment from digits that are already split. Not part of the public API.
GoleNumberSegment numberSegment(
  String value,
  String integerDigits,
  String separator,
  String? fractionDigits,
  GoleOptions options,
) {
  final paddedInteger = _padInteger(integerDigits, options.minPairs);
  final paddedFraction = fractionDigits == null ? '' : _padFraction(fractionDigits);
  final pua = options.build == GoleBuild.pua;
  final integer = pua ? _pairsToPua(paddedInteger) : paddedInteger;
  final fraction = pua ? _pairsToPua(paddedFraction) : paddedFraction;
  final sep = fractionDigits == null ? '' : separator;
  final integerPairs = _pairsOf(paddedInteger);
  return GoleNumberSegment(
    text: integer + sep + fraction,
    value: value,
    integer: integer,
    separator: sep,
    fraction: fraction,
    pairs: List.unmodifiable([...integerPairs, ..._pairsOf(paddedFraction)]),
    integerPairs: integerPairs.length,
    padLeft: paddedInteger.length - integerDigits.length,
    padRight: paddedFraction.length - (fractionDigits?.length ?? 0),
  );
}

/// Groups after the first must have two or three digits (covers 1,234,567 and 12,34,567).
bool _isGrouped(List<String> groups) =>
    groups.first.length <= 3 && groups.skip(1).every((group) => group.length == 2 || group.length == 3);

List<GoleSegment> _textSegments(String text, GoleOptions options) {
  final decimal = options.decimalSeparator;
  final grouping = options.grouping;
  final joiners = {
    ...decimal.runes,
    ...grouping.runes,
  }.map((rune) => String.fromCharCode(rune).replaceAllMapped(_special, (match) => '\\${match[0]}')).join();
  // A chain is runs of digits joined by single separator characters: '1,234.5', '192.168.1.1'.
  final chain = joiners.isEmpty ? _digits : RegExp('\\d+(?:[$joiners]\\d+)*');

  final segments = <GoleSegment>[];
  void pushText(String piece) {
    if (piece.isEmpty) return;
    if (segments.isNotEmpty && segments.last is GoleTextSegment) {
      segments[segments.length - 1] = GoleTextSegment(segments.last.text + piece);
    } else {
      segments.add(GoleTextSegment(piece));
    }
  }

  var cursor = 0;
  for (final match in chain.allMatches(text)) {
    final source = match[0]!;
    pushText(text.substring(cursor, match.start));
    cursor = match.end;

    final groups = source.split(_nonDigit);
    final separators = [for (final separator in _nonDigit.allMatches(source)) separator[0]!];
    final hasFraction = decimal.isNotEmpty &&
        separators.isNotEmpty &&
        separators.last == decimal &&
        separators.indexOf(decimal) == separators.length - 1;
    final integerGroups = hasFraction ? groups.sublist(0, groups.length - 1) : groups;
    final integerSeparators = hasFraction ? separators.sublist(0, separators.length - 1) : separators;
    final integerIsOneNumber = integerGroups.length == 1 ||
        (grouping.isNotEmpty && integerSeparators.every(grouping.contains) && _isGrouped(integerGroups));

    if (integerIsOneNumber) {
      segments.add(numberSegment(source, integerGroups.join(), decimal, hasFraction ? groups.last : null, options));
    } else {
      // Not one number (a dotted date, an IP address, a version): pad every run on its own.
      for (var i = 0; i < groups.length; i++) {
        segments.add(numberSegment(groups[i], groups[i], '', null, options));
        if (i < separators.length) pushText(separators[i]);
      }
    }
  }
  pushText(text.substring(cursor));
  return segments;
}

/// Convert a value into segments: Gole numbers and the plain text around them.
///
/// This is the function the others are built on; use it when the digits and
/// the surrounding text need different fonts.
///
/// [value] is an [int], a [double], a [BigInt] or a [String]; anything else
/// throws an [ArgumentError]. A single number (`123`, `'-4.5'`,
/// `BigInt.from(12)`, `'1,00,000'`) becomes one number segment, with its sign
/// as a text segment in front. Any other string is treated as mixed text and
/// every run of digits in it is padded separately.
///
/// For numbers with more than 15 significant digits pass a [String] or a
/// [BigInt]. A [double] cannot hold them, and on the web an [int] is a
/// JavaScript number that loses precision above 2^53.
List<GoleSegment> goleSegments(Object value, [GoleOptions options = const GoleOptions()]) {
  final parsed = parseDecimal(value);
  if (parsed == null) return _textSegments(value is double ? value.toString() : value as String, options);

  final parts = options.decimals == null ? parsed : roundDecimal(parsed, options.decimals!);
  final fraction = parts.fraction == null || parts.fraction!.isEmpty ? null : parts.fraction;
  final unsigned = formatDecimal(
    DecimalParts(integer: parts.integer.isEmpty ? '0' : parts.integer, fraction: parts.fraction),
  );
  final segments = <GoleSegment>[
    if (parts.sign.isNotEmpty) GoleTextSegment(parts.sign),
    numberSegment(unsigned, parts.integer, '.', fraction, options),
  ];
  if (value is! String) return segments;
  // Keep the spaces around a number in a string, so ' 7 ' between two widgets stays apart from them.
  final before = _leadingSpace.stringMatch(value)!;
  final after = _trailingSpace.stringMatch(value)!;
  return [
    if (before.isNotEmpty) GoleTextSegment(before),
    ...segments,
    if (after.isNotEmpty) GoleTextSegment(after),
  ];
}

/// Write a value in Gole.
///
/// The whole part is padded with a `0` on the left and the fraction with a
/// `0` on the right, so every part has whole pairs of digits. With the
/// Ligature build (default) the padded digits are the result; with
/// [GoleBuild.pua] each pair becomes one Private Use Area character.
///
/// ```dart
/// toGole(123);                               // '0123'        shows [01][23]
/// toGole(12.5);                              // '12.50'       shows [12].[50]
/// toGole(-4.5);                              // '-04.50'
/// toGole(1.005, GoleOptions(decimals: 2));   // '01.01'
/// toGole('20/11/2026');                      // '20/11/2026'  shows [20]/[11]/[20][26]
/// toGole('Bill 505-2347');                   // 'Bill 0505-2347'
/// ```
///
/// See [goleSegments] for the accepted values.
String toGole(Object value, [GoleOptions options = const GoleOptions()]) =>
    goleSegments(value, options).map((segment) => segment.text).join();

/// Same as [toGole] with `build: GoleBuild.pua`: `toGolePua(123)` → `''`.
String toGolePua(Object value, [GoleOptions options = const GoleOptions()]) =>
    toGole(value, options.copyWith(build: GoleBuild.pua));

/// The plain decimal text a Gole rendering stands for, for a semantics label
/// or a tooltip: `goleLabel(12747.2, GoleOptions(decimals: 2))` → `'12747.20'`.
String goleLabel(Object value, [GoleOptions options = const GoleOptions()]) => goleSegments(
      value,
      options,
    ).map((segment) => segment is GoleNumberSegment ? segment.value : segment.text).join();

/// The digit pairs of a value, in order: `golePairs(123)` → `['01', '23']`.
List<String> golePairs(Object value, [GoleOptions options = const GoleOptions()]) => [
      for (final segment in goleSegments(value, options))
        if (segment is GoleNumberSegment) ...segment.pairs,
    ];

/// How many Gole symbols a value takes: `goleCount('1863486135148634156')` → `10`.
int goleCount(Object value, [GoleOptions options = const GoleOptions()]) => golePairs(value, options).length;

/// PUA text → padded decimal digits: `''` → `'0123'`.
/// Characters that are not Gole symbols pass through unchanged.
String fromGolePua(String text) {
  final out = StringBuffer();
  for (final rune in text.runes) {
    if (rune >= golePuaBase && rune <= golePuaEnd) {
      out.write((rune - golePuaBase).toString().padLeft(2, '0'));
    } else {
      out.writeCharCode(rune);
    }
  }
  return out.toString();
}

/// Read one Gole number back as a [double]. Works for both builds:
/// `fromGole('0123')` → `123`, `fromGole('.')` → `12.5`.
///
/// Returns [double.nan] when the text is not a single number. For long
/// numbers that a [double] cannot hold, use [fromGolePua] and keep the string.
double fromGole(String text) {
  final parts = parseDecimal(fromGolePua(text));
  if (parts == null) return double.nan;
  final sign = parts.sign == '-' || parts.sign == '−' ? '-' : '';
  final integer = parts.integer.isEmpty ? '0' : parts.integer;
  final fraction = parts.fraction == null || parts.fraction!.isEmpty ? '0' : parts.fraction;
  return double.parse('$sign$integer.$fraction');
}

/// The single Gole symbol for a value from 0 to 99.
///
/// Throws a [RangeError] for any other value.
String goleSymbol(int n, [GoleBuild build = GoleBuild.ligature]) {
  RangeError.checkValueInInterval(n, 0, 99, 'n', 'A Gole symbol stands for an integer from 0 to 99');
  return build == GoleBuild.pua ? String.fromCharCode(golePuaBase + n) : n.toString().padLeft(2, '0');
}

/// A reusable formatter with fixed options, handy for chart ticks and table columns.
///
/// ```dart
/// final money = goleFormatter(GoleOptions(decimals: 2));
/// money(12747.2); // '012747.20'
/// ```
String Function(Object value) goleFormatter([GoleOptions options = const GoleOptions()]) =>
    (value) => toGole(value, options);
