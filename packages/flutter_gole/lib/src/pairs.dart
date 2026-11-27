import 'package:flutter/material.dart';
import 'package:gole_core/gole_core.dart';

import 'span.dart';
import 'theme.dart';

/// A number broken into its pairs: one box for each Gole symbol, with the two
/// decimal digits underneath.
///
/// A box that holds a padding zero is drawn differently and its zero is
/// dimmed, so `GolePairs(value: 123)` shows `[01][23]` with the first box
/// marked. Useful for teaching, onboarding and debugging.
///
/// The look comes from [style], then from `GoleTheme.of(context).pairsStyle`,
/// then from the app's `Theme`. Screen readers get the ordinary decimal text.
class GolePairs extends StatelessWidget {
  /// Shows the pairs of [value].
  const GolePairs({
    super.key,
    required this.value,
    this.decimals,
    this.minPairs,
    GoleBuild? build,
    this.showDigits = true,
    this.style,
  }) : goleBuild = build;

  /// The number: an `int`, a `double`, a `BigInt` or a `String`.
  final Object value;

  /// Fixed number of fraction digits.
  final int? decimals;

  /// Minimum number of symbols in the whole part.
  final int? minPairs;

  /// Font build, set with the `build` argument. Default: the build of the [GoleTheme].
  final GoleBuild? goleBuild;

  /// Show the two decimal digits under each symbol.
  final bool showDigits;

  /// Styling for this widget, on top of the theme's.
  final GolePairsStyle? style;

  @override
  Widget build(BuildContext context) {
    final gole = GoleTheme.of(context);
    final theme = Theme.of(context);
    final options = gole.options(decimals: decimals, minPairs: minPairs, build: goleBuild);
    final radius = BorderRadius.circular(8);
    final resolved = GolePairsStyle(
      symbolStyle: theme.textTheme.headlineSmall,
      digitsStyle: theme.textTheme.labelSmall,
      padDigitsStyle: TextStyle(color: theme.colorScheme.outline),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: radius,
      ),
      padDecoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        border: Border.all(color: theme.colorScheme.outline),
        borderRadius: radius,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      spacing: 4,
      runSpacing: 4,
    ).merge(gole.pairsStyle).merge(style);
    final symbolStyle = resolved.symbolStyle!.merge(goleDigitStyle(options.build));
    final padDigitsStyle = resolved.digitsStyle!.merge(resolved.padDigitsStyle);

    final items = <Widget>[];
    for (final segment in goleSegments(value, options)) {
      if (segment is! GoleNumberSegment) {
        if (segment.text.trim().isNotEmpty) items.add(Text(segment.text, style: resolved.symbolStyle));
        continue;
      }
      for (final (i, pair) in segment.pairs.indexed) {
        if (segment.separator.isNotEmpty && i == segment.integerPairs) {
          items.add(Text(segment.separator, style: resolved.symbolStyle));
        }
        // The padding zeros are the first digits of the whole part and the last digit of the fraction.
        final padFirst = i * 2 < segment.padLeft;
        final padSecond = i * 2 + 1 < segment.padLeft || (segment.padRight > 0 && i == segment.pairs.length - 1);
        items.add(
          DecoratedBox(
            key: ValueKey('gole-pair-${items.length}'),
            decoration: (padFirst || padSecond ? resolved.padDecoration : resolved.decoration)!,
            child: Padding(
              padding: resolved.padding!,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(goleSymbol(int.parse(pair), options.build), style: symbolStyle),
                  if (showDigits)
                    Text.rich(
                      TextSpan(
                        style: resolved.digitsStyle,
                        children: [
                          TextSpan(text: pair[0], style: padFirst ? padDigitsStyle : null),
                          TextSpan(text: pair[1], style: padSecond ? padDigitsStyle : null),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      }
    }

    return Semantics(
      label: goleLabel(value, options),
      child: ExcludeSemantics(
        child: Wrap(
          spacing: resolved.spacing!,
          runSpacing: resolved.runSpacing!,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: items,
        ),
      ),
    );
  }
}
