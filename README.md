<p align="center">
  <picture>
    <img src="docs/images/gole-number-system-lockup-flutter.svg" alt="Gole Number System for Flutter and Dart, a product of eSetu" width="530" />
  </picture>
</p>
<p align="center"><b>Dart and Flutter packages for showing numbers in the Gole Number System.</b><br/>
Gole is base 100: one symbol for each value from 0 to 99, so every symbol stands for a pair of decimal digits.</p>

<p align="center">
  <a href="https://github.com/gole-number-system/gole-flutter/releases"><img src="https://img.shields.io/github/v/release/gole-number-system/gole-flutter?include_prereleases&style=flat-square&label=release" alt="Release" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/code-MIT-blue" alt="Code licence: MIT" /></a>
  <a href="https://www.esetu.in/gole-number-system/licence"><img src="https://img.shields.io/badge/font-Gole%20Number%20System%20Community%20Licence%20v1.0-orange" alt="Font licence: Gole Number System Community Licence v1.0" /></a>
</p>

<p align="center">
  <a href="#packages">Packages</a> ·
  <a href="#quick-start">Quick start</a> ·
  <a href="#example-app">Example app</a> ·
  <a href="#develop">Develop</a> ·
  <a href="#licence">Licence</a>
</p>

A number written in Gole takes **half as many symbols** as the same number in decimal: `1863486135148634156` is 19 digits, and 10 Gole symbols. That helps wherever numbers compete for space, such as table columns, chart axes, shipping labels, invoices, dashboards and small screens. These packages do the conversion and the rendering for mobile, web and desktop apps built with Flutter, and for plain Dart code. Only the digits change; signs, separators, units and words stay in your own font, and screen readers still read the ordinary decimal number.

## Packages

| Package | What it is | Status |
| --- | --- | --- |
| [`gole_core`](packages/gole_core) | Pure Dart text conversion. No Flutter, no fonts. | Ready |
| [`flutter_gole`](packages/flutter_gole) | Flutter widgets | Ready |
| [`flutter_gole_charts`](packages/flutter_gole_charts) | Helpers for `fl_chart` | Ready |

The symbols themselves come from the GoleStandard fonts, which are a separate package, `gole_number_system_fonts`, in its own repository and under its own licence.

## Quick start

In a Flutter app:

```sh
flutter pub add flutter_gole
```

```dart
import 'package:flutter_gole/flutter_gole.dart';

const Gole(value: 12747.2, decimals: 2);              // [01][27][47].[20]
const GoleText('Invoice 505-2347, due 1/5/2026');     // every number in Gole
const GoleTime();                                     // a live clock
```

In plain Dart, where you only need the string:

```sh
dart pub add gole_core
```

```dart
import 'package:gole_core/gole_core.dart';

toGole(123);    // '0123'   shows [01][23]
toGole(12.5);   // '12.50'  shows [12].[50]
```

In an `fl_chart` chart:

```sh
flutter pub add flutter_gole_charts fl_chart
```

```dart
import 'package:flutter_gole_charts/flutter_gole_charts.dart';

AxisTitles(sideTitles: goleSideTitles(reservedSize: 40));
LineTouchTooltipData(getTooltipItems: goleLineTooltipItems(context: context));
```

### How a number is written

| Rule | Decimal | Written | Shown |
| --- | --- | --- | --- |
| The whole part is padded with a zero on the left | `123` | `0123` | `[01][23]` |
| The fraction is padded with a zero on the right | `12.5` | `12.50` | `[12].[50]` |
| Signs, separators and words are left alone | `-4.5 kg` | `-04.50 kg` | `-[04].[50] kg` |
| In text, every run of digits is padded on its own | `20/11/2026` | `20/11/2026` | `[20]/[11]/[20][26]` |

The fonts come in two builds. With the **Ligature** build (the default) the text holds the padded digits and the font joins each pair into a symbol; copy and paste gives ordinary digits. With the **PUA** build each pair is one private-use character (U+E441 to U+E4A4); use it where ligatures are not applied or where you need letter spacing. Choose with `build: GoleBuild.pua` or a `GoleTheme`.

## Example app

[`packages/flutter_gole_charts/example`](packages/flutter_gole_charts/example) is one app that uses all three packages:

| Tab | What it shows |
| --- | --- |
| Basics | Type a number and see it in Gole, with its pairs and the symbol count |
| Widgets | Every widget of `flutter_gole` and `flutter_gole_charts` |
| Label | A shipping label with a 19-digit tracking number |
| Invoice | An invoice table with two decimals |
| Departures | A departure board with a live clock |
| Charts | A line chart and a bar chart with Gole axis titles, tooltips and legend |

The platform folders are not kept in the repository. Create them once, then run:

```sh
flutter pub get
cd packages/flutter_gole_charts/example
flutter create --empty --platforms=web,android .
flutter run -d chrome
```

`gole_core` and `flutter_gole` each have a small example of their own in their `example/` folder.

## Develop

This repository is a [pub workspace](https://dart.dev/tools/pub/workspaces). Run the commands from the repository root:

```sh
flutter pub get
flutter analyze
dart test packages/gole_core
(cd packages/flutter_gole && flutter test)
(cd packages/flutter_gole_charts && flutter test)
(cd packages/flutter_gole_charts/example && flutter test)
```

The last line opens every tab of the example app at phone and desktop width.

`test_vectors/gole_vectors.json` holds the expected output for several hundred inputs. It is generated from the TypeScript package `@gole-number-system/gole-core`, which is the reference for behaviour, and every package here must agree with it.

### `pubspec_overrides.yaml`

`gole_number_system_fonts` is not on pub.dev yet. Until it is, `pubspec_overrides.yaml` points the workspace at a checkout of the fonts repository next to this one:

```
gole-number-system-fonts-flutter/
gole-flutter/
```

**Delete `pubspec_overrides.yaml` once `gole_number_system_fonts` is published.** It is the only place where the sibling path appears; the packages declare ordinary version ranges.

### Publishing

The packages depend on each other, so they are published in this order: `gole_number_system_fonts` (from its own repository), `gole_core`, `flutter_gole`, `flutter_gole_charts`. Check each one first, from its own folder:

```sh
flutter pub publish --dry-run
```

Until the packages before it are on pub.dev, the dry run reports the override in `pubspec_overrides.yaml` as a hint.

## Licence

The code in this repository is open source under the [MIT licence](LICENSE), copyright 2026 eSetu Solutions Pvt Ltd.

The GoleStandard fonts are a separate package under their own licence. Installing this code grants no commercial rights to the fonts and no patent licence. See the [font licence](https://www.esetu.in/gole-number-system/licence) or write to [legal@esetu.in](mailto:legal@esetu.in).
