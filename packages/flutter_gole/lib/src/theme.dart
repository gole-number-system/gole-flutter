import 'package:flutter/widgets.dart';
import 'package:gole_core/gole_core.dart';

/// How [GolePairs] draws its boxes. Every field is optional; what is left
/// `null` falls back to a default taken from the ambient text style.
@immutable
class GolePairsStyle {
  /// Creates a style for `GolePairs`.
  const GolePairsStyle({
    this.symbolStyle,
    this.digitsStyle,
    this.padDigitsStyle,
    this.decoration,
    this.padDecoration,
    this.padding,
    this.spacing,
    this.runSpacing,
  });

  /// Style of the Gole symbol in each box.
  final TextStyle? symbolStyle;

  /// Style of the two decimal digits under each symbol.
  final TextStyle? digitsStyle;

  /// Style of a padding zero among those digits. Merged over [digitsStyle].
  final TextStyle? padDigitsStyle;

  /// Decoration of a box.
  final Decoration? decoration;

  /// Decoration of a box that holds a padding zero.
  final Decoration? padDecoration;

  /// Space inside each box.
  final EdgeInsetsGeometry? padding;

  /// Space between boxes.
  final double? spacing;

  /// Space between lines of boxes when they wrap.
  final double? runSpacing;

  /// This style with the non-null fields of [other] on top.
  GolePairsStyle merge(GolePairsStyle? other) => other == null
      ? this
      : GolePairsStyle(
          symbolStyle: other.symbolStyle ?? symbolStyle,
          digitsStyle: other.digitsStyle ?? digitsStyle,
          padDigitsStyle: other.padDigitsStyle ?? padDigitsStyle,
          decoration: other.decoration ?? decoration,
          padDecoration: other.padDecoration ?? padDecoration,
          padding: other.padding ?? padding,
          spacing: other.spacing ?? spacing,
          runSpacing: other.runSpacing ?? runSpacing,
        );

  @override
  bool operator ==(Object other) =>
      other is GolePairsStyle &&
      other.symbolStyle == symbolStyle &&
      other.digitsStyle == digitsStyle &&
      other.padDigitsStyle == padDigitsStyle &&
      other.decoration == decoration &&
      other.padDecoration == padDecoration &&
      other.padding == padding &&
      other.spacing == spacing &&
      other.runSpacing == runSpacing;

  @override
  int get hashCode =>
      Object.hash(symbolStyle, digitsStyle, padDigitsStyle, decoration, padDecoration, padding, spacing, runSpacing);
}

/// Defaults for the Gole widgets in a subtree. See [GoleTheme].
@immutable
class GoleThemeData {
  /// Creates theme data.
  const GoleThemeData({
    this.build = GoleBuild.ligature,
    this.grouping = '',
    this.decimalSeparator = '.',
    this.pairsStyle = const GolePairsStyle(),
  });

  /// Font build the widgets write for.
  final GoleBuild build;

  /// Thousands separator to remove from numbers in mixed text, for example `','`.
  final String grouping;

  /// Character that starts a fraction in mixed text. `''` for none.
  final String decimalSeparator;

  /// Styling of `GolePairs`.
  final GolePairsStyle pairsStyle;

  /// A copy with the given fields replaced.
  GoleThemeData copyWith({GoleBuild? build, String? grouping, String? decimalSeparator, GolePairsStyle? pairsStyle}) =>
      GoleThemeData(
        build: build ?? this.build,
        grouping: grouping ?? this.grouping,
        decimalSeparator: decimalSeparator ?? this.decimalSeparator,
        pairsStyle: pairsStyle ?? this.pairsStyle,
      );

  /// The options for `gole_core`, with the widget's own arguments on top of
  /// the theme. An argument that is `null` leaves the theme's value in place.
  GoleOptions options({int? decimals, int? minPairs, GoleBuild? build, String? grouping, String? decimalSeparator}) =>
      GoleOptions(
        decimals: decimals,
        minPairs: minPairs ?? 1,
        build: build ?? this.build,
        grouping: grouping ?? this.grouping,
        decimalSeparator: decimalSeparator ?? this.decimalSeparator,
      );

  @override
  bool operator ==(Object other) =>
      other is GoleThemeData &&
      other.build == build &&
      other.grouping == grouping &&
      other.decimalSeparator == decimalSeparator &&
      other.pairsStyle == pairsStyle;

  @override
  int get hashCode => Object.hash(build, grouping, decimalSeparator, pairsStyle);
}

/// Sets defaults for every Gole widget below it: the font build, the
/// separators and the styling of `GolePairs`.
///
/// ```dart
/// GoleTheme(
///   data: const GoleThemeData(build: GoleBuild.pua, grouping: ','),
///   child: const GoleText('Total 1,234.5 kg'),
/// );
/// ```
///
/// An argument given to a widget overrides the theme.
class GoleTheme extends InheritedWidget {
  /// Applies [data] to the widgets in [child].
  const GoleTheme({super.key, required this.data, required super.child});

  /// The defaults.
  final GoleThemeData data;

  /// The theme data of the nearest [GoleTheme], or the defaults when there is none.
  static GoleThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GoleTheme>()?.data ?? const GoleThemeData();

  @override
  bool updateShouldNotify(GoleTheme oldWidget) => data != oldWidget.data;
}
