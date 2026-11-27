import 'package:flutter/widgets.dart';
import 'package:flutter_gole/flutter_gole.dart';

/// One entry of a [GoleLegend].
@immutable
class GoleLegendItem {
  /// Creates a legend entry for one series or section.
  const GoleLegendItem({required this.color, required this.label, this.value});

  /// Colour of the series or section.
  final Color color;

  /// Name of the series. Numbers in it are shown in Gole: `'Line 12'`, `'2026'`.
  final String label;

  /// An optional number shown after the label, such as a total.
  final Object? value;
}

/// A legend for a chart, with every number in Gole.
///
/// `fl_chart` draws no legend of its own; put this next to the chart.
///
/// ```dart
/// const GoleLegend(
///   items: [
///     GoleLegendItem(color: Colors.indigo, label: '2025', value: 1280),
///     GoleLegendItem(color: Colors.teal, label: '2026', value: 1415),
///   ],
/// )
/// ```
class GoleLegend extends StatelessWidget {
  /// Creates a legend from [items].
  const GoleLegend({
    super.key,
    required this.items,
    this.direction = Axis.horizontal,
    this.spacing = 16,
    this.runSpacing = 8,
    this.indicatorSize = 12,
    this.indicatorShape = BoxShape.rectangle,
    this.decimals,
    this.minPairs,
    GoleBuild? build,
    this.style,
    this.valueStyle,
  }) : goleBuild = build;

  /// The entries, in order.
  final List<GoleLegendItem> items;

  /// Horizontal: the entries flow in rows. Vertical: one entry per line.
  final Axis direction;

  /// Space between two entries.
  final double spacing;

  /// Space between two rows of entries, when horizontal.
  final double runSpacing;

  /// Width and height of the colour mark.
  final double indicatorSize;

  /// Shape of the colour mark.
  final BoxShape indicatorShape;

  /// Fixed number of fraction digits of the values.
  final int? decimals;

  /// Minimum number of symbols in the whole part of the values.
  final int? minPairs;

  /// The font build. Defaults to the build of the [GoleTheme].
  final GoleBuild? goleBuild;

  /// Style of the labels.
  final TextStyle? style;

  /// Style of the values. Defaults to [style].
  final TextStyle? valueStyle;

  Widget _entry(GoleLegendItem item) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ExcludeSemantics(
        child: SizedBox.square(
          dimension: indicatorSize,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: item.color,
              shape: indicatorShape,
              borderRadius: indicatorShape == BoxShape.rectangle ? const BorderRadius.all(Radius.circular(2)) : null,
            ),
          ),
        ),
      ),
      const SizedBox(width: 6),
      GoleText(item.label, build: goleBuild, style: style),
      if (item.value != null) ...[
        const SizedBox(width: 6),
        Gole(value: item.value!, decimals: decimals, minPairs: minPairs, build: goleBuild, style: valueStyle ?? style),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) => Wrap(
    direction: direction,
    spacing: direction == Axis.horizontal ? spacing : runSpacing,
    runSpacing: direction == Axis.horizontal ? runSpacing : spacing,
    children: [for (final item in items) _entry(item)],
  );
}
