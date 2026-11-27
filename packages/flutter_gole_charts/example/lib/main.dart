import 'package:flutter/material.dart';
import 'package:flutter_gole/flutter_gole.dart';

import 'basics.dart';
import 'charts.dart';
import 'use_cases.dart';
import 'widgets.dart';

void main() => runApp(const GoleExampleApp());

/// The example app: one tab for each part of the packages.
class GoleExampleApp extends StatefulWidget {
  /// Creates the app.
  const GoleExampleApp({super.key});

  @override
  State<GoleExampleApp> createState() => _GoleExampleAppState();
}

class _GoleExampleAppState extends State<GoleExampleApp> {
  GoleBuild _build = GoleBuild.ligature;

  static const _tabs = <(String, IconData, Widget)>[
    ('Basics', Icons.pin_outlined, BasicsPage()),
    ('Widgets', Icons.widgets_outlined, WidgetsPage()),
    ('Label', Icons.local_shipping_outlined, ShippingLabelPage()),
    ('Invoice', Icons.receipt_long_outlined, InvoicePage()),
    ('Departures', Icons.departure_board_outlined, DepartureBoardPage()),
    ('Charts', Icons.show_chart, ChartsPage()),
  ];

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Gole Number System',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.indigo),
    darkTheme: ThemeData(colorSchemeSeed: Colors.indigo, brightness: Brightness.dark),
    // Every Gole widget below takes its font build from this theme.
    builder: (context, child) => GoleTheme(
      data: GoleThemeData(build: _build),
      child: child!,
    ),
    home: DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Gole Number System'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: SegmentedButton<GoleBuild>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: GoleBuild.ligature, label: Text('Ligature')),
                  ButtonSegment(value: GoleBuild.pua, label: Text('PUA')),
                ],
                selected: {_build},
                onSelectionChanged: (selection) => setState(() => _build = selection.first),
              ),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [for (final (label, icon, _) in _tabs) Tab(text: label, icon: Icon(icon))],
          ),
        ),
        body: TabBarView(children: [for (final (_, _, page) in _tabs) page]),
      ),
    ),
  );
}

/// A scrolling page with a readable maximum width, used by every tab.
class ExamplePage extends StatelessWidget {
  /// Lays out [children] in a column.
  const ExamplePage({super.key, required this.children, this.maxWidth = 720});

  /// The content.
  final List<Widget> children;

  /// The widest the content gets.
  final double maxWidth;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 16, children: children),
      ),
    ),
  );
}
