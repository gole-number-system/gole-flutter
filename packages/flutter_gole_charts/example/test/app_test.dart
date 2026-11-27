import 'package:flutter/material.dart';
import 'package:flutter_gole_charts_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final size in const [Size(390, 800), Size(1200, 900)]) {
    testWidgets('every tab lays out at ${size.width.toInt()} px', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const GoleExampleApp());
      for (final tab in ['Basics', 'Widgets', 'Label', 'Invoice', 'Departures', 'Charts']) {
        await tester.ensureVisible(find.widgetWithText(Tab, tab));
        await tester.tap(find.widgetWithText(Tab, tab));
        // Not pumpAndSettle: the live clocks never settle.
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull, reason: tab);
      }

      await tester.tap(find.text('PUA'));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });
  }
}
