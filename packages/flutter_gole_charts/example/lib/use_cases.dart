import 'package:flutter/material.dart';
import 'package:flutter_gole/flutter_gole.dart';

import 'main.dart';

/// A shipping label with a 19-digit tracking number.
class ShippingLabelPage extends StatelessWidget {
  /// Creates the page.
  const ShippingLabelPage({super.key});

  // Too long for a double, so it is kept as a string.
  static const _tracking = '1863486135148634156';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final small = theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    Widget field(String label, Widget value) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: small),
        value,
      ],
    );

    return ExamplePage(
      maxWidth: 440,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: theme.colorScheme.onSurface, width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    Text('EXPRESS', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                    GoleDate(value: DateTime(2026, 11, 27), style: theme.textTheme.titleMedium),
                  ],
                ),
                const Divider(height: 1),
                field(
                  'To',
                  GoleText(
                    'Asha Rao\n42 Lake View Road, Flat 304\nHyderabad 500081',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                field('From', const GoleText('eSetu Solutions, Plot 17, Pune 411045')),
                const Divider(height: 1),
                field(
                  'Tracking number',
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Gole(value: _tracking, style: theme.textTheme.displaySmall),
                  ),
                ),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    field('Weight', GoleText('2.5 kg', style: theme.textTheme.titleMedium)),
                    field('Parcel', GoleText('1 of 3', style: theme.textTheme.titleMedium)),
                    field('Route', GoleText('HYD-07', style: theme.textTheme.titleMedium)),
                  ],
                ),
              ],
            ),
          ),
        ),
        Text(
          'The tracking number has ${_tracking.length} decimal digits: $_tracking. '
          'In Gole it is ${goleCount(_tracking)} symbols, so it can be printed larger in the same width.',
          style: theme.textTheme.bodyMedium,
        ),
      ],
    );
  }
}

/// An invoice table with two decimals in every amount.
class InvoicePage extends StatelessWidget {
  /// Creates the page.
  const InvoicePage({super.key});

  // Description, quantity and unit price in paise, so that the sums are exact.
  static const _lines = <(String, int, int)>[
    ('Thermal label roll', 12, 18950),
    ('Barcode scanner', 2, 425000),
    ('Packing tape', 30, 4575),
    ('Delivery', 1, 25000),
  ];

  /// An amount in paise as a decimal string: `1234550` → `'12345.50'`.
  static String _rupees(int paise) => '${paise ~/ 100}.${(paise % 100).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bold = theme.textTheme.titleMedium;
    final subtotal = _lines.fold(0, (sum, line) => sum + line.$2 * line.$3);
    final tax = (subtotal * 18 / 100).round();

    Widget amount(int paise, {TextStyle? style}) => Gole(value: _rupees(paise), decimals: 2, style: style);
    Widget total(String label, int paise, {TextStyle? style}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: 24,
        children: [
          GoleText(label, style: style),
          SizedBox(
            width: 120,
            child: Align(
              alignment: Alignment.centerRight,
              child: amount(paise, style: style),
            ),
          ),
        ],
      ),
    );

    return ExamplePage(
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 8,
          children: [
            GoleText('Invoice 5055-002347', style: theme.textTheme.headlineSmall),
            GoleDate(value: DateTime(2026, 11, 27), style: bold),
          ],
        ),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Item')),
                      DataColumn(label: Text('Qty'), numeric: true),
                      DataColumn(label: Text('Price'), numeric: true),
                      DataColumn(label: Text('Amount'), numeric: true),
                    ],
                    rows: [
                      for (final (name, quantity, price) in _lines)
                        DataRow(
                          cells: [
                            DataCell(Text(name)),
                            DataCell(Gole(value: quantity)),
                            DataCell(amount(price)),
                            DataCell(amount(quantity * price)),
                          ],
                        ),
                    ],
                  ),
                ),
                const Divider(),
                total('Subtotal', subtotal),
                total('GST 18%', tax),
                total('Total ₹', subtotal + tax, style: bold),
              ],
            ),
          ),
        ),
        Text(
          'Every amount is shown with decimals: 2, so the columns line up: the whole part is padded on the left '
          'and the fraction always has one symbol.',
          style: theme.textTheme.bodyMedium,
        ),
      ],
    );
  }
}

/// A departure board with a live clock.
class DepartureBoardPage extends StatelessWidget {
  /// Creates the page.
  const DepartureBoardPage({super.key});

  // Time, train number, destination, platform and minutes late.
  static const _departures = <(String, String, String, int, int)>[
    ('06:15', '12627', 'New Delhi', 1, 0),
    ('07:40', '17032', 'Mumbai CSMT', 4, 10),
    ('09:05', '12759', 'Chennai Central', 2, 0),
    ('11:30', '20833', 'Visakhapatnam', 7, 0),
    ('14:55', '12723', 'New Delhi', 10, 25),
    ('18:20', '12603', 'Chennai Central', 3, 0),
  ];

  @override
  Widget build(BuildContext context) {
    const amber = Color(0xFFFFC107);
    const board = TextStyle(color: amber, fontSize: 20, height: 1.3);
    final header = board.copyWith(fontSize: 12, color: Colors.white70);

    Widget row(Widget time, Widget train, Widget destination, Widget platform, Widget status) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 64, child: time),
          SizedBox(width: 72, child: train),
          Expanded(child: destination),
          SizedBox(width: 40, child: platform),
          SizedBox(width: 96, child: status),
        ],
      ),
    );

    return ExamplePage(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(color: const Color(0xFF101418), borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    Text(
                      'DEPARTURES',
                      style: board.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    // No value, so this is a live clock that updates every second.
                    GoleTime(style: board.copyWith(fontSize: 28, color: Colors.white)),
                  ],
                ),
                const SizedBox(height: 12),
                row(
                  Text('TIME', style: header),
                  Text('TRAIN', style: header),
                  Text('TO', style: header),
                  Text('PF', style: header),
                  Text('STATUS', style: header),
                ),
                const Divider(color: Colors.white24, height: 1),
                for (final (time, train, destination, platform, late) in _departures)
                  row(
                    GoleText(time, style: board),
                    GoleText(train, style: board),
                    Text(destination, style: board, overflow: TextOverflow.ellipsis),
                    Gole(value: platform, style: board),
                    late == 0
                        ? Text('On time', style: board.copyWith(fontSize: 14, color: Colors.lightGreenAccent))
                        : GoleText('Late $late min', style: board.copyWith(fontSize: 14, color: Colors.redAccent)),
                  ),
              ],
            ),
          ),
        ),
        Text(
          'A time is three symbols, a five-digit train number is three, and a platform is one, '
          'so each row needs less width and can be read from further away.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
