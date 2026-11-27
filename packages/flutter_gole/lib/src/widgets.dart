import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:gole_core/gole_core.dart';

import 'span.dart';
import 'theme.dart';

/// Text in Gole with one semantics label; the glyphs themselves are hidden
/// from screen readers. Shared by the widgets in this package.
class _GoleRichText extends StatelessWidget {
  const _GoleRichText({
    required this.value,
    required this.options,
    this.label,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  });

  final Object value;
  final GoleOptions options;
  final String? label;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label ?? goleLabel(value, options),
    child: ExcludeSemantics(
      child: Text.rich(
        goleTextSpan(value, style: style, options: options),
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
        softWrap: softWrap,
      ),
    ),
  );
}

/// One number in Gole.
///
/// ```dart
/// const Gole(value: 123);                    // [01][23]
/// const Gole(value: 12747.2, decimals: 2);   // [01][27][47].[20]
/// const Gole(value: 7, minPairs: 2);         // [00][07]
/// Gole(value: BigInt.parse('1863486135148634156'));
/// ```
///
/// [value] is an `int`, a `double`, a `BigInt` or a `String`. Pass long
/// numbers as a `String` or a `BigInt`. Only the digits are drawn in the Gole
/// font; the sign and the decimal point use [style] and the app's font.
///
/// Screen readers get the ordinary decimal text ("12747.20"), or
/// [semanticsLabel] when given.
///
/// In the Ligature build a `letterSpacing` in [style] is not applied to the
/// digits, because it would stop the pairs from joining into symbols. Use
/// `build: GoleBuild.pua` if you need letter spacing.
class Gole extends StatelessWidget {
  /// Shows [value] in Gole.
  const Gole({
    super.key,
    required this.value,
    this.decimals,
    this.minPairs,
    GoleBuild? build,
    this.style,
    this.textAlign,
    this.semanticsLabel,
  }) : goleBuild = build;

  /// The number: an `int`, a `double`, a `BigInt` or a `String`.
  final Object value;

  /// Fixed number of fraction digits, rounded half away from zero.
  final int? decimals;

  /// Minimum number of symbols in the whole part.
  final int? minPairs;

  /// Font build, set with the `build` argument. Default: the build of the [GoleTheme].
  final GoleBuild? goleBuild;

  /// Text style. The Gole font family is added to the digits for you.
  final TextStyle? style;

  /// How the text is aligned.
  final TextAlign? textAlign;

  /// Replaces the decimal text that screen readers are given.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => _GoleRichText(
    value: value,
    options: GoleTheme.of(context).options(decimals: decimals, minPairs: minPairs, build: goleBuild),
    label: semanticsLabel,
    style: style,
    textAlign: textAlign,
    maxLines: 1,
    softWrap: false,
  );
}

/// Text that contains numbers. Every run of digits is shown in Gole and
/// padded on its own; the rest of the text is left as it is.
///
/// ```dart
/// const GoleText('Invoice 505-2347, due 1/5/2026 at 9:05');
/// const GoleText('Total 1,234.5 kg', grouping: ',');
/// const GoleText('Version 1.5.2026', decimalSeparator: '');
/// ```
///
/// Screen readers get the text with the numbers as they were written.
class GoleText extends StatelessWidget {
  /// Shows [data] with its numbers in Gole.
  const GoleText(
    this.data, {
    super.key,
    this.minPairs,
    GoleBuild? build,
    this.grouping,
    this.decimalSeparator,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
  }) : goleBuild = build;

  /// The text.
  final String data;

  /// Minimum number of symbols in the whole part of each number.
  final int? minPairs;

  /// Font build, set with the `build` argument. Default: the build of the [GoleTheme].
  final GoleBuild? goleBuild;

  /// Thousands separator to remove, for example `','`. Default: from the [GoleTheme].
  final String? grouping;

  /// Character that starts a fraction; `''` for none. Default: from the [GoleTheme].
  final String? decimalSeparator;

  /// Text style. The Gole font family is added to the digits for you.
  final TextStyle? style;

  /// How the text is aligned.
  final TextAlign? textAlign;

  /// Maximum number of lines.
  final int? maxLines;

  /// What happens to text that does not fit.
  final TextOverflow? overflow;

  /// Whether the text may break at soft line breaks.
  final bool? softWrap;

  /// Replaces the text that screen readers are given.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => _GoleRichText(
    value: data,
    options: GoleTheme.of(
      context,
    ).options(minPairs: minPairs, build: goleBuild, grouping: grouping, decimalSeparator: decimalSeparator),
    label: semanticsLabel,
    style: style,
    textAlign: textAlign,
    maxLines: maxLines,
    overflow: overflow,
    softWrap: softWrap,
  );
}

