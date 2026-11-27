import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gole/flutter_gole.dart';
import 'package:flutter_gole_charts/flutter_gole_charts.dart';
import 'package:flutter_test/flutter_test.dart';

const ligatureFamily = 'packages/gole_number_system_fonts/GoleStandard';
const puaFamily = 'packages/gole_number_system_fonts/GoleStandardPUA';

Widget app(Widget child, {GoleThemeData? theme}) => MaterialApp(
  home: Scaffold(
    body: Center(
      child: SizedBox(
        width: 400,
        height: 300,
        child: theme == null ? child : GoleTheme(data: theme, child: child),
      ),
    ),
  ),
);

/// The leaf spans of [root], with the style each one ends up with.
List<(String, TextStyle)> leaves(InlineSpan root) {
  final out = <(String, TextStyle)>[];
  void visit(InlineSpan span, TextStyle inherited) {
    if (span is! TextSpan) return;
    final style = inherited.merge(span.style);
    if (span.text != null && span.text!.isNotEmpty) out.add((span.text!, style));
    for (final child in span.children ?? const <InlineSpan>[]) {
      visit(child, style);
    }
  }

  visit(root, const TextStyle());
  return out;
}

List<(String, TextStyle)> spansOf(WidgetTester tester, Finder finder) =>
    leaves(tester.widget<RichText>(find.descendant(of: finder, matching: find.byType(RichText)).first).text);

/// The text of every Gole axis title on screen.
Set<String> titles(WidgetTester tester) => {
  for (final element in find.byType(SideTitleWidget).evaluate())
    spansOf(tester, find.byWidget(element.widget)).map((span) => span.$1).join(),
};

/// The glyph text of tooltip spans, without the semantics labels.
String plain(List<TextSpan>? spans) => leaves(TextSpan(children: spans)).map((span) => span.$1).join();

const noTitles = AxisTitles();

