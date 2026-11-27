import 'package:flutter/widgets.dart';
import 'package:flutter_gole/flutter_gole.dart';

/// The conversion options for a chart helper: the arguments first, then the
/// [GoleTheme] above [context], then the defaults.
GoleOptions chartOptions(BuildContext? context, {int? decimals, int? minPairs, GoleBuild? build}) {
  final theme = context == null ? const GoleThemeData() : GoleTheme.of(context);
  return theme.options(decimals: decimals, minPairs: minPairs, build: build, grouping: '', decimalSeparator: '.');
}

/// An axis or data value without the noise of binary fractions:
/// `0.30000000000000004` → `0.3`.
double cleanChartValue(double value) => value.isFinite ? double.parse(value.toStringAsPrecision(12)) : value;
