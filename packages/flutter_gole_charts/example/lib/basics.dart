import 'package:flutter/material.dart';
import 'package:flutter_gole/flutter_gole.dart';

import 'main.dart';

/// Type a number and see it in Gole, with its pairs.
class BasicsPage extends StatefulWidget {
  /// Creates the page.
  const BasicsPage({super.key});

  @override
  State<BasicsPage> createState() => _BasicsPageState();
}

class _BasicsPageState extends State<BasicsPage> {
  static const _samples = ['123', '12.5', '2026', '12747.20', '1863486135148634156'];

  final _controller = TextEditingController(text: '123');

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = _controller.text;
    final isNumber = parseDecimal(text) != null && text.contains(RegExp(r'\d'));
    final digits = text.replaceAll(RegExp(r'\D'), '').length;

    return ExamplePage(
      children: [
        Text(
          'Gole is base 100. Each symbol stands for a pair of decimal digits, so a number takes half as many symbols.',
          style: theme.textTheme.bodyLarge,
        ),
        GoleTextField(
          controller: _controller,
          previewStyle: theme.textTheme.displaySmall,
          decoration: const InputDecoration(labelText: 'A number', border: OutlineInputBorder()),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final sample in _samples) ActionChip(label: Text(sample), onPressed: () => _controller.text = sample),
          ],
        ),
        if (isNumber) ...[
          Text('Pairs', style: theme.textTheme.titleMedium),
          GolePairs(value: text),
          Text(
            '$digits decimal digits, ${goleCount(text)} Gole symbols. '
            'A shaded box holds a zero that was added to complete a pair.',
            style: theme.textTheme.bodyMedium,
          ),
          Text('The string that is drawn', style: theme.textTheme.titleMedium),
          SelectableText(
            'toGole("$text") = "${toGole(text)}"\n'
            'toGolePua("$text") = ${toGolePua(text).runes.map((r) => 'U+${r.toRadixString(16).toUpperCase()}').join(' ')}',
            style: const TextStyle(fontFamily: 'monospace'),
          ),
        ],
      ],
    );
  }
}
