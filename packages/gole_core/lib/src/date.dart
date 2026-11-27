final _token = RegExp(r'\[([^\]]*)\]|YYYY|YY|MM|DD|HH|hh|mm|ss|A');

String _two(int n) => n.toString().padLeft(2, '0');

/// Fill a pattern from a date.
///
/// Tokens: `YYYY` `YY` `MM` `DD` `HH` (00–23) `hh` (01–12) `mm` `ss` `A`
/// (AM/PM). Text inside `[...]` and everything else is copied as it is.
///
/// The date is read in local time, or in UTC when [utc] is true.
///
/// ```dart
/// formatDatePattern(DateTime(2026, 11, 20, 9, 5), 'DD/MM/YYYY HH:mm'); // '20/11/2026 09:05'
/// formatDatePattern(DateTime(2026, 11, 20, 9, 5), 'hh:mm A [on] DD.MM'); // '09:05 AM on 20.11'
/// ```
///
/// Pass the result to `toGole` with `decimalSeparator: ''`, so that a dotted
/// date such as `20.11.2026` is not read as a decimal number.
String formatDatePattern(DateTime date, String pattern, {bool utc = false}) {
  final d = utc ? date.toUtc() : date.toLocal();
  final tokens = <String, String>{
    'YYYY': d.year.toString().padLeft(4, '0'),
    'YY': _two(d.year % 100),
    'MM': _two(d.month),
    'DD': _two(d.day),
    'HH': _two(d.hour),
    'hh': _two(d.hour % 12 == 0 ? 12 : d.hour % 12),
    'mm': _two(d.minute),
    'ss': _two(d.second),
    'A': d.hour < 12 ? 'AM' : 'PM',
  };
  return pattern.replaceAllMapped(_token, (match) => match[1] ?? tokens[match[0]]!);
}
