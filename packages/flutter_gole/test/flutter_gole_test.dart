import 'package:flutter/material.dart';
import 'package:flutter_gole/flutter_gole.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gole_number_system_fonts/gole_number_system_fonts.dart';

const ligatureFamily = 'packages/$goleFontPackage/$goleFontFamily';
const puaFamily = 'packages/$goleFontPackage/$goleFontFamilyPua';

Widget app(Widget child, {GoleThemeData? theme}) => MaterialApp(
  home: Scaffold(
    body: Center(
      child: theme == null ? child : GoleTheme(data: theme, child: child),
    ),
  ),
);

/// The leaf spans of the text drawn inside [finder], with the style each one ends up with.
List<(String, TextStyle)> spansOf(WidgetTester tester, Finder finder) {
  final rich = tester.widget<RichText>(find.descendant(of: finder, matching: find.byType(RichText)).first);
  final out = <(String, TextStyle)>[];
  void visit(InlineSpan span, TextStyle inherited) {
    if (span is! TextSpan) return;
    final style = inherited.merge(span.style);
    if (span.text != null) out.add((span.text!, style));
    for (final child in span.children ?? const <InlineSpan>[]) {
      visit(child, style);
    }
  }

  visit(rich.text, const TextStyle());
  return out;
}

String textOf(WidgetTester tester, Finder finder) => spansOf(tester, finder).map((span) => span.$1).join();

bool isGole(TextStyle style) => style.fontFamily == ligatureFamily || style.fontFamily == puaFamily;

