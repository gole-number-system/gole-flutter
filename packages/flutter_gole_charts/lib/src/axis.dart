import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_gole/flutter_gole.dart';

import 'options.dart';

/// Turns an axis value into the text of its title, for [goleSideTitles].
typedef GoleAxisLabel = String Function(double value, TitleMeta meta);

/// Axis titles in Gole, for `AxisTitles(sideTitles: goleSideTitles())`.
///
/// `fl_chart` asks for a widget for each title, so each title is a [Gole]
/// widget inside a [SideTitleWidget]: only the digits are set in the Gole
/// font and screen readers get the decimal value.
///
/// By default the title is the axis value, with [decimals] fraction digits
/// when given. Pass [label] to write the title yourself, for example a date
/// or a value with a unit; every number in that text is shown in Gole.
///
/// [build] defaults to the build of the [GoleTheme] above the chart.
/// [showTitles], [reservedSize], [interval], [minIncluded] and [maxIncluded]
/// are passed to [SideTitles]; [space] and [angle] to [SideTitleWidget].
///
/// A Gole number is about half as wide as its decimal form, but the default
/// [reservedSize] of `fl_chart` (22) is still small for a vertical axis.
SideTitles goleSideTitles({
  bool showTitles = true,
  double reservedSize = 32,
  double? interval,
  bool minIncluded = true,
  bool maxIncluded = true,
  int? decimals,
  int? minPairs,
  GoleBuild? build,
  TextStyle? style,
  GoleAxisLabel? label,
  double space = 8,
  double angle = 0,
}) => SideTitles(
  showTitles: showTitles,
  reservedSize: reservedSize,
  interval: interval,
  minIncluded: minIncluded,
  maxIncluded: maxIncluded,
  getTitlesWidget: (value, meta) => SideTitleWidget(
    meta: meta,
    space: space,
    angle: angle,
    child: label == null
        ? Gole(value: cleanChartValue(value), decimals: decimals, minPairs: minPairs, build: build, style: style)
        : GoleText(label(value, meta), minPairs: minPairs, build: build, style: style),
  ),
);