void main() {
  group('line chart', () {
    LineChart chart({SideTitles? left, SideTitles? bottom}) => LineChart(
      LineChartData(
        minX: 0,
        maxX: 4,
        minY: 0,
        maxY: 150,
        lineBarsData: [
          LineChartBarData(
            color: Colors.indigo,
            spots: const [FlSpot(0, 20), FlSpot(1, 75), FlSpot(2, 50), FlSpot(3, 125), FlSpot(4, 150)],
          ),
        ],
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: left ?? goleSideTitles(interval: 50, reservedSize: 40)),
          bottomTitles: AxisTitles(sideTitles: bottom ?? goleSideTitles(interval: 1)),
          topTitles: noTitles,
          rightTitles: noTitles,
        ),
      ),
      duration: Duration.zero,
    );

    testWidgets('axis titles are padded Gole numbers in the Gole font', (tester) async {
      await tester.pumpWidget(app(chart()));
      expect(find.byType(Gole), findsWidgets);
      expect(titles(tester), containsAll(['00', '50', '0100', '0150', '01', '04']));
      for (final element in find.byType(Gole).evaluate()) {
        for (final (_, style) in spansOf(tester, find.byWidget(element.widget))) {
          expect(style.fontFamily, ligatureFamily);
          expect(style.letterSpacing, 0);
        }
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('axis titles give the decimal value to screen readers', (tester) async {
      await tester.pumpWidget(app(chart()));
      expect(find.bySemanticsLabel('100'), findsOneWidget);
      expect(find.bySemanticsLabel('150'), findsOneWidget);
    });

    testWidgets('decimals, a label callback and the theme build apply', (tester) async {
      await tester.pumpWidget(
        app(
          chart(
            left: goleSideTitles(interval: 50, reservedSize: 48, decimals: 1),
            bottom: goleSideTitles(interval: 1, label: (value, meta) => 'D${value.toInt() + 1}'),
          ),
          theme: const GoleThemeData(build: GoleBuild.pua),
        ),
      );
      final all = titles(tester);
      expect(all, containsAll([toGolePua('100.0'), 'D${toGolePua(5)}']));
      final label = spansOf(tester, find.byType(GoleText).first);
      expect(label.first.$1, 'D');
      expect(label.first.$2.fontFamily, isNot(puaFamily));
      expect(label.last.$2.fontFamily, puaFamily);
    });

    testWidgets('an explicit build overrides the theme', (tester) async {
      await tester.pumpWidget(
        app(
          chart(left: goleSideTitles(interval: 50, reservedSize: 40, build: GoleBuild.ligature)),
          theme: const GoleThemeData(build: GoleBuild.pua),
        ),
      );
      expect(titles(tester), containsAll(['0100', toGolePua(4)]));
    });
  });

  group('bar chart', () {
    testWidgets('pumps with Gole titles and a Gole tooltip', (tester) async {
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => BarChart(
              BarChartData(
                maxY: 200,
                barGroups: [
                  for (final (x, y) in const [(0, 120.0), (1, 80.0), (2, 175.5)])
                    BarChartGroupData(
                      x: x,
                      barRods: [BarChartRodData(toY: y, color: Colors.teal)],
                      showingTooltipIndicators: const [0],
                    ),
                ],
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: goleBarTooltipItems(context: context, decimals: 2, suffix: ' kg'),
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(sideTitles: goleSideTitles(interval: 100, reservedSize: 40)),
                  bottomTitles: AxisTitles(sideTitles: goleSideTitles(minPairs: 2)),
                  topTitles: noTitles,
                  rightTitles: noTitles,
                ),
              ),
              duration: Duration.zero,
            ),
          ),
        ),
      );
      expect(titles(tester), containsAll(['0100', '0200', '0000', '0002']));
      expect(tester.takeException(), isNull);
    });
  });

  group('tooltips', () {
    test('goleTooltipSpans sets only the digits in the Gole font', () {
      final spans = leaves(
        TextSpan(
          children: goleTooltipSpans(1234.5, decimals: 2, prefix: 'Rs ', suffix: ' net'),
        ),
      );
      expect(spans.map((span) => span.$1), ['Rs ', '1234', '.', '50', ' net']);
      expect(spans.map((span) => span.$2.fontFamily), [null, ligatureFamily, null, ligatureFamily, null]);
    });

    test('binary noise in a double is removed', () {
      expect(leaves(TextSpan(children: goleTooltipSpans(0.1 + 0.2))).map((span) => span.$1).join(), '00.30');
      expect(goleChartText(0.1 + 0.2), '00.30');
    });

    test('line tooltip items take the y value and the colour of the series', () {
      final bar = LineChartBarData(color: Colors.indigo, spots: const [FlSpot(1, 75)]);
      final items = goleLineTooltipItems()([LineBarSpot(bar, 0, bar.spots.first)]);
      expect(items, hasLength(1));
      expect(items.single!.text, '');
      expect(items.single!.textStyle.color, Colors.indigo);
      expect(plain(items.single!.children), '75');
      expect(leaves(items.single!.children!.single).single.$2.fontFamily, ligatureFamily);
    });

    test('line tooltip items accept a value callback, a style and a build', () {
      final bar = LineChartBarData(spots: const [FlSpot(3, 125)]);
      final items = goleLineTooltipItems(
        build: GoleBuild.pua,
        style: const TextStyle(color: Colors.red),
        value: (spot) => 'Day ${spot.x.toInt()}: ${spot.y.toInt()}',
      )([LineBarSpot(bar, 0, bar.spots.first)]);
      expect(items.single!.textStyle.color, Colors.red);
      expect(plain(items.single!.children), 'Day ${toGolePua(3)}: ${toGolePua(125)}');
    });

    test('bar tooltip items take the rod value', () {
      final rod = BarChartRodData(toY: 175.5, color: Colors.teal);
      final item = goleBarTooltipItems(decimals: 2)(BarChartGroupData(x: 0, barRods: [rod]), 0, rod, 0)!;
      expect(item.textStyle.color, Colors.teal);
      expect(plain(item.children), '0175.50');
    });

    testWidgets('the build comes from the theme above the context', (tester) async {
      late BuildContext context;
      await tester.pumpWidget(
        app(
          Builder(
            builder: (inner) {
              context = inner;
              return const SizedBox();
            },
          ),
          theme: const GoleThemeData(build: GoleBuild.pua),
        ),
      );
      expect(plain(goleLineTooltipItem(7, context: context).children), toGolePua(7));
      expect(plain(goleLineTooltipItem(7, context: context, build: GoleBuild.ligature).children), '07');
      expect(goleChartText(123, context: context), toGolePua(123));
      expect(goleChartTextStyle(context: context).fontFamily, puaFamily);
    });
  });

  group('goleChartText and goleChartTextStyle', () {
    test('give the Gole string and the font of the build', () {
      expect(goleChartText(123), '0123');
      expect(goleChartText(12.5, decimals: 2), '12.50');
      expect(goleChartText(7, minPairs: 2), '0007');
      expect(goleChartText(7, build: GoleBuild.pua), toGolePua(7));
      expect(goleChartTextStyle().fontFamily, ligatureFamily);
      expect(goleChartTextStyle(build: GoleBuild.pua).fontFamily, puaFamily);
    });

    test('keep the given style, but not its letter spacing in the Ligature build', () {
      const base = TextStyle(fontSize: 18, color: Colors.white, letterSpacing: 3);
      final ligature = goleChartTextStyle(style: base);
      expect(ligature.fontSize, 18);
      expect(ligature.color, Colors.white);
      expect(ligature.letterSpacing, 0);
      expect(goleChartTextStyle(style: base, build: GoleBuild.pua).letterSpacing, 3);
    });

    testWidgets('work as a pie section title, with a badge', (tester) async {
      await tester.pumpWidget(
        app(
          PieChart(
            PieChartData(
              sections: [
                for (final value in const [40.0, 35.0, 25.0])
                  PieChartSectionData(
                    value: value,
                    title: goleChartText(value),
                    titleStyle: goleChartTextStyle(style: const TextStyle(color: Colors.white)),
                    badgeWidget: GolePieBadge(value: value, suffix: '%'),
                    badgePositionPercentageOffset: 1.1,
                  ),
              ],
            ),
            duration: Duration.zero,
          ),
        ),
      );
      expect(find.byType(GolePieBadge), findsNWidgets(3));
      expect(spansOf(tester, find.byType(GolePieBadge).first).map((span) => span.$1).join(), '40%');
      expect(tester.takeException(), isNull);
    });
  });

  group('GolePieBadge', () {
    testWidgets('sets the digits in Gole and the suffix in the app font', (tester) async {
      await tester.pumpWidget(app(const GolePieBadge(value: 7.5, decimals: 2, prefix: '~', suffix: '%')));
      final spans = spansOf(tester, find.byType(GolePieBadge));
      expect(spans.map((span) => span.$1), ['~', '07', '.', '50', '%']);
      expect(spans.map((span) => span.$2.fontFamily == ligatureFamily), [false, true, false, true, false]);
      expect(find.bySemanticsLabel('~7.50%'), findsOneWidget);
    });

    testWidgets('takes the build from the theme unless one is given', (tester) async {
      await tester.pumpWidget(
        app(
          const Column(
            children: [
              GolePieBadge(key: Key('theme'), value: 35),
              GolePieBadge(key: Key('own'), value: 35, build: GoleBuild.ligature),
            ],
          ),
          theme: const GoleThemeData(build: GoleBuild.pua),
        ),
      );
      expect(spansOf(tester, find.byKey(const Key('theme'))).single.$1, toGolePua(35));
      expect(spansOf(tester, find.byKey(const Key('own'))).single.$1, '35');
    });
  });

  group('GoleLegend', () {
    testWidgets('shows labels and values in Gole', (tester) async {
      await tester.pumpWidget(
        app(
          const GoleLegend(
            decimals: 1,
            items: [
              GoleLegendItem(color: Colors.indigo, label: 'Year 2025', value: 1280),
              GoleLegendItem(color: Colors.teal, label: 'Other'),
            ],
          ),
        ),
      );
      final label = spansOf(tester, find.byType(GoleText).first);
      expect(label.map((span) => span.$1), ['Year ', '2025']);
      expect(label.map((span) => span.$2.fontFamily == ligatureFamily), [false, true]);
      expect(spansOf(tester, find.byType(Gole)).map((span) => span.$1).join(), '1280.00');
      expect(find.byType(Gole), findsOneWidget);
      expect(find.bySemanticsLabel('Year 2025'), findsOneWidget);
      expect(find.bySemanticsLabel('1280.0'), findsOneWidget);
    });

    testWidgets('takes the build from the theme', (tester) async {
      await tester.pumpWidget(
        app(
          const GoleLegend(
            direction: Axis.vertical,
            items: [GoleLegendItem(color: Colors.indigo, label: 'A', value: 7)],
          ),
          theme: const GoleThemeData(build: GoleBuild.pua),
        ),
      );
      final value = spansOf(tester, find.byType(Gole)).single;
      expect(value.$1, toGolePua(7));
      expect(value.$2.fontFamily, puaFamily);
    });
  });
}