/// A single Gole symbol, for symbol tables, legends and teaching material:
/// `const GoleSymbol(35)`.
///
/// [value] must be from 0 to 99. Screen readers get the number.
class GoleSymbol extends StatelessWidget {
  /// Shows the symbol for [value], which must be from 0 to 99.
  const GoleSymbol(this.value, {super.key, GoleBuild? build, this.style})
    : goleBuild = build,
      assert(value >= 0 && value <= 99, 'A Gole symbol stands for an integer from 0 to 99');

  /// An integer from 0 to 99.
  final int value;

  /// Font build, set with the `build` argument. Default: the build of the [GoleTheme].
  final GoleBuild? goleBuild;

  /// Text style. The Gole font family is added for you.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final build = goleBuild ?? GoleTheme.of(context).build;
    return Semantics(
      label: '$value',
      child: ExcludeSemantics(
        child: Text(goleSymbol(value, build), style: (style ?? const TextStyle()).merge(goleDigitStyle(build))),
      ),
    );
  }
}

/// A date in Gole. Day, month and each half of the year are one symbol each:
/// `GoleDate(value: DateTime(2026, 11, 20))` shows `[20]/[11]/[20][26]`.
///
/// [format] is a pattern for `formatDatePattern`, with the tokens `YYYY` `YY`
/// `MM` `DD` `HH` `hh` `mm` `ss` `A` and literal text in `[brackets]`.
/// Screen readers get the date as ordinary text.
class GoleDate extends StatelessWidget {
  /// Shows [value] in Gole.
  const GoleDate({
    super.key,
    required this.value,
    this.format = 'DD/MM/YYYY',
    this.utc = false,
    GoleBuild? build,
    this.style,
    this.textAlign,
  }) : goleBuild = build;

  /// The date.
  final DateTime value;

  /// Pattern of tokens.
  final String format;

  /// Read the date in UTC instead of local time.
  final bool utc;

  /// Font build, set with the `build` argument. Default: the build of the [GoleTheme].
  final GoleBuild? goleBuild;

  /// Text style. The Gole font family is added to the digits for you.
  final TextStyle? style;

  /// How the text is aligned.
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => _GoleRichText(
    value: formatDatePattern(value, format, utc: utc),
    // Without a decimal separator, so that 20.11 in a dotted date is two numbers.
    options: GoleTheme.of(context).options(build: goleBuild, grouping: '', decimalSeparator: ''),
    style: style,
    textAlign: textAlign,
  );
}

/// A time of day in Gole: hours, minutes and seconds are one symbol each.
///
/// With no [value] it is a live clock. The clock is driven by a [Timer] that
/// fires every [interval] and is cancelled when the widget leaves the tree.
///
/// ```dart
/// const GoleTime();                                      // live, [12]:[05]:[09]
/// const GoleTime(format: 'HH:mm', interval: Duration(minutes: 1));
/// GoleTime(value: order.createdAt, format: 'hh:mm A');   // fixed
/// ```
class GoleTime extends StatefulWidget {
  /// Shows [value], or the current time when [value] is `null`.
  const GoleTime({
    super.key,
    this.value,
    this.format = 'HH:mm:ss',
    this.utc = false,
    this.interval = const Duration(seconds: 1),
    this.now = DateTime.now,
    GoleBuild? build,
    this.style,
    this.textAlign,
  }) : goleBuild = build;

  /// A fixed time to show. Leave out for a live clock.
  final DateTime? value;

  /// Pattern of tokens, as for [GoleDate].
  final String format;

  /// Read the time in UTC instead of local time.
  final bool utc;

  /// How often a live clock updates.
  final Duration interval;

  /// Where a live clock reads the time from. Replace it to show the time of
  /// another place, or in tests.
  final DateTime Function() now;

  /// Font build, set with the `build` argument. Default: the build of the [GoleTheme].
  final GoleBuild? goleBuild;

  /// Text style. The Gole font family is added to the digits for you.
  final TextStyle? style;

  /// How the text is aligned.
  final TextAlign? textAlign;

  @override
  State<GoleTime> createState() => _GoleTimeState();
}

class _GoleTimeState extends State<GoleTime> {
  Timer? _timer;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(GoleTime oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.value == null) != (oldWidget.value == null) || widget.interval != oldWidget.interval) _start();
  }

  void _start() {
    _timer?.cancel();
    _timer = null;
    if (widget.value != null) return;
    _now = widget.now();
    _timer = Timer.periodic(widget.interval, (_) => setState(() => _now = widget.now()));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _GoleRichText(
    value: formatDatePattern(widget.value ?? _now, widget.format, utc: widget.utc),
    options: GoleTheme.of(context).options(build: widget.goleBuild, grouping: '', decimalSeparator: ''),
    style: widget.style,
    textAlign: widget.textAlign,
    maxLines: 1,
    softWrap: false,
  );
}
