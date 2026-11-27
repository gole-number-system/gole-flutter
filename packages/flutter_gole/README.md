# flutter_gole

Flutter widgets that show numbers in the **Gole Number System** (base 100: one symbol for each pair of decimal digits).

```dart
import 'package:flutter_gole/flutter_gole.dart';

const Gole(value: 12747.2, decimals: 2);                  // [01][27][47].[20]
const GoleText('Invoice 505-2347, due 1/5/2026');         // every number in Gole
const GoleTime();                                         // a live clock
```

Only the digits are drawn in the Gole font. Signs, decimal points, separators, units and words stay in your app's font. Screen readers are given the ordinary decimal text.

> **Licence:** this code is open source under MIT. The GoleStandard fonts that draw the symbols are a separate package under their own licence; installing this package grants no commercial rights to them. See [Licence](#licence).

## Install

```sh
flutter pub add flutter_gole
```

This also installs [`gole_core`](https://pub.dev/packages/gole_core) (the text conversion, exported from this package too) and [`gole_number_system_fonts`](https://pub.dev/packages/gole_number_system_fonts) (the fonts). There is nothing to add to your `pubspec.yaml` for the fonts.

## Widgets

### `Gole`: one number

```dart
const Gole(value: 123);                        // [01][23]
const Gole(value: 12.5);                       // [12].[50]
const Gole(value: 12747.2, decimals: 2);
const Gole(value: 7, minPairs: 2);             // [00][07]
Gole(value: BigInt.parse('1863486135148634156'));
const Gole(value: '1863486135148634156', style: TextStyle(fontSize: 24));
```

`value` is an `int`, a `double`, a `BigInt` or a `String`. Pass long numbers as a `String` or a `BigInt`: a `double` holds about 15 digits, and on the web an `int` loses precision above 2^53.

| Argument | Meaning |
| --- | --- |
| `value` | The number |
| `decimals` | Fixed number of fraction digits, rounded half away from zero |
| `minPairs` | Minimum number of symbols in the whole part |
| `build` | `GoleBuild.ligature` or `GoleBuild.pua`. Default: from the `GoleTheme`. |
| `style`, `textAlign` | As for `Text` |
| `semanticsLabel` | Replaces the decimal text given to screen readers |

### `GoleText`: text that contains numbers

```dart
const GoleText('Gate 7 opens at 9:05');             // Gate [07] opens at [09]:[05]
const GoleText('Total 1,234.5 kg', grouping: ',');  // Total [12][34].[50] kg
const GoleText('Version 1.5.2026', decimalSeparator: '');
```

Every run of digits is padded on its own. `grouping` names a thousands separator to remove, and `decimalSeparator` the character that starts a fraction (`''` for none). It also takes `minPairs`, `build`, `style`, `textAlign`, `maxLines`, `overflow`, `softWrap` and `semanticsLabel`.

### `GoleSymbol`: one symbol

```dart
const GoleSymbol(35);
```

The value must be from 0 to 99.

### `GolePairs`: a number taken apart

```dart
const GolePairs(value: 123);
```

One box for each symbol, with the two decimal digits underneath. A box that holds a padding zero is drawn differently and its zero is dimmed, so in `123` the box `01` is marked. Good for teaching and for onboarding screens. `showDigits: false` hides the digits; `style` takes a `GolePairsStyle`.

### `GoleDate` and `GoleTime`

```dart
GoleDate(value: DateTime(2026, 11, 20));                             // [20]/[11]/[20][26]
GoleDate(value: invoice.due, format: 'DD.MM.YY');
const GoleTime();                                                    // live clock, [12]:[05]:[09]
const GoleTime(format: 'HH:mm', interval: Duration(minutes: 1));     // live, every minute
GoleTime(value: order.createdAt, format: 'hh:mm A');                 // a fixed time
```

`format` uses the tokens `YYYY` `YY` `MM` `DD` `HH` (00–23) `hh` (01–12) `mm` `ss` `A` (AM/PM); text in `[brackets]` is copied as it is. `utc: true` reads the value in UTC.

`GoleTime` without a `value` is a live clock. It runs on a `Timer` that is cancelled when the widget leaves the tree. `now` replaces the source of the time, for another time zone or for tests.

### `GoleTextField`: input with a live preview

```dart
GoleTextField(
  decoration: const InputDecoration(labelText: 'Amount'),
  onChanged: (value) => setState(() => amount = value),   // '123.5'
);
```

People type ordinary decimal digits and see the Gole number under the field as they type. The field itself is not set in the Gole font, because a half-typed number has an odd number of digits and would show a misleading symbol.

It takes `controller` or `initialValue`, `allowDecimal` (default `true`), `allowNegative` (default `false`), `decimals`, `minPairs`, `build`, `decoration`, `style`, `previewStyle`, `focusNode`, `enabled` and `autofocus`.

For your own text field, use the formatter on its own:

```dart
TextField(inputFormatters: [GoleInputFormatter(allowNegative: true)]);
```

## Your own text: `goleTextSpan`

All the widgets are built on `goleTextSpan`. Use it to put a Gole number inside other rich text:

```dart
Text.rich(
  TextSpan(
    children: [
      const TextSpan(text: 'Balance: '),
      goleTextSpan(12747.2, options: const GoleOptions(decimals: 2)),
    ],
  ),
);
```

`goleDigitStyle(build)` gives the bare `TextStyle` with the font family, if you set digits yourself.

## Theme

`GoleTheme` sets defaults for the widgets below it. An argument on a widget overrides the theme.

```dart
GoleTheme(
  data: const GoleThemeData(
    build: GoleBuild.pua,
    grouping: ',',
    pairsStyle: GolePairsStyle(spacing: 8),
  ),
  child: const MyApp(),
);
```

| Field | Default | Meaning |
| --- | --- | --- |
| `build` | `GoleBuild.ligature` | Font build |
| `grouping` | `''` | Thousands separator to remove in `GoleText` |
| `decimalSeparator` | `'.'` | Character that starts a fraction in `GoleText` |
| `pairsStyle` | from the app's `Theme` | Styling of `GolePairs` |

`GoleTheme.of(context)` returns the data in force, or the defaults when there is no `GoleTheme`.

## Letter spacing and the two font builds

The font comes in two builds.

- **Ligature** (default): the text stays ordinary digits, `'0123'`, and the font joins each pair into one symbol.
- **PUA**: each symbol is one Private Use Area character.

**Do not apply `letterSpacing` to digits in the Ligature build.** Letter spacing stops the pairs from joining, and you would see plain digits. The widgets and `goleTextSpan` protect you from this: they set the letter spacing of the digits to 0 in the Ligature build, whatever your style says. If you want space between symbols, use the PUA build:

```dart
const Gole(value: 2026, build: GoleBuild.pua, style: TextStyle(letterSpacing: 4));
```

## Accessibility

Each widget is wrapped in `Semantics(label: ...)` with the ordinary decimal text, and the glyph text is excluded from semantics. A screen reader says "123", not "0123" or a private-use character. In a span from `goleTextSpan`, each number carries the same text as its `semanticsLabel`.

## API

| Name | What it is |
| --- | --- |
| `Gole` | One number |
| `GoleText` | Text that contains numbers |
| `GoleSymbol` | One symbol, for a value from 0 to 99 |
| `GolePairs` | A number taken apart: one box for each symbol |
| `GoleDate`, `GoleTime` | A date, and a time or a live clock |
| `GoleTextField` | A number field with a live Gole preview |
| `GoleInputFormatter` | Keeps any text field to a decimal number |
| `goleTextSpan(value, {style, options})` | A `TextSpan` with the digits in the Gole font |
| `goleDigitStyle([build])` | The `TextStyle` that selects the Gole font |
| `GoleTheme`, `GoleThemeData` | Defaults for the widgets in a subtree |
| `GolePairsStyle` | Styling of `GolePairs` |

Everything in [`gole_core`](https://pub.dev/packages/gole_core) is exported too: `toGole`, `goleSegments`, `GoleOptions`, `GoleBuild` and the rest.

## Example

[`example/main.dart`](example/main.dart) is the smallest app. The [example app of the workspace](https://github.com/gole-number-system/gole-flutter/tree/main/packages/flutter_gole_charts/example) shows every widget, a shipping label, an invoice, a departure board and charts.

## Licence

The code in this package is open source under the [MIT licence](LICENSE), copyright 2026 eSetu Solutions Pvt Ltd.

The MIT licence covers this code only. The GoleStandard fonts are a separate package, `gole_number_system_fonts`, under their own licence, the [Gole Number System Community Licence](https://www.esetu.in/gole-number-system/licence). Installing this package grants no commercial rights to the fonts and no patent licence. Write to [legal@esetu.in](mailto:legal@esetu.in) about commercial use.
