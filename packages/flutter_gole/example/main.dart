import 'package:flutter/material.dart';
import 'package:flutter_gole/flutter_gole.dart';

void main() => runApp(const ExampleApp());

/// The smallest app that shows numbers in Gole.
class ExampleApp extends StatelessWidget {
  /// Creates the app.
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      appBar: AppBar(title: const Text('flutter_gole')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // One number. Only the digits are set in the Gole font.
          const Gole(value: 12747.2, decimals: 2, style: TextStyle(fontSize: 40)),
          const SizedBox(height: 16),
          // Text with numbers in it. Each run of digits is padded on its own.
          const GoleText('Invoice 505-2347, due 1/5/2026 at 9:05'),
          const SizedBox(height: 16),
          GoleDate(value: DateTime(2026, 11, 20)),
          // A live clock.
          const GoleTime(),
          const SizedBox(height: 16),
          // One box for each symbol, with its two decimal digits.
          const GolePairs(value: 123.5),
          const SizedBox(height: 16),
          // A number field with a Gole preview under it.
          const GoleTextField(decoration: InputDecoration(labelText: 'Amount')),
        ],
      ),
    ),
  );
}
