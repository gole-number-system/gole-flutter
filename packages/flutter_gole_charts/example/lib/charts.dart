import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gole_charts/flutter_gole_charts.dart';

import 'main.dart';

/// A line chart and a bar chart with Gole axis titles, tooltips and legends.
class ChartsPage extends StatelessWidget {
  /// Creates the page.
  const ChartsPage({super.key});

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
  static const _orders2025 = <double>[820, 932, 901, 1134, 1290, 1280];
  static const _orders2026 = <double>[960, 1010, 1175, 1260, 1338, 1415];
  static const _revenue = <double>[42.5, 51.25, 48, 63.75, 70.5, 77.25];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final axisStyle = theme.textTheme.labelMedium;
    final grid = FlGridData(
      drawVerticalLine: false,
      getDrawingHorizontalLine: (_) => FlLine(color: colors.outlineVariant, strokeWidth: 1),
    );
    const hidden = AxisTitles();
    // The month names stay in the app's font; a label with digits would be shown in Gole.
    final months = AxisTitles(
      sideTitles: goleSideTitles(interval: 1, style: axisStyle, label: (value, meta) => _months[value.toInt()]),
    );

    LineChartBarData line(List<double> values, Color color) => LineChartBarData(
      spots: [for (final (i, y) in values.indexed) FlSpot(i.toDouble(), y)],
      color: color,
      barWidth: 2,
      dotData: const FlDotData(show: false),
    );

    return ExamplePage(
      children: [
        Text('Orders per month', style: theme.textTheme.titleLarge),
        GoleLegend(
          items: [
            GoleLegendItem(color: colors.primary, label: '2025, total', value: _orders2025.reduce((a, b) => a + b)),
            GoleLegendItem(color: colors.tertiary, label: '2026, total', value: _orders2026.reduce((a, b) => a + b)),
          ],
        ),
        SizedBox(
          height: 260,
          child: LineChart(
            LineChartData(
              minY: 600,
              maxY: 1600,
              lineBarsData: [line(_orders2025, colors.primary), line(_orders2026, colors.tertiary)],
              gridData: grid,
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: hidden,
                rightTitles: hidden,
                leftTitles: AxisTitles(sideTitles: goleSideTitles(interval: 200, reservedSize: 40, style: axisStyle)),
                bottomTitles: months,
              ),
              lineTouchData: LineTouchData(
                // The tooltip helpers return data, so they need the context to find the GoleTheme.
                touchTooltipData: LineTouchTooltipData(getTooltipItems: goleLineTooltipItems(context: context)),
              ),
            ),
          ),
        ),
        Text('Revenue per month, ₹ lakh', style: theme.textTheme.titleLarge),
        SizedBox(
          height: 260,
          child: BarChart(
            BarChartData(
              maxY: 80,
              barGroups: [
                for (final (i, y) in _revenue.indexed)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: y,
                        color: colors.primary,
                        width: 22,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ],
                  ),
              ],
              gridData: grid,
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: hidden,
                rightTitles: hidden,
                leftTitles: AxisTitles(sideTitles: goleSideTitles(interval: 20, reservedSize: 40, style: axisStyle)),
                bottomTitles: months,
              ),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: goleBarTooltipItems(context: context, decimals: 2, prefix: '₹ ', suffix: ' lakh'),
                ),
              ),
            ),
          ),
        ),
        Text(
          'Touch a point or a bar for its value. Axis titles, tooltips and the legend are all in Gole.',
          style: theme.textTheme.bodyMedium,
        ),
      ],
    );
  }
}
