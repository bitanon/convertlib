// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert';
import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

// Expected values: the examples of RFC 3986 (sections 2.1 and 2.4), and
// `dart:core`. `Uri.encodeComponent` writes the UTF-8 of a string with the
// unreserved characters of [PercentCodec.component], and
// `Uri.encodeQueryComponent` with those of [PercentCodec.form]. With the
// `latin1` encoding, `Uri.encodeQueryComponent` writes any bytes, so it is
// also the reference for binary data.

const _unreserved =
    'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';

// [s] with the hexadecimal digits of its escapes in lowercase.
String _lowerEscapes(String s) =>
    s.replaceAllMapped(RegExp('%..'), (m) => m[0]!.toLowerCase());

void main() {
  test('encoding <-> decoding', () {
    for (final codec in [
      PercentCodec.standard,
      PercentCodec.component,
      PercentCodec.form,
      PercentCodec.custom(''),
      PercentCodec.custom('ab+ ', spaceAsPlus: false),
      PercentCodec.custom('ab', spaceAsPlus: true),
    ]) {
      for (int i = 0; i < 100; ++i) {
        final b = randomBytes(i);
        final r = toPercent(b, codec: codec);
        expect(fromPercent(r, codec: codec), equals(b), reason: '$b');
        expect(fromPercent(_lowerEscapes(r), codec: codec), equals(b),
            reason: '$b');
        expect(toPercentBytes(b, codec: codec), r.codeUnits);
      }
    }
  });

  group('Percent encoding known answers', () {
    for (final c in [
      ['', ''],
      ['f', 'f'],
      ['foobar', 'foobar'],
      // RFC 3986, section 2.1: the space is %20.
      [' ', '%20'],
      // RFC 3986, section 2.4: the % itself is %25.
      ['100%', '100%25'],
      ['a b/c?d=e&f', 'a%20b%2Fc%3Fd%3De%26f'],
      [_unreserved, _unreserved],
    ]) {
      test('"${c[0]}" -> "${c[1]}"', () {
        expect(toPercent(c[0].codeUnits), c[1]);
      });
    }
    test('UTF-8 text', () {
      // RFC 3986, section 2.5: "À" (U+00C0) is %C3%80.
      expect(toPercent(utf8.encode('À')), '%C3%80');
      expect(toPercent(utf8.encode('€ 😀')), '%E2%82%AC%20%F0%9F%98%80');
    });
    test('the smallest and largest bytes', () {
      expect(toPercent([0x00]), '%00');
      expect(toPercent([0x0F]), '%0F');
      expect(toPercent([0x10]), '%10');
      expect(toPercent([0x7F]), '%7F');
      expect(toPercent([0x80]), '%80');
      expect(toPercent([0xFF]), '%FF');
    });
    test('component keeps !\'()*', () {
      expect(toPercent("!'()*".codeUnits, component: true), "!'()*");
      expect(toPercent("!'()*".codeUnits), '%21%27%28%29%2A');
      expect(toPercent("!'()*".codeUnits, form: true), '%21%27%28%29%2A');
    });
    test('form writes a space as +, and a + as %2B', () {
      expect(toPercent('a b+c'.codeUnits, form: true), 'a+b%2Bc');
      expect(toPercent('  '.codeUnits, form: true), '++');
    });
    test('custom unreserved characters', () {
      final codec = PercentCodec.custom('a/');
      expect(toPercent('ab/c'.codeUnits, codec: codec), 'a%62/%63');
      final plus = PercentCodec.custom('a', spaceAsPlus: true);
      expect(toPercent('a b+'.codeUnits, codec: plus), 'a+%62%2B');
      final ascii = PercentCodec.custom('\x00\x7F');
      expect(toPercent([0, 0x7F, 0x80], codec: ascii), '\x00\x7F%80');
    });
    test('uses only the low 8 bits of each element', () {
      expect(toPercent([0x141, 0x120, 0x1FF]), toPercent([0x41, 0x20, 0xFF]));
      expect(toPercent([-1]), '%FF');
    });
  });

  group('Percent decoding known answers', () {
    for (final c in [
      ['', ''],
      ['foobar', 'foobar'],
      ['%20', ' '],
      ['100%25', '100%'],
      ['a%20b%2Fc%3Fd%3De%26f', 'a b/c?d=e&f'],
      // RFC 3986, section 2.1: the digits are case-insensitive.
      ['a%2fb%2Fc', 'a/b/c'],
      ['%aB%Cd%eF', '\xAB\xCD\xEF'],
      // Reserved and other ASCII characters are kept.
      ["a b/c?d=e&f!'()*+", "a b/c?d=e&f!'()*+"],
      ['\x00\x7F', '\x00\x7F'],
    ]) {
      test('"${c[0]}" -> "${c[1]}"', () {
        expect(fromPercent(c[0]), c[1].codeUnits);
      });
    }
    test('the smallest and largest bytes', () {
      expect(fromPercent('%00'), [0x00]);
      expect(fromPercent('%7F'), [0x7F]);
      expect(fromPercent('%80'), [0x80]);
      expect(fromPercent('%ff'), [0xFF]);
    });
    test('UTF-8 text', () {
      expect(utf8.decode(fromPercent('%E2%82%AC%20%F0%9F%98%80')), '€ 😀');
    });
    test('form reads a + as a space, and %2B as a +', () {
      expect(fromPercent('a+b%2Bc', form: true), 'a b+c'.codeUnits);
      expect(fromPercent('a+b%2Bc'), 'a+b+c'.codeUnits);
      expect(
          fromPercent('a+b', codec: PercentCodec.custom('')), 'a+b'.codeUnits);
      expect(
          fromPercent('a+b', codec: PercentCodec.custom('', spaceAsPlus: true)),
          'a b'.codeUnits);
    });
    test('accepts a Uint8List', () {
      expect(
          PercentCodec.standard.decoder
              .convert(Uint8List.fromList('a%20b'.codeUnits)),
          'a b'.codeUnits);
    });
  });

  group('Percent alphabet matches the spec', () {
    // The bytes each codec writes as they are. Expected strings: RFC 3986,
    // section 2.3, and `Uri.encodeComponent`, in ASCII order.
    String keptBy(PercentCodec codec) => String.fromCharCodes([
          for (int c = 0; c < 256; c++)
            if (String.fromCharCodes(codec.encoder.convert([c])) ==
                String.fromCharCode(c))
              c,
        ]);
    test('percent standard and form (RFC 3986 unreserved)', () {
      const want =
          '-.0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ_abcdefghijklmnopqrstuvwxyz~';
      expect(keptBy(PercentCodec.standard), want);
      expect(keptBy(PercentCodec.form), want);
    });
    test('percent component', () {
      expect(keptBy(PercentCodec.component),
          "!'()*-.0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ_abcdefghijklmnopqrstuvwxyz~");
    });
  });

  group('Percent paths agree', () {
    test('parameter overrides', () {
      final s = "a b!".codeUnits;
      expect(toPercent(s), 'a%20b%21');
      expect(toPercent(s, component: true), 'a%20b!');
      expect(toPercent(s, form: true), 'a+b%21');
      expect(toPercent(s, form: true, component: true), 'a+b%21');
      expect(
          toPercent(s, form: true, codec: PercentCodec.standard), 'a%20b%21');
      expect(toPercent(s, codec: PercentCodec.component), 'a%20b!');
      expect(toPercent(s, component: true, codec: PercentCodec.form), 'a+b%21');
      expect(toPercentBytes(s, form: true), 'a+b%21'.codeUnits);
      expect(toPercentBytes(s, component: true), 'a%20b!'.codeUnits);
      expect(toPercentBytes(s, codec: PercentCodec.form), 'a+b%21'.codeUnits);
      expect(fromPercent('a+b'), 'a+b'.codeUnits);
      expect(fromPercent('a+b', form: true), 'a b'.codeUnits);
      expect(fromPercent('a+b', form: true, codec: PercentCodec.standard),
          'a+b'.codeUnits);
      expect(fromPercent('a+b', codec: PercentCodec.form), 'a b'.codeUnits);
      expect(tryFromPercent('a+b', form: true), 'a b'.codeUnits);
      expect(tryFromPercent('a+b', codec: PercentCodec.form), 'a b'.codeUnits);
    });

    test('input types agree: toPercent(b)', () {
      expectInputTypesAgree((b) => toPercent(b));
    });
    test('input types agree: toPercent(b, form: true)', () {
      expectInputTypesAgree((b) => toPercent(b, form: true));
    });
  });

  group('Percent rejection', () {
    for (final (s, message) in [
      ('%', 'FormatException: Truncated escape at 0'),
      ('%4', 'FormatException: Truncated escape at 0'),
      ('abc%', 'FormatException: Truncated escape at 3'),
      ('abc%4', 'FormatException: Truncated escape at 3'),
      ('%%41', 'FormatException: Invalid escape at 0'),
      ('%G0', 'FormatException: Invalid escape at 0'),
      ('%0G', 'FormatException: Invalid escape at 0'),
      ('%0g', 'FormatException: Invalid escape at 0'),
      ('%-1', 'FormatException: Invalid escape at 0'),
      ('% 1', 'FormatException: Invalid escape at 0'),
      ('%/0', 'FormatException: Invalid escape at 0'),
      ('%:0', 'FormatException: Invalid escape at 0'),
      ('%@0', 'FormatException: Invalid escape at 0'),
      ('%`0', 'FormatException: Invalid escape at 0'),
      ('%\u00800', 'FormatException: Invalid escape at 0'),
      ('%0\u0080', 'FormatException: Invalid escape at 0'),
      ('é', 'FormatException: Invalid character 233 at 0'),
      ('a\u0080', 'FormatException: Invalid character 128 at 1'),
      ('€', 'FormatException: Invalid character 8364 at 0'),
      ('😀', 'FormatException: Invalid character 55357 at 0'),
    ]) {
      test('"$s"', () {
        expect(() => fromPercent(s), throwsWith<FormatException>(message));
        expect(() => fromPercent(s, form: true),
            throwsWith<FormatException>(message));
        expect(tryFromPercent(s), isNull);
      });
    }
    test('values outside 0..127', () {
      final d = PercentCodec.standard.decoder;
      expect(
          () => d.convert([-1]),
          throwsWith<FormatException>(
              'FormatException: Invalid character -1 at 0'));
      expect(
          () => d.convert([0x80]),
          throwsWith<FormatException>(
              'FormatException: Invalid character 128 at 0'));
      expect(
          () => d.convert([0x141]),
          throwsWith<FormatException>(
              'FormatException: Invalid character 321 at 0'));
      expect(() => d.convert([0x25, -1, 0x30]),
          throwsWith<FormatException>('FormatException: Invalid escape at 0'));
      expect(() => d.convert([0x25, 0x30, -1]),
          throwsWith<FormatException>('FormatException: Invalid escape at 0'));
      expect(() => d.convert([0x25, 0x130, 0x30]),
          throwsWith<FormatException>('FormatException: Invalid escape at 0'));
      expect(() => d.convert([0x25, 0x30, 0x130]),
          throwsWith<FormatException>('FormatException: Invalid escape at 0'));
    });
    test('custom unreserved characters', () {
      expect(
          () => PercentCodec.custom('%'),
          throwsWith<ArgumentError>(
              'Invalid argument (unreserved): Invalid character 37 at 0: "%"'));
      expect(
          () => PercentCodec.custom('aé'),
          throwsWith<ArgumentError>(
              'Invalid argument (unreserved): Invalid character 233 at 1: "aé"'));
      expect(
          () => PercentCodec.custom('\u0080'),
          throwsWith<ArgumentError>(
              'Invalid argument (unreserved): Invalid character 128 at 0: "\u0080"'));
      expect(
          () => PercentCodec.custom('+', spaceAsPlus: true),
          throwsWith<ArgumentError>(
              'Invalid argument (unreserved): Invalid character 43 at 0: "+"'));
      expect(
          () => PercentCodec.custom(' ', spaceAsPlus: true),
          throwsWith<ArgumentError>(
              'Invalid argument (unreserved): Invalid character 32 at 0: " "'));
      expect(PercentCodec.custom('+ '), isA<PercentCodec>());
    });
  });
}
