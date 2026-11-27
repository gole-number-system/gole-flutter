import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gole/flutter_gole.dart';

import 'options.dart';

const _tooltipStyle = TextStyle(fontWeight: FontWeight.bold, fontSize: 14);

/// The spans of a tooltip line: [prefix], [value] in Gole, [suffix].
///
/// The tooltips of `fl_chart` take a string, a style and a list of child
/// spans. These are the child spans, built with [goleTextSpan], so only the
/// digits are set in the Gole font. Use it for the charts that have no helper
/// of their own here, such as `ScatterTooltipItem` and `RadarChartTitle`.
///
/// [value] is a number or text that contains numbers. The build comes from
/// [build], then from the [GoleTheme] above [context], then the default.
List<TextSpan> goleTooltipSpans(
  Object value, {
  BuildContext? context,
  int? decimals,
  int? minPairs,
  GoleBuild? build,
  String prefix = '',
  String suffix = '',
}) => [
  if (prefix.isNotEmpty) TextSpan(text: prefix),
  goleTextSpan(
    value is double ? cleanChartValue(value) : value,
    options: chartOptions(context, decimals: decimals, minPairs: minPairs, build: build),
  ),
  if (suffix.isNotEmpty) TextSpan(text: suffix),
];

/// One line of a line chart tooltip, with [value] in Gole.
LineTooltipItem goleLineTooltipItem(
  Object value, {
  BuildContext? context,
  int? decimals,
  int? minPairs,
  GoleBuild? build,
  TextStyle style = _tooltipStyle,
  String prefix = '',
  String suffix = '',
  TextAlign textAlign = TextAlign.center,
}) => LineTooltipItem(
  '',
  style,
  textAlign: textAlign,
  children: goleTooltipSpans(
    value,
    context: context,
    decimals: decimals,
    minPairs: minPairs,
    build: build,
    prefix: prefix,
    suffix: suffix,
  ),
);

/// A `getTooltipItems` callback for [LineTouchTooltipData] that shows the y
/// value of each touched spot in Gole.
///
/// Without [style], each line takes the colour of its series, as the default
/// tooltip of `fl_chart` does. [value] replaces the y value, for example to
/// show the x value too: `value: (spot) => '${spot.x.toInt()}: ${spot.y}'`.
GetLineTooltipItems goleLineTooltipItems({
  BuildContext? context,
  int? decimals,
  int? minPairs,
  GoleBuild? build,
  TextStyle? style,
  String prefix = '',
  String suffix = '',
  Object Function(LineBarSpot spot)? value,
}) =>
    (touchedSpots) => [
      for (final spot in touchedSpots)
        goleLineTooltipItem(
          value == null ? spot.y : value(spot),
          context: context,
          decimals: decimals,
          minPairs: minPairs,
          build: build,
          style:
              style ??
              _tooltipStyle.copyWith(color: spot.bar.gradient?.colors.first ?? spot.bar.color ?? Colors.blueGrey),
          prefix: prefix,
          suffix: suffix,
        ),
    ];

/// The content of a bar chart tooltip, with [value] in Gole.
BarTooltipItem goleBarTooltipItem(
  Object value, {
  BuildContext? context,
  int? decimals,
  int? minPairs,
  GoleBuild? build,
  TextStyle style = _tooltipStyle,
  String prefix = '',
  String suffix = '',
  TextAlign textAlign = TextAlign.center,
}) => BarTooltipItem(
  '',
  style,
  textAlign: textAlign,
  children: goleTooltipSpans(
    value,
    context: context,
    decimals: decimals,
    minPairs: minPairs,
    build: build,
    prefix: prefix,
    suffix: suffix,
  ),
);

/// A `getTooltipItem` callback for [BarTouchTooltipData] that shows the value
/// of the touched rod (`rod.toY`) in Gole.
///
/// Without [style], the text takes the colour of the rod, as the default
/// tooltip of `fl_chart` does. [value] replaces the rod value.
GetBarTooltipItem goleBarTooltipItems({
  BuildContext? context,
  int? decimals,
  int? minPairs,
  GoleBuild? build,
  TextStyle? style,
  String prefix = '',
  String suffix = '',
  Object Function(BarChartGroupData group, int groupIndex, BarChartRodData rod, int rodIndex)? value,
}) =>
    (group, groupIndex, rod, rodIndex) => goleBarTooltipItem(
      value == null ? rod.toY : value(group, groupIndex, rod, rodIndex),
      context: context,
      decimals: decimals,
      minPairs: minPairs,
      build: build,
      style: style ?? _tooltipStyle.copyWith(color: rod.gradient?.colors.first ?? rod.color ?? Colors.blueGrey),
      prefix: prefix,
      suffix: suffix,
    );
