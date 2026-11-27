import 'package:flutter/material.dart';
import 'package:flutter_gole/flutter_gole.dart';

import 'options.dart';

/// A small badge with a Gole number, for `PieChartSectionData.badgeWidget`.
///
/// A pie section title is painted from a plain string, but the badge is a
/// widget, so here only the digits are set in the Gole font, [prefix] and
/// [suffix] (`'%'`) stay in the app font, and screen readers get the decimal
/// value.
///
/// ```dart
/// PieChartSectionData(
///   value: 40,
///   showTitle: false,
///   badgeWidget: const GolePieBadge(value: 40, suffix: '%'),
///   badgePositionPercentageOffset: 1.1,
/// )
/// ```
class GolePieBadge extends StatelessWidget {
  /// Creates a badge that shows [value] in Gole.
  const GolePieBadge({
    super.key,
    required this.value,
    this.decimals,
    this.minPairs,
    GoleBuild? build,
    this.prefix = '',
    this.suffix = '',
    this.style,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 1,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  }) : goleBuild = build;

  /// The number: an [int], a [double], a [BigInt] or a [String].
  final Object value;

  /// Fixed number of fraction digits.
  final int? decimals;

  /// Minimum number of symbols in the whole part.
  final int? minPairs;

  /// The font build. Defaults to the build of the [GoleTheme].
  final GoleBuild? goleBuild;

  /// Text before the number, in the app font.
  final String prefix;

  /// Text after the number, in the app font, for example `'%'`.
  final String suffix;

  /// Style of the text.
  final TextStyle? style;

  /// Fill of the badge. Defaults to the surface colour of the theme.
  final Color? backgroundColor;

  /// Border of the badge. Defaults to the outline colour of the theme.
  final Color? borderColor;

  /// Width of the border; 0 for none.
  final double borderWidth;

  /// Corner radius of the badge.
  final BorderRadius borderRadius;

  /// Space between the border and the text.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final options = chartOptions(context, decimals: decimals, minPairs: minPairs, build: goleBuild);
    final number = value is double ? cleanChartValue(value as double) : value;
    return Semantics(
      label: '$prefix${goleLabel(number, options)}$suffix',
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: backgroundColor ?? colors.surface,
            borderRadius: borderRadius,
            border: borderWidth > 0 ? Border.all(color: borderColor ?? colors.outline, width: borderWidth) : null,
          ),
          child: Padding(
            padding: padding,
            child: Text.rich(
              TextSpan(
                children: [
                  if (prefix.isNotEmpty) TextSpan(text: prefix),
                  goleTextSpan(number, options: options),
                  if (suffix.isNotEmpty) TextSpan(text: suffix),
                ],
              ),
              style: style,
              maxLines: 1,
            ),
          ),
        ),
      ),
    );
  }
}
