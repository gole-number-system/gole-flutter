/// Flutter widgets for the Gole Number System (base 100: one symbol for each
/// pair of decimal digits).
///
/// ```dart
/// const Gole(value: 12747.2, decimals: 2);
/// const GoleText('Invoice 505-2347, due 1/5/2026');
/// const GoleTime(); // a live clock
/// ```
///
/// The symbols are drawn with the GoleStandard fonts from the
/// `gole_number_system_fonts` package, which has its own licence. Everything
/// in `gole_core` is exported from here too.
library;

export 'package:gole_core/gole_core.dart';

export 'src/pairs.dart';
export 'src/span.dart';
export 'src/text_field.dart';
export 'src/theme.dart';
export 'src/widgets.dart';
