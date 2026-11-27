// The comments show the string and, in brackets, the symbols the font draws.
// ignore_for_file: avoid_print
import 'package:gole_core/gole_core.dart';

void main() {
  print(toGole(123)); // 0123 [01][23]
  print(toGole(12.5)); // 12.50 [12].[50]
  print(toGole(1.005, const GoleOptions(decimals: 2))); // 01.01
  print(toGole('Invoice 505-2347, due 1/5/2026')); // Invoice 0505-2347, due 01/05/2026
  print(toGole('Total 1,234.5 kg', const GoleOptions(grouping: ','))); // Total 1234.50 kg

  // For the PUA build of the font: one character per symbol.
  print(toGolePua(2026).runes.map((rune) => 'U+${rune.toRadixString(16).toUpperCase()}').join(' ')); // U+E455 U+E45B

  print(golePairs('1863486135148634156')); // [01, 86, 34, 86, 13, 51, 48, 63, 41, 56]
  print(fromGole('0123')); // 123.0

  final now = formatDatePattern(DateTime.now(), 'DD.MM.YYYY HH:mm');
  print(toGole(now, const GoleOptions(decimalSeparator: '')));

  // The digits go in the Gole font, everything else stays in the app's font.
  for (final segment in goleSegments('-4.5 °C')) {
    switch (segment) {
      case GoleNumberSegment():
        print('number ${segment.integer} ${segment.separator} ${segment.fraction}');
      case GoleTextSegment():
        print('text   "${segment.text}"');
    }
  }
}
