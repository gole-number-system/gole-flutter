import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gole_core/gole_core.dart';

import 'widgets.dart';

final _notDigit = RegExp(r'\D');
final _notDigitOrDot = RegExp(r'[^\d.]');
final _leadingMinus = RegExp(r'^\s*[-−]');
final _hasDigit = RegExp(r'\d');

/// Keeps a text field to a plain decimal number: digits, at most one decimal
/// point when [allowDecimal] is true, and a leading `-` when [allowNegative]
/// is true. Everything else that is typed or pasted is dropped.
///
/// ```dart
/// TextField(inputFormatters: [GoleInputFormatter()]);
/// ```
class GoleInputFormatter extends TextInputFormatter {
  /// Creates a formatter.
  GoleInputFormatter({this.allowDecimal = true, this.allowNegative = false});

  /// Allow a decimal point.
  final bool allowDecimal;

  /// Allow a leading minus sign.
  final bool allowNegative;

  /// [raw] reduced to a decimal number: `clean('₹ 1,234.5.6')` → `'1234.56'`.
  String clean(String raw) {
    final sign = allowNegative && _leadingMinus.hasMatch(raw) ? '-' : '';
    var digits = raw.replaceAll(allowDecimal ? _notDigitOrDot : _notDigit, '');
    final dot = digits.indexOf('.');
    if (dot != -1) digits = digits.substring(0, dot + 1) + digits.substring(dot + 1).replaceAll('.', '');
    return sign + digits;
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = clean(newValue.text);
    if (text == newValue.text) return newValue;
    // Put the cursor after the characters that were in front of it and survived.
    final end = newValue.selection.end;
    final kept = end < 0 ? text.length : clean(newValue.text.substring(0, end)).length;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: kept.clamp(0, text.length)),
    );
  }
}

/// A number field with a live Gole preview under it.
///
/// People type ordinary decimal digits. The field itself is not set in the
/// Gole font, because a half-typed number has an odd digit count and would
/// show a misleading symbol; the preview always shows the correctly padded
/// number.
///
/// ```dart
/// GoleTextField(
///   decoration: const InputDecoration(labelText: 'Amount'),
///   onChanged: (value) => setState(() => amount = value),
/// );
/// ```
class GoleTextField extends StatefulWidget {
  /// Creates a number field with a Gole preview.
  const GoleTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.onChanged,
    this.allowDecimal = true,
    this.allowNegative = false,
    this.decimals,
    this.minPairs,
    GoleBuild? build,
    this.decoration = const InputDecoration(),
    this.style,
    this.previewStyle,
    this.focusNode,
    this.enabled,
    this.autofocus = false,
  }) : goleBuild = build,
       assert(controller == null || initialValue == null, 'Give a controller or an initialValue, not both');

  /// Controls the text. The field makes its own controller when this is `null`.
  final TextEditingController? controller;

  /// The text at the start, when there is no [controller].
  final String? initialValue;

  /// Called with the decimal string on every edit: `'123.5'`.
  final ValueChanged<String>? onChanged;

  /// Allow a decimal point.
  final bool allowDecimal;

  /// Allow a leading minus sign.
  final bool allowNegative;

  /// Fixed number of fraction digits in the preview.
  final int? decimals;

  /// Minimum number of symbols in the whole part of the preview.
  final int? minPairs;

  /// Font build of the preview, set with the `build` argument. Default: the build of the `GoleTheme`.
  final GoleBuild? goleBuild;

  /// Decoration of the field.
  final InputDecoration decoration;

  /// Style of the typed text.
  final TextStyle? style;

  /// Style of the preview. Default: `titleLarge` of the app's theme.
  final TextStyle? previewStyle;

  /// Focus node of the field.
  final FocusNode? focusNode;

  /// Whether the field can be edited.
  final bool? enabled;

  /// Whether the field takes the focus when it appears.
  final bool autofocus;

  @override
  State<GoleTextField> createState() => _GoleTextFieldState();
}

class _GoleTextFieldState extends State<GoleTextField> {
  TextEditingController? _own;
  late GoleInputFormatter _formatter;

  TextEditingController get _controller => widget.controller ?? _own!;

  @override
  void initState() {
    super.initState();
    _formatter = GoleInputFormatter(allowDecimal: widget.allowDecimal, allowNegative: widget.allowNegative);
    if (widget.controller == null) {
      _own = TextEditingController(text: _formatter.clean(widget.initialValue ?? ''));
    }
    _controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(GoleTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.allowDecimal != oldWidget.allowDecimal || widget.allowNegative != oldWidget.allowNegative) {
      _formatter = GoleInputFormatter(allowDecimal: widget.allowDecimal, allowNegative: widget.allowNegative);
    }
    if (widget.controller != oldWidget.controller) {
      (oldWidget.controller ?? _own!).removeListener(_changed);
      if (widget.controller == null) {
        _own = TextEditingController(text: oldWidget.controller!.text);
      } else {
        _own?.dispose();
        _own = null;
      }
      _controller.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_changed);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _controller.text;
    final hasNumber = _hasDigit.hasMatch(text) && parseDecimal(text) != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          focusNode: widget.focusNode,
          enabled: widget.enabled,
          autofocus: widget.autofocus,
          decoration: widget.decoration,
          style: widget.style,
          keyboardType: TextInputType.numberWithOptions(decimal: widget.allowDecimal, signed: widget.allowNegative),
          inputFormatters: [_formatter],
          autocorrect: false,
          enableSuggestions: false,
          onChanged: widget.onChanged,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          // The preview keeps its height while the field is empty, so the layout does not jump.
          child: Visibility(
            visible: hasNumber,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: Gole(
              value: hasNumber ? text : '0',
              decimals: widget.decimals,
              minPairs: widget.minPairs,
              build: widget.goleBuild,
              style: widget.previewStyle ?? Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
      ],
    );
  }
}
