/// Text conversion for the Gole Number System (base 100: one symbol for each
/// pair of decimal digits).
///
/// This library only produces strings. To show them as Gole symbols, set the
/// digits in the GoleStandard font from the `gole_number_system_fonts`
/// package, or use the widgets in `flutter_gole`.
///
/// ```dart
/// toGole(123);          // '0123'   shows [01][23]
/// toGole(12.5);         // '12.50'  shows [12].[50]
/// toGolePua(7);         // '' one character per symbol
/// toGole('20/11/2026'); // '20/11/2026'
/// ```
library;

export 'src/date.dart';
export 'src/decimal.dart';
export 'src/gole.dart' hide numberSegment;
