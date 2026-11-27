import 'package:flutter/widgets.dart';
import 'package:gole_core/gole_core.dart';
import 'package:gole_number_system_fonts/gole_number_system_fonts.dart';

/// The text style that selects the Gole font for a [build]. Merge it into your
/// own style for text that holds only Gole digits.
///
/// In the Ligature build the style also sets `letterSpacing` to 0. The font
/// joins each pair of digits into one symbol, and letter spacing stops the
/// pairs from joining, so it must never be applied to the digits. If you need
/// letter spacing between symbols, use [GoleBuild.pua].
TextStyle goleDigitStyle([GoleBuild build = GoleBuild.ligature]) => build == GoleBuild.pua
    ? const TextStyle(fontFamily: goleFontFamilyPua, package: goleFontPackage)
    : const TextStyle(fontFamily: goleFontFamily, package: goleFontPackage, letterSpacing: 0);

/// A span that shows [value] in Gole, for `Text.rich`, `RichText` or as a
/// child of another span.
///
/// There is one child span for each piece of the text. Only the digits of a
/// number get the Gole font; signs, decimal points, separators, units and
/// words keep [style], so they are drawn in the app's own font.
///
/// Each number carries its ordinary decimal text as the semantics label, so a
/// screen reader says "123" and not "0123".
///
/// ```dart
/// Text.rich(
///   TextSpan(
///     children: [
///       const TextSpan(text: 'Total: '),
///       goleTextSpan(12747.2, options: const GoleOptions(decimals: 2)),
///     ],
///   ),
/// );
/// ```
///
/// In the Ligature build, a `letterSpacing` in [style] is not applied to the
/// digits; see [goleDigitStyle].
TextSpan goleTextSpan(Object value, {TextStyle? style, GoleOptions options = const GoleOptions()}) {
  final digits = goleDigitStyle(options.build);
  return TextSpan(
    style: style,
    children: [
      for (final segment in goleSegments(value, options))
        ...switch (segment) {
          GoleTextSegment() => [TextSpan(text: segment.text)],
          GoleNumberSegment() => [
            TextSpan(text: segment.integer, style: digits, semanticsLabel: segment.value),
            if (segment.separator.isNotEmpty) TextSpan(text: segment.separator, semanticsLabel: ''),
            if (segment.fraction.isNotEmpty) TextSpan(text: segment.fraction, style: digits, semanticsLabel: ''),
          ],
        },
    ],
  );
}
