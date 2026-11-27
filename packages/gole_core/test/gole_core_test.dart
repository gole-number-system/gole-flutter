@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:gole_core/gole_core.dart';
import 'package:test/test.dart';

/// The shared vectors live at the root of the repository.
Map<String, Object?> loadVectors() {
  var directory = Directory.current;
  while (true) {
    final file = File('${directory.path}/test_vectors/gole_vectors.json');
    if (file.existsSync()) return jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    if (directory.parent.path == directory.path) throw StateError('test_vectors/gole_vectors.json not found');
    directory = directory.parent;
  }
}

Object inputOf(Map<String, Object?> input) {
  final value = input['value'] as String;
  return switch (input['type']) {
    'int' => int.parse(value),
    'double' => double.parse(value),
    'bigint' => BigInt.parse(value),
    'string' => value,
    final type => throw StateError('Unknown input type $type'),
  };
}

GoleOptions optionsOf(Map<String, Object?> json) {
  String separator(Object? value, String fallback) => switch (value) {
        null => fallback,
        false => '',
        _ => value as String,
      };
  return GoleOptions(
    decimals: json['decimals'] as int?,
    minPairs: json['minPairs'] as int? ?? 1,
    build: json['build'] == 'pua' ? GoleBuild.pua : GoleBuild.ligature,
    grouping: separator(json['grouping'], ''),
    decimalSeparator: separator(json['decimalSeparator'], '.'),
  );
}

Map<String, Object?> segmentJson(GoleSegment segment) => switch (segment) {
      GoleTextSegment() => {'type': 'text', 'text': segment.text},
      GoleNumberSegment() => {
          'type': 'number',
          'text': segment.text,
          'value': segment.value,
          'integer': segment.integer,
          'separator': segment.separator,
          'fraction': segment.fraction,
          'pairs': segment.pairs,
          'integerPairs': segment.integerPairs,
          'padLeft': segment.padLeft,
          'padRight': segment.padRight,
        },
    };

Object? run(String function, Object input, GoleOptions options) {
  switch (function) {
    case 'toGole':
      return toGole(input, options);
    case 'toGolePua':
      return toGolePua(input, options);
    case 'goleLabel':
      return goleLabel(input, options);
    case 'golePairs':
      return golePairs(input, options);
    case 'goleCount':
      return goleCount(input, options);
    case 'goleSegments':
      return goleSegments(input, options).map(segmentJson).toList();
    case 'parseDecimal':
      final parts = parseDecimal(input);
      return parts == null ? null : {'sign': parts.sign, 'integer': parts.integer, 'fraction': parts.fraction};
    case 'fromGole':
      final number = fromGole(input as String);
      return number.isNaN ? 'NaN' : number;
    case 'fromGolePua':
      return fromGolePua(input as String);
  }
  throw StateError('Unknown function $function');
}

