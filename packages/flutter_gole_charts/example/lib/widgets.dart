import 'package:flutter/material.dart';
import 'package:flutter_gole/flutter_gole.dart';
import 'package:flutter_gole_charts/flutter_gole_charts.dart';

import 'main.dart';

/// Every widget of `flutter_gole` and `flutter_gole_charts`, with the code that makes it.
class WidgetsPage extends StatelessWidget {
  /// Creates the page.
  const WidgetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final large = Theme.of(context).textTheme.headlineSmall;
    return ExamplePage(
      children: [
        _Demo('Gole', 'Gole(value: 12747.2, decimals: 2)', Gole(value: 12747.2, decimals: 2, style: large)),
        _Demo('Gole with minPairs', 'Gole(value: 7, minPairs: 2)', Gole(value: 7, minPairs: 2, style: large)),
        _Demo(
          'GoleText',
          "GoleText('Invoice 505-2347, due 1/5/2026 at 9:05')",
          GoleText('Invoice 505-2347, due 1/5/2026 at 9:05', style: large),
        ),
        _Demo(
          'GoleText with grouping',
          "GoleText('Total 1,234.5 kg', grouping: ',')",
          GoleText('Total 1,234.5 kg', grouping: ',', style: large),
        ),
        _Demo(
          'GoleSymbol',
          'GoleSymbol(n) for n from 0 to 99',
          Wrap(spacing: 10, runSpacing: 6, children: [for (var n = 0; n < 100; n++) GoleSymbol(n, style: large)]),
        ),
        _Demo(
          'GoleDate',
          "GoleDate(value: DateTime(2026, 11, 20), format: 'DD.MM.YYYY')",
          GoleDate(value: DateTime(2026, 11, 20), format: 'DD.MM.YYYY', style: large),
        ),
        _Demo('GoleTime', 'GoleTime()  // a live clock', GoleTime(style: large)),
        _Demo(
          'GoleTime with a fixed value',
          "GoleTime(value: DateTime(2026, 11, 20, 9, 5), format: 'hh:mm A')",
          GoleTime(value: DateTime(2026, 11, 20, 9, 5), format: 'hh:mm A', style: large),
        ),
        const _Demo('GolePairs', 'GolePairs(value: 123.5)', GolePairs(value: 123.5)),
        const _Demo(
          'GoleTextField',
          "GoleTextField(initialValue: '2026')",
          GoleTextField(
            initialValue: '2026',
            decoration: InputDecoration(labelText: 'Amount', border: OutlineInputBorder()),
          ),
        ),
        _Demo(
          'goleTextSpan',
          "Text.rich(TextSpan(children: [TextSpan(text: 'Balance: '), goleTextSpan(-4.5)]))",
          Text.rich(
            TextSpan(
              style: large,
              children: [
                const TextSpan(text: 'Balance: '),
                goleTextSpan(-4.5),
              ],
            ),
          ),
        ),
        _Demo(
          'GoleTheme',
          'GoleTheme(data: GoleThemeData(build: GoleBuild.pua), child: Gole(value: 2026))',
          GoleTheme(
            data: const GoleThemeData(build: GoleBuild.pua),
            child: Gole(value: 2026, style: large),
          ),
        ),
        const _Demo(
          'GolePieBadge',
          "GolePieBadge(value: 40, suffix: '%')",
          Align(
            alignment: Alignment.centerLeft,
            child: GolePieBadge(value: 40, suffix: '%'),
          ),
        ),
        const _Demo(
          'GoleLegend',
          "GoleLegend(items: [GoleLegendItem(color: Colors.indigo, label: '2025', value: 1280), ...])",
          GoleLegend(
            items: [
              GoleLegendItem(color: Colors.indigo, label: '2025', value: 1280),
              GoleLegendItem(color: Colors.teal, label: '2026', value: 1415),
            ],
          ),
        ),
      ],
    );
  }
}

class _Demo extends StatelessWidget {
  const _Demo(this.title, this.code, this.child);

  final String title;
  final String code;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            child,
            Text(
              code,
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
