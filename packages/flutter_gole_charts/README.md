# flutter_gole_charts

Helpers that show the numbers of [`fl_chart`](https://pub.dev/packages/fl_chart) charts in the **Gole Number System** (base 100: one symbol for each pair of decimal digits): axis titles, tooltips, pie badges, painted labels and legends.

```dart
LineChart(
  LineChartData(
    lineBarsData: [LineChartBarData(spots: spots)],
    titlesData: FlTitlesData(
      leftTitles: AxisTitles(sideTitles: goleSideTitles(reservedSize: 40)),
      bottomTitles: AxisTitles(sideTitles: goleSideTitles()),
    ),
    lineTouchData: LineTouchData(
      touchTooltipData: LineTouchTooltipData(getTooltipItems: goleLineTooltipItems(context: context)),
    ),
  ),
);
```

> **Licence:** this code is open source under MIT. The GoleStandard fonts that draw the symbols are a separate package under their own licence; installing this package grants no commercial rights to them. See [Licence](#licence).

## Install

```sh
flutter pub add flutter_gole_charts fl_chart
```

This also installs [`flutter_gole`](https://pub.dev/packages/flutter_gole) and the fonts. Built and tested with `fl_chart` 1.3.

```dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_gole_charts/flutter_gole_charts.dart';
```

## Which helper for which part of a chart

`fl_chart` takes text in three ways, and each needs a different helper.

| The chart takes | Where | Use | Only the digits in the Gole font? |
| --- | --- | --- | --- |
| A widget | Axis titles, pie badges | `goleSideTitles`, `GolePieBadge` | Yes |
| A string, a style and child spans | Line, bar and scatter tooltips, radar titles | `goleLineTooltipItems`, `goleBarTooltipItems`, `goleTooltipSpans` | Yes |
| A string and a style | Pie section titles, `HorizontalLineLabel`, `VerticalLineLabel` | `goleChartText` with `goleChartTextStyle` | No: one font for the whole label |

## Axis titles

```dart
titlesData: FlTitlesData(
  leftTitles: AxisTitles(sideTitles: goleSideTitles(interval: 50, reservedSize: 40)),
  bottomTitles: AxisTitles(
    sideTitles: goleSideTitles(interval: 1, label: (value, meta) => 'Day ${value.toInt() + 1}'),
  ),
),
```

`goleSideTitles` returns a `SideTitles`. Each title is a `Gole` widget, so screen readers get the decimal value.

| Argument | Meaning |
| --- | --- |
| `decimals`, `minPairs`, `build`, `style` | As for the `Gole` widget |
| `label` | Writes the title text yourself; every number in it is shown in Gole |
| `showTitles`, `reservedSize` (default 32), `interval`, `minIncluded`, `maxIncluded` | Passed to `SideTitles` |
| `space`, `angle` | Passed to `SideTitleWidget` |

## Tooltips

```dart
// Line chart: the y value of each touched spot, in the colour of its series.
LineTouchTooltipData(getTooltipItems: goleLineTooltipItems(context: context, decimals: 2));

// Bar chart: the value of the touched rod.
BarTouchTooltipData(getTooltipItem: goleBarTooltipItems(context: context, suffix: ' kg'));

// Your own text for each spot.
goleLineTooltipItems(value: (spot) => 'Day ${spot.x.toInt()}: ${spot.y}');
```

`goleLineTooltipItem(value)` and `goleBarTooltipItem(value)` build a single item, for your own callback. `goleTooltipSpans(value)` gives the child spans alone, for `ScatterTooltipItem`, `RadarChartTitle` or any other place that takes `children`:

```dart
ScatterTooltipItem('', children: goleTooltipSpans(spot.y, context: context));
```

All of them take `decimals`, `minPairs`, `build`, `prefix` and `suffix`. Tooltips are painted on the chart canvas, so they are not read by screen readers; this is the same for every `fl_chart` tooltip.

## Pie charts

```dart
PieChartSectionData(
  value: 40,
  showTitle: false,
  badgeWidget: const GolePieBadge(value: 40, suffix: '%'),
  badgePositionPercentageOffset: 1.1,
);
```

`GolePieBadge` takes `value`, `decimals`, `minPairs`, `build`, `prefix`, `suffix`, `style`, `backgroundColor`, `borderColor`, `borderWidth`, `borderRadius` and `padding`.

## Labels painted from a string

A pie section title and a line label take one string and one style. Convert the value with `goleChartText` and give the label the style from `goleChartTextStyle`:

```dart
PieChartSectionData(
  value: 40,
  title: goleChartText(40),
  titleStyle: goleChartTextStyle(style: const TextStyle(color: Colors.white, fontSize: 16)),
);

HorizontalLine(
  y: 120,
  label: HorizontalLineLabel(
    show: true,
    labelResolver: (line) => goleChartText(line.y),
    style: goleChartTextStyle(),
  ),
);
```

The whole label is set in the Gole font, so keep it to the number. A sign or a decimal point falls back to the app font. Words do not belong in such a label; use a badge or a tooltip for those.

## Legend

`fl_chart` draws no legend. `GoleLegend` is a small one with every number in Gole:

```dart
const GoleLegend(
  items: [
    GoleLegendItem(color: Colors.indigo, label: '2025', value: 1280),
    GoleLegendItem(color: Colors.teal, label: '2026', value: 1415),
  ],
);
```

It takes `direction`, `spacing`, `runSpacing`, `indicatorSize`, `indicatorShape`, `decimals`, `minPairs`, `build`, `style` and `valueStyle`.

## The font build and `GoleTheme`

Every helper takes a `build` argument. Without it, the build comes from the `GoleTheme` above the chart, and without a theme it is the Ligature build.

The widgets (`goleSideTitles`, `GolePieBadge`, `GoleLegend`) find the theme by themselves. The functions that return data (`goleLineTooltipItems`, `goleBarTooltipItems`, `goleTooltipSpans`, `goleChartText`, `goleChartTextStyle`) cannot, so pass them `context` when you use a `GoleTheme`.

**Do not apply `letterSpacing` to digits in the Ligature build.** It stops the font from joining digit pairs into symbols. The helpers set it to 0 for you; use `build: GoleBuild.pua` if you need letter spacing.

## API

| Name | What it is |
| --- | --- |
| `goleSideTitles({...})` | A `SideTitles` with Gole axis titles |
| `goleLineTooltipItems({...})` | The `getTooltipItems` callback of a line chart |
| `goleBarTooltipItems({...})` | The `getTooltipItem` callback of a bar chart |
| `goleLineTooltipItem(value)`, `goleBarTooltipItem(value)` | One tooltip item, for your own callback |
| `goleTooltipSpans(value)` | The child spans alone, for any slot that takes `children` |
| `GolePieBadge` | A badge widget for a pie section |
| `goleChartText(value)` | The Gole string, for a slot that takes only a string |
| `goleChartTextStyle({style})` | The style that goes with that string |
| `GoleLegend`, `GoleLegendItem` | A legend with its numbers in Gole |

## Example

The [example app](https://github.com/gole-number-system/gole-flutter/tree/main/packages/flutter_gole_charts/example) has a line chart and a bar chart, next to every widget of `flutter_gole`. To run it:

```sh
cd example
flutter create --empty --platforms=web,android .
flutter run -d chrome
```

## Licence

The code in this package is open source under the [MIT licence](LICENSE), copyright 2026 eSetu Solutions Pvt Ltd.

The MIT licence covers this code only. The GoleStandard fonts are a separate package, `gole_number_system_fonts`, under their own licence, the [Gole Number System Community Licence](https://www.esetu.in/gole-number-system/licence). Installing this package grants no commercial rights to the fonts and no patent licence. Write to [legal@esetu.in](mailto:legal@esetu.in) about commercial use.
