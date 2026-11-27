import 'package:flutter/widgets.dart';
import 'package:flutter_gole/flutter_gole.dart';

import 'options.dart';

/// The Gole text of [value], for the chart labels that `fl_chart` paints from
/// a plain string: pie section titles, `HorizontalLineLabel`,
/// `VerticalLineLabel` and similar.
///
/// Those labels take one string and one style, so the whole string is set in
/// one font. Give the label the style from [goleChartTextStyle] with the same
/// build. Keep such a label to the number itself: a sign or a decimal point
/// falls back to the app font, but letters in the PUA build and digits you do
/// not want converted have no way out. Where the chart accepts a widget or
/// spans, prefer `goleSideTitles`, the tooltip helpers or `GolePieBadge`.
///
/// The build comes from [build], then from the [GoleTheme] above [context],
/// then the default.
String goleChartText(Object value, {BuildContext? context, int? decimals, int? minPairs, GoleBuild? build}) => toGole(
  value is double ? cleanChartValue(value) : value,
  chartOptions(context, decimals: decimals, minPairs: minPairs, build: build),
);

/// The text style for a label written with [goleChartText]: [style] with the
/// Gole font family of the build.
///
/// In the Ligature build the letter spacing is set to 0, because letter
/// spacing stops the font from joining digit pairs into symbols. Use the PUA
/// build if the label needs letter spacing.
TextStyle goleChartTextStyle({BuildContext? context, GoleBuild? build, TextStyle? style}) {
  final digits = goleDigitStyle(chartOptions(context, build: build).build);
  return style == null ? digits : style.merge(digits);
}