void main() {
  final document = loadVectors();

  group('shared vectors', () {
    final vectors = (document['vectors'] as List).cast<Map<String, Object?>>();
    test('the file has vectors', () => expect(vectors.length, greaterThan(400)));

    for (final (index, vector) in vectors.indexed) {
      final function = vector['function'] as String;
      final input = vector['input'] as Map<String, Object?>;
      final options = vector['options'] as Map<String, Object?>;
      test('#$index $function(${jsonEncode(input['value'])} as ${input['type']}) ${jsonEncode(options)}', () {
        Object? call() => run(function, inputOf(input), optionsOf(options));
        if (vector.containsKey('throws')) {
          expect(call, throwsA(isA<RangeError>()));
        } else {
          expect(call(), vector['expected']);
        }
      });
    }

    for (final (index, vector) in (document['dates'] as List).cast<Map<String, Object?>>().indexed) {
      final [y, m, d, h, min, s] = (vector['date'] as List).cast<int>();
      final utc = vector['utc'] as bool;
      final pattern = vector['pattern'] as String;
      test('date #$index $pattern', () {
        final date = utc ? DateTime.utc(y, m, d, h, min, s) : DateTime(y, m, d, h, min, s);
        expect(formatDatePattern(date, pattern, utc: utc), vector['expected']);
      });
    }
  });

  group('all 100 pairs', () {
    for (final build in GoleBuild.values) {
      test('${build.name} build', () {
        final options = GoleOptions(build: build);
        final all = StringBuffer();
        for (var n = 0; n < 100; n++) {
          final digits = n.toString().padLeft(2, '0');
          final expected = build == GoleBuild.pua ? String.fromCharCode(0xE441 + n) : digits;
          expect(toGole(n, options), expected, reason: 'toGole($n)');
          expect(toGole(digits, options), expected, reason: 'toGole("$digits")');
          expect(goleSymbol(n, build), expected, reason: 'goleSymbol($n)');
          expect(golePairs(n, options), [digits]);
          expect(fromGolePua(expected), digits);
          expect(fromGole(expected), n);
          all.write(digits);
        }
        // All of them in one number, in order.
        final written = toGole(all.toString(), options);
        expect(written.runes.length, build == GoleBuild.pua ? 100 : 200);
        expect(fromGolePua(written), all.toString());
        expect(golePairs(all.toString(), options), hasLength(100));
      });
    }

    test('the PUA range is U+E441 to U+E4A4', () {
      expect(golePuaBase, 0xE441);
      expect(golePuaEnd, 0xE4A4);
      expect(toGolePua(0).runes.single, golePuaBase);
      expect(toGolePua(99).runes.single, golePuaEnd);
    });

    test('goleSymbol rejects values outside 0 to 99', () {
      expect(() => goleSymbol(-1), throwsRangeError);
      expect(() => goleSymbol(100), throwsRangeError);
    });
  });

  group('round trips', () {
    const numbers = <num>[0, 7, 35, 99, 100, 123, 2026, 100000, 12.5, 0.375, 1234.5, -4.5, -123, 0.05, 1e21, 1.5e-7];
    for (final build in GoleBuild.values) {
      test('fromGole(toGole(x)) == x, ${build.name} build', () {
        for (final x in numbers) {
          expect(fromGole(toGole(x, GoleOptions(build: build))), x, reason: '$x');
          expect(fromGole(toGole(x, GoleOptions(build: build, minPairs: 4))), x, reason: '$x with minPairs');
        }
      });

      test('long numbers keep every digit, ${build.name} build', () {
        final options = GoleOptions(build: build);
        for (final text in ['1863486135148634156', '98765432109876543210.123456789', '00000000000000000001']) {
          final back = fromGolePua(toGole(text, options));
          expect(parseDecimal(back), isNotNull);
          expect(BigInt.parse(back.split('.').first), BigInt.parse(text.split('.').first));
          expect(back, endsWith(text.contains('.') ? '${text.split('.').last}0' : text));
        }
        final big = BigInt.parse('1863486135148634156');
        expect(BigInt.parse(fromGolePua(toGole(big, options))), big);
      });
    }
  });

  group('values', () {
    test('int, double, BigInt and String are accepted', () {
      expect(toGole(123), '0123');
      expect(toGole(123.0), '0123');
      expect(toGole(BigInt.from(123)), '0123');
      expect(toGole('123'), '0123');
      expect(toGole(-0.0), '00');
    });

    test('anything else throws an ArgumentError', () {
      for (final Object value in [
        true,
        <int>[1],
        DateTime(2026),
        const Duration(seconds: 1),
        #symbol
      ]) {
        expect(() => toGole(value), throwsArgumentError, reason: '$value');
        expect(() => goleSegments(value), throwsArgumentError);
        expect(() => parseDecimal(value), throwsArgumentError);
      }
    });

    test('rounding works on the digits, not through a double', () {
      expect(toGole(1.005, const GoleOptions(decimals: 2)), '01.01');
      expect(toGole('1.005', const GoleOptions(decimals: 2)), '01.01');
      expect(toGole('99999999999999999999.995', const GoleOptions(decimals: 2)), '0100000000000000000000.00');
      expect(roundDecimal(const DecimalParts(integer: '9', fraction: '95'), 1),
          const DecimalParts(integer: '10', fraction: '0'));
      expect(formatDecimal(roundDecimal(parseDecimal('-2.5')!, 0)), '-3');
      expect(() => roundDecimal(const DecimalParts(integer: '1'), -1), throwsRangeError);
    });
  });

  group('options and helpers', () {
    test('goleFormatter keeps its options', () {
      final money = goleFormatter(const GoleOptions(decimals: 2));
      expect(money(12747.2), '012747.20');
      expect(money('7'), '07.00');
      expect(goleFormatter()(7), '07');
    });

    test('copyWith and equality', () {
      const options = GoleOptions(decimals: 2, grouping: ',');
      expect(
          options.copyWith(build: GoleBuild.pua), const GoleOptions(decimals: 2, grouping: ',', build: GoleBuild.pua));
      expect(options.copyWith().hashCode, options.hashCode);
    });

    test('toGolePua overrides the build', () {
      expect(toGolePua(7, const GoleOptions(build: GoleBuild.ligature)), '');
    });

    test('formatDatePattern reads a UTC date in local time unless asked', () {
      final date = DateTime.utc(2026, 11, 20, 23, 59, 58);
      expect(formatDatePattern(date, 'YYYY-MM-DD HH:mm:ss', utc: true), '2026-11-20 23:59:58');
      final local = date.toLocal();
      expect(formatDatePattern(date, 'DD HH'), formatDatePattern(local, 'DD HH'));
    });
  });
}
