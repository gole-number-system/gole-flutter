# gole_core

Write numbers, dates and mixed text in the **Gole Number System** (base 100: one symbol for each pair of decimal digits).

This package is pure Dart. It turns values into strings and has no dependency on Flutter or on the fonts, so it also runs on a server or in a command-line tool.

```dart
import 'package:gole_core/gole_core.dart';

toGole(123);          // '0123'        shows [01][23]
toGole(12.5);         // '12.50'       shows [12].[50]
toGole(-4.5);         // '-04.50'
toGole('20/11/2026'); // '20/11/2026'  shows [20]/[11]/[20][26]
```

> **Licence:** this code is open source under MIT. The GoleStandard fonts that draw the symbols are a separate package under their own licence; installing this package grants no commercial rights to them. See [Licence](#licence).

## Install

```sh
dart pub add gole_core
```

To show the result as Gole symbols in a Flutter app, use the widgets in `flutter_gole`, or set the digits yourself in the font from `gole_number_system_fonts`.

## How Gole is written

One Gole symbol stands for two decimal digits, `00` to `99`. To get whole pairs:

- the whole part is padded with a `0` on the **left**: `123` → `01 23`
- the fraction is padded with a `0` on the **right**: `12.5` → `12 . 50`

Signs, decimal points, separators and units are not Gole symbols. They stay as they are and belong in your app's own font.

## Which font build

The GoleStandard font comes in two builds, and `GoleOptions.build` chooses the text for each.

| Build | Text for `123` | When to use |
| --- | --- | --- |
| `GoleBuild.ligature` (default) | `'0123'` | The font joins each pair of digits into one symbol. The text stays ordinary digits, so copying and searching work. |
| `GoleBuild.pua` | `''` | One Private Use Area character per symbol (U+E441 for `00` to U+E4A4 for `99`). For places where ligatures are not applied. |

## Values

`toGole` and the other functions take an `Object` that must be an `int`, a `double`, a `BigInt` or a `String`. Anything else throws an `ArgumentError`.

```dart
toGole(7);                                 // '07'
toGole(BigInt.parse('1863486135148634156')); // '01863486135148634156'
toGole('1,00,000');                        // '100000'   proper thousands separators are removed
toGole(1e21);                              // '1000000000000000000000'
toGole('1.5e-7');                          // '00.00000015'
```

**Long numbers:** pass a `String` or a `BigInt`. A `double` holds about 15 significant digits, and on the web an `int` is a JavaScript number that loses precision above 2^53.

A string that is not a single number is treated as mixed text. Every run of digits in it is padded on its own:

```dart
toGole('Bill 505-2347');    // 'Bill 0505-2347'
toGole('9:5');              // '09:05'
toGole('192.168.1.1');      // '0192.0168.01.01'
toGole('1, 2 and 3.5%');    // '01, 02 and 03.50%'
```

## Options

```dart
toGole(12747.2, const GoleOptions(decimals: 2));                 // '012747.20'
toGole(1.005, const GoleOptions(decimals: 2));                   // '01.01'
toGole(7, const GoleOptions(minPairs: 2));                       // '0007'
toGole('Total 1,234.5 kg', const GoleOptions(grouping: ','));    // 'Total 1234.50 kg'
toGole('3,5 kg', const GoleOptions(decimalSeparator: ','));      // '03,50 kg'
toGole('1.5.2026', const GoleOptions(decimalSeparator: ''));     // '01.05.2026'
```

| Option | Default | Meaning |
| --- | --- | --- |
| `decimals` | none | Fixed number of fraction digits. Applies to a single number, not to mixed text. |
| `minPairs` | `1` | Minimum number of symbols in the whole part |
| `build` | `GoleBuild.ligature` | Font build the text is for |
| `grouping` | `''` | Thousands separator to remove from numbers in mixed text |
| `decimalSeparator` | `'.'` | Character that starts a fraction in mixed text. `''` treats every run of digits as a whole number. |

Rounding is done on the digits of the string, never through a `double`, and ties round away from zero. So `1.005` becomes `1.01`, and a number with 40 digits keeps all of them.

## Segments

`goleSegments` is the function the others are built on. Use it when the digits and the text around them need different fonts:

```dart
for (final segment in goleSegments('-4.5 °C')) {
  switch (segment) {
    case GoleNumberSegment():
      // segment.integer and segment.fraction go in the Gole font,
      // segment.separator in the app's font.
    case GoleTextSegment():
      // segment.text goes in the app's font.
  }
}
```

A `GoleNumberSegment` has `text`, `value` (the ordinary decimal text, `'4.5'`), `integer`, `separator`, `fraction`, `pairs`, `integerPairs`, `padLeft` and `padRight`.

## API

| Function | What it does |
| --- | --- |
| `toGole(value, [options])` | The value written in Gole |
| `toGolePua(value, [options])` | The same for the PUA build |
| `goleSegments(value, [options])` | Numbers and the text around them, as a list of segments |
| `golePairs(value, [options])` | The digit pairs: `golePairs(123)` → `['01', '23']` |
| `goleCount(value, [options])` | How many symbols the value takes |
| `goleLabel(value, [options])` | The ordinary decimal text, for a semantics label |
| `goleSymbol(n, [build])` | The one symbol for a value from 0 to 99 |
| `goleFormatter([options])` | A function with fixed options, for chart ticks and table columns |
| `fromGole(text)` | One Gole number, in either build, read back as a `double` (`double.nan` if it is not one number) |
| `fromGolePua(text)` | PUA characters back to padded digits |
| `parseDecimal(value)` | Sign, integer digits and fraction digits of a number, or `null` |
| `roundDecimal(parts, decimals)` | Exact rounding on the digits |
| `formatDecimal(parts)` | The parts joined into a decimal string |
| `formatDatePattern(date, pattern, {utc})` | A date as text |

## Dates and times

`formatDatePattern` fills a pattern from a `DateTime`. Tokens: `YYYY` `YY` `MM` `DD` `HH` (00–23) `hh` (01–12) `mm` `ss` `A` (AM/PM). Text in `[brackets]` is copied as it is.

```dart
final text = formatDatePattern(DateTime(2026, 11, 20, 9, 5), 'DD.MM.YYYY hh:mm A'); // '20.11.2026 09:05 AM'
toGole(text, const GoleOptions(decimalSeparator: ''));
```

Pass `decimalSeparator: ''` for dates, so that `20.11` is not read as a decimal number.

## Same results as the JavaScript package

This package follows `@gole-number-system/gole-core` for npm. Both are tested against the same set of several hundred inputs and expected outputs, kept in [`test_vectors/gole_vectors.json`](https://github.com/gole-number-system/gole-flutter/blob/main/test_vectors/gole_vectors.json).

## Example

[`example/gole_core_example.dart`](example/gole_core_example.dart) prints a few conversions:

```sh
dart run example/gole_core_example.dart
```

## Licence

The code in this package is open source under the [MIT licence](LICENSE), copyright 2026 eSetu Solutions Pvt Ltd.

The MIT licence covers this code only. The GoleStandard fonts are a separate package, `gole_number_system_fonts`, under their own licence, the [Gole Number System Community Licence](https://www.esetu.in/gole-number-system/licence). Installing this package grants no commercial rights to the fonts and no patent licence. Write to [legal@esetu.in](mailto:legal@esetu.in) about commercial use.