void main() {
  group('goleTextSpan', () {
    test('only the digits get the Gole font', () {
      final span = goleTextSpan('Total -12.5 kg', style: const TextStyle(fontFamily: 'Body', fontSize: 20));
      final children = span.children!.cast<TextSpan>();
      expect(children.map((child) => child.text), ['Total -', '12', '.', '50', ' kg']);
      expect(children.map((child) => child.style?.fontFamily), [null, ligatureFamily, null, ligatureFamily, null]);
      expect(span.style!.fontFamily, 'Body');
    });

    test('uses the family and package of the fonts package', () {
      final digits = goleTextSpan(7).children!.single.style!;
      expect(digits.fontFamily, 'packages/gole_number_system_fonts/GoleStandard');
      final pua = goleTextSpan(7, options: const GoleOptions(build: GoleBuild.pua)).children!.single as TextSpan;
      expect(pua.style!.fontFamily, 'packages/gole_number_system_fonts/GoleStandardPUA');
      expect(pua.text, '');
    });

    test('the Ligature build never has letter spacing on digits, the PUA build may', () {
      const spaced = TextStyle(letterSpacing: 4);
      final ligature = goleTextSpan('a 123', style: spaced).children!.cast<TextSpan>();
      expect(spaced.merge(ligature[0].style).letterSpacing, 4);
      expect(spaced.merge(ligature[1].style).letterSpacing, 0);
      final pua = goleTextSpan(
        123,
        style: spaced,
        options: const GoleOptions(build: GoleBuild.pua),
      ).children!;
      expect(spaced.merge(pua.single.style).letterSpacing, 4);
    });

    test('numbers carry their decimal text as the semantics label', () {
      final children = goleTextSpan(12.5).children!.cast<TextSpan>();
      expect(children.map((child) => child.semanticsLabel), ['12.5', '', '']);
      expect(goleTextSpan(123).children!.cast<TextSpan>().single.semanticsLabel, '123');
    });

    test('rejects values that are not numbers or strings', () {
      expect(() => goleTextSpan(true), throwsArgumentError);
    });
  });

  group('Gole', () {
    testWidgets('pads the whole part on the left and the fraction on the right', (tester) async {
      await tester.pumpWidget(app(const Gole(value: 123)));
      expect(textOf(tester, find.byType(Gole)), '0123');
      await tester.pumpWidget(app(const Gole(value: 12.5)));
      expect(textOf(tester, find.byType(Gole)), '12.50');
      await tester.pumpWidget(app(const Gole(value: 12747.2, decimals: 2)));
      expect(textOf(tester, find.byType(Gole)), '012747.20');
      await tester.pumpWidget(app(const Gole(value: 7, minPairs: 2)));
      expect(textOf(tester, find.byType(Gole)), '0007');
      await tester.pumpWidget(app(Gole(value: BigInt.parse('1863486135148634156'))));
      expect(textOf(tester, find.byType(Gole)), '01863486135148634156');
    });

    testWidgets('the sign and the decimal point stay in the app font', (tester) async {
      await tester.pumpWidget(app(const Gole(value: -4.5, style: TextStyle(fontFamily: 'Body'))));
      final spans = spansOf(tester, find.byType(Gole));
      expect(spans.map((span) => span.$1), ['-', '04', '.', '50']);
      expect(spans.map((span) => span.$2.fontFamily), ['Body', ligatureFamily, 'Body', ligatureFamily]);
    });

    testWidgets('screen readers get the decimal value, not the glyph text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(const Gole(value: 12747.2, decimals: 2)));
      expect(find.bySemanticsLabel('12747.20'), findsOneWidget);
      expect(find.bySemanticsLabel('012747.20'), findsNothing);
      expect(tester.getSemantics(find.byType(Gole)).label, '12747.20');

      await tester.pumpWidget(app(const Gole(value: 123, semanticsLabel: 'one hundred and twenty-three')));
      expect(tester.getSemantics(find.byType(Gole)).label, 'one hundred and twenty-three');
      handle.dispose();
    });

    testWidgets('the theme sets the build and the argument overrides it', (tester) async {
      const theme = GoleThemeData(build: GoleBuild.pua);
      await tester.pumpWidget(app(const Gole(value: 123), theme: theme));
      var spans = spansOf(tester, find.byType(Gole));
      expect(spans.single.$1, '');
      expect(spans.single.$2.fontFamily, puaFamily);

      await tester.pumpWidget(app(const Gole(value: 123, build: GoleBuild.ligature), theme: theme));
      spans = spansOf(tester, find.byType(Gole));
      expect(spans.single.$1, '0123');
      expect(spans.single.$2.fontFamily, ligatureFamily);
    });
  });

  group('GoleText', () {
    testWidgets('pads every number on its own and leaves the words alone', (tester) async {
      await tester.pumpWidget(app(const GoleText('Bill 505-2347, due 1/5/2026')));
      final spans = spansOf(tester, find.byType(GoleText));
      expect(spans.map((span) => span.$1).join(), 'Bill 0505-2347, due 01/05/2026');
      for (final (text, style) in spans) {
        expect(isGole(style), RegExp(r'^\d+$').hasMatch(text), reason: '"$text"');
      }
    });

    testWidgets('semantics label is the text as it was written', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(const GoleText('Gate 7 at 9:05')));
      expect(tester.getSemantics(find.byType(GoleText)).label, 'Gate 7 at 9:05');
      expect(find.bySemanticsLabel(RegExp('07')), findsNothing);
      handle.dispose();
    });

    testWidgets('separators come from the theme and the arguments override them', (tester) async {
      const theme = GoleThemeData(grouping: ',');
      await tester.pumpWidget(app(const GoleText('Total 1,234.5 kg'), theme: theme));
      expect(textOf(tester, find.byType(GoleText)), 'Total 1234.50 kg');

      await tester.pumpWidget(app(const GoleText('Total 1,234.5 kg', grouping: ''), theme: theme));
      expect(textOf(tester, find.byType(GoleText)), 'Total 01,0234.50 kg');

      await tester.pumpWidget(app(const GoleText('3,5 kg', decimalSeparator: ',')));
      expect(textOf(tester, find.byType(GoleText)), '03,50 kg');

      await tester.pumpWidget(app(const GoleText('v1.5'), theme: const GoleThemeData(decimalSeparator: '')));
      expect(textOf(tester, find.byType(GoleText)), 'v01.05');
    });
  });

  group('GoleSymbol', () {
    testWidgets('shows one symbol in the Gole font with the number as its label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(const GoleSymbol(7)));
      final spans = spansOf(tester, find.byType(GoleSymbol));
      expect(spans.single.$1, '07');
      expect(spans.single.$2.fontFamily, ligatureFamily);
      expect(tester.getSemantics(find.byType(GoleSymbol)).label, '7');

      await tester.pumpWidget(app(const GoleSymbol(99, build: GoleBuild.pua)));
      expect(textOf(tester, find.byType(GoleSymbol)), '');
      handle.dispose();
    });

    test('rejects values outside 0 to 99', () {
      expect(() => GoleSymbol(100), throwsAssertionError);
      expect(() => GoleSymbol(-1), throwsAssertionError);
    });
  });

  group('GolePairs', () {
    Decoration decorationOf(WidgetTester tester, int index) =>
        tester.widget<DecoratedBox>(find.byKey(ValueKey('gole-pair-$index'))).decoration;

    testWidgets('one box per pair, with the padded boxes marked', (tester) async {
      const plain = BoxDecoration(color: Color(0xFF00FF00));
      const padded = BoxDecoration(color: Color(0xFFFF0000));
      const style = GolePairsStyle(decoration: plain, padDecoration: padded);

      await tester.pumpWidget(app(const GolePairs(value: 123, style: style)));
      expect(find.byType(DecoratedBox).evaluate().where((e) => e.widget.key is ValueKey<String>), hasLength(2));
      expect(decorationOf(tester, 0), padded); // 01: the 0 is padding
      expect(decorationOf(tester, 1), plain);

      // 12.5 → [12] . [50]: the separator is item 1, the padded fraction box is item 2.
      await tester.pumpWidget(app(const GolePairs(value: 12.5, style: style)));
      expect(decorationOf(tester, 0), plain);
      expect(decorationOf(tester, 2), padded);
      expect(find.text('.'), findsOneWidget);

      // minPairs: 3 on 7 → [00][00][07], all three hold padding.
      await tester.pumpWidget(app(const GolePairs(value: 7, minPairs: 3, style: style)));
      expect([for (var i = 0; i < 3; i++) decorationOf(tester, i)], [padded, padded, padded]);

      await tester.pumpWidget(app(const GolePairs(value: 3512, style: style)));
      expect([decorationOf(tester, 0), decorationOf(tester, 1)], [plain, plain]);
    });

    testWidgets('shows the symbol in the Gole font and the digits in the app font', (tester) async {
      await tester.pumpWidget(app(const GolePairs(value: 123)));
      final first = find.byKey(const ValueKey('gole-pair-0'));
      final texts = tester.widgetList<RichText>(find.descendant(of: first, matching: find.byType(RichText))).toList();
      expect(texts, hasLength(2));
      expect(texts[0].text.toPlainText(), '01');
      expect(texts[0].text.style!.fontFamily, ligatureFamily);
      expect(texts[1].text.toPlainText(), '01');
      expect(isGole(texts[1].text.style!), isFalse);

      await tester.pumpWidget(app(const GolePairs(value: 123, showDigits: false)));
      expect(find.descendant(of: first, matching: find.byType(RichText)), findsOneWidget);
    });

    testWidgets('the padding zero is dimmed', (tester) async {
      const dim = TextStyle(color: Color(0xFF123456));
      await tester.pumpWidget(app(const GolePairs(value: 12.5, style: GolePairsStyle(padDigitsStyle: dim))));
      final box = find.byKey(const ValueKey('gole-pair-2'));
      final digits = tester.widgetList<RichText>(find.descendant(of: box, matching: find.byType(RichText))).last;
      final spans = <TextSpan>[];
      digits.text.visitChildren((span) {
        if (span is TextSpan && span.text != null) spans.add(span);
        return true;
      });
      expect(spans.map((span) => span.text), ['5', '0']);
      expect(spans[0].style, isNull);
      expect(spans[1].style!.color, const Color(0xFF123456));
    });

    testWidgets('styling comes from the theme and the argument overrides it', (tester) async {
      const fromTheme = BoxDecoration(color: Color(0xFF0000FF));
      const fromWidget = BoxDecoration(color: Color(0xFFFFFF00));
      const theme = GoleThemeData(pairsStyle: GolePairsStyle(decoration: fromTheme));
      await tester.pumpWidget(app(const GolePairs(value: 35), theme: theme));
      expect(decorationOf(tester, 0), fromTheme);
      await tester.pumpWidget(
        app(
          const GolePairs(value: 35, style: GolePairsStyle(decoration: fromWidget)),
          theme: theme,
        ),
      );
      expect(decorationOf(tester, 0), fromWidget);
    });

    testWidgets('has one semantics label with the decimal value', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(const GolePairs(value: 12.5)));
      expect(tester.getSemantics(find.byType(GolePairs)).label, '12.5');
      expect(find.bySemanticsLabel('50'), findsNothing);
      handle.dispose();
    });
  });

  group('GoleDate and GoleTime', () {
    testWidgets('a date is written pair by pair', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(GoleDate(value: DateTime(2026, 5, 1))));
      expect(textOf(tester, find.byType(GoleDate)), '01/05/2026');
      expect(tester.getSemantics(find.byType(GoleDate)).label, '01/05/2026');

      // A dotted date is not read as a decimal number, whatever the theme says.
      await tester.pumpWidget(
        app(
          GoleDate(value: DateTime(2026, 5, 1, 9, 5), format: 'DD.MM.YYYY hh:mm A'),
          theme: const GoleThemeData(decimalSeparator: '.', grouping: '.'),
        ),
      );
      final spans = spansOf(tester, find.byType(GoleDate));
      expect(spans.map((span) => span.$1), ['01', '.', '05', '.', '2026', ' ', '09', ':', '05', ' AM']);
      for (final (text, style) in spans) {
        expect(isGole(style), RegExp(r'^\d+$').hasMatch(text), reason: '"$text"');
      }
      handle.dispose();
    });

    testWidgets('a fixed time starts no timer', (tester) async {
      await tester.pumpWidget(app(GoleTime(value: DateTime(2026, 11, 20, 9, 5, 7))));
      expect(textOf(tester, find.byType(GoleTime)), '09:05:07');
      await tester.pump(const Duration(seconds: 5));
      expect(textOf(tester, find.byType(GoleTime)), '09:05:07');
    });

    testWidgets('a live clock ticks and its timer is cancelled on dispose', (tester) async {
      var now = DateTime(2026, 11, 20, 23, 59, 58);
      var reads = 0;
      DateTime clock() {
        reads++;
        return now;
      }

      await tester.pumpWidget(app(GoleTime(now: clock)));
      expect(textOf(tester, find.byType(GoleTime)), '23:59:58');

      now = now.add(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(textOf(tester, find.byType(GoleTime)), '23:59:59');

      now = now.add(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(textOf(tester, find.byType(GoleTime)), '00:00:00');

      // Remove the clock. No more reads of the time may happen after that.
      await tester.pumpWidget(app(const SizedBox()));
      final readsAtDispose = reads;
      await tester.pump(const Duration(seconds: 10));
      expect(reads, readsAtDispose);
      // testWidgets itself also fails if a Timer is still pending when the test ends.
    });

    testWidgets('a live clock follows a change of interval and of value', (tester) async {
      var now = DateTime(2026, 11, 20, 10, 0, 0);
      await tester.pumpWidget(app(GoleTime(now: () => now, format: 'HH:mm', interval: const Duration(minutes: 1))));
      now = DateTime(2026, 11, 20, 10, 1, 0);
      await tester.pump(const Duration(seconds: 30));
      expect(textOf(tester, find.byType(GoleTime)), '10:00');
      await tester.pump(const Duration(seconds: 30));
      expect(textOf(tester, find.byType(GoleTime)), '10:01');

      // Switching to a fixed value stops the timer.
      await tester.pumpWidget(app(GoleTime(now: () => now, value: DateTime(2026, 1, 1, 8, 30), format: 'HH:mm')));
      expect(textOf(tester, find.byType(GoleTime)), '08:30');
      await tester.pump(const Duration(minutes: 5));
      expect(textOf(tester, find.byType(GoleTime)), '08:30');
    });
  });

  group('GoleInputFormatter', () {
    TextEditingValue format(GoleInputFormatter formatter, String text, [int? cursor]) => formatter.formatEditUpdate(
      TextEditingValue.empty,
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: cursor ?? text.length),
      ),
    );

    test('keeps digits and one decimal point', () {
      final formatter = GoleInputFormatter();
      expect(format(formatter, '12a3').text, '123');
      expect(format(formatter, '1.2.3').text, '1.23');
      expect(format(formatter, '₹ 1,234.50').text, '1234.50');
      expect(format(formatter, '-5').text, '5');
      expect(format(formatter, '12.5').text, '12.5');
    });

    test('options', () {
      expect(format(GoleInputFormatter(allowDecimal: false), '12.5').text, '125');
      expect(format(GoleInputFormatter(allowNegative: true), '-4.5').text, '-4.5');
      expect(format(GoleInputFormatter(allowNegative: true), '−4-5').text, '-45');
    });

    test('keeps the cursor after the characters in front of it', () {
      final formatter = GoleInputFormatter();
      expect(format(formatter, '1a23', 2).selection.baseOffset, 1);
      expect(format(formatter, '1,234', 5).selection.baseOffset, 4);
      expect(format(formatter, '123', 1).selection.baseOffset, 1);
    });
  });

  group('GoleTextField', () {
    testWidgets('shows a live preview of what is typed', (tester) async {
      final changes = <String>[];
      await tester.pumpWidget(app(GoleTextField(onChanged: changes.add)));
      final preview = find.byType(Gole, skipOffstage: false);
      expect(tester.widget<Visibility>(find.byType(Visibility)).visible, isFalse);

      await tester.enterText(find.byType(TextField), '123');
      await tester.pump();
      expect(tester.widget<Visibility>(find.byType(Visibility)).visible, isTrue);
      expect(textOf(tester, preview), '0123');

      await tester.enterText(find.byType(TextField), '12x.5');
      await tester.pump();
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, '12.5');
      expect(textOf(tester, preview), '12.50');
      expect(changes, ['123', '12.5']);

      // The typed digits are not in the Gole font; only the preview is.
      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(isGole(field.style), isFalse);
    });

    testWidgets('works with a controller, an initial value and the theme', (tester) async {
      final controller = TextEditingController(text: '7');
      addTearDown(controller.dispose);
      await tester.pumpWidget(app(GoleTextField(controller: controller, minPairs: 2)));
      expect(textOf(tester, find.byType(Gole)), '0007');
      controller.text = '42';
      await tester.pump();
      expect(textOf(tester, find.byType(Gole)), '0042');

      await tester.pumpWidget(
        app(
          const GoleTextField(key: ValueKey('second'), initialValue: 'Rs 99.5', decimals: 2),
          theme: const GoleThemeData(build: GoleBuild.pua),
        ),
      );
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, '99.5');
      expect(textOf(tester, find.byType(Gole)), '.');
    });

    testWidgets('a lone decimal point shows no preview', (tester) async {
      await tester.pumpWidget(app(const GoleTextField()));
      await tester.enterText(find.byType(TextField), '.');
      await tester.pump();
      expect(tester.widget<Visibility>(find.byType(Visibility)).visible, isFalse);
    });
  });

  group('GoleTheme', () {
    testWidgets('of() returns the defaults without a theme and the nearest data with one', (tester) async {
      late GoleThemeData outside, inside;
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            outside = GoleTheme.of(context);
            return GoleTheme(
              data: const GoleThemeData(build: GoleBuild.pua, grouping: ','),
              child: Builder(
                builder: (context) {
                  inside = GoleTheme.of(context);
                  return const SizedBox();
                },
              ),
            );
          },
        ),
      );
      expect(outside, const GoleThemeData());
      expect(outside.build, GoleBuild.ligature);
      expect(inside.build, GoleBuild.pua);
      expect(inside.grouping, ',');
      expect(inside.copyWith(grouping: ''), const GoleThemeData(build: GoleBuild.pua));
    });

    testWidgets('widgets rebuild when the theme changes', (tester) async {
      await tester.pumpWidget(app(const Gole(value: 7), theme: const GoleThemeData()));
      expect(textOf(tester, find.byType(Gole)), '07');
      await tester.pumpWidget(app(const Gole(value: 7), theme: const GoleThemeData(build: GoleBuild.pua)));
      expect(textOf(tester, find.byType(Gole)), '');
    });
  });
}
