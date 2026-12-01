import 'dart:convert';
import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import './utils.dart';

// Expected values: the examples of RFC 3986 (sections 2.1 and 2.4), and
// `dart:core`. `Uri.encodeComponent` writes the UTF-8 of a string with the
// unreserved characters of [PercentCodec.component], and
// `Uri.encodeQueryComponent` with those of [PercentCodec.form]. With the
// `latin1` encoding, `Uri.encodeQueryComponent` writes any bytes, so it is
// also the reference for binary data.

const _unreserved =
    'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';

// The bytes 0 to 255 as a latin1 string.
String _latin1(List<int> bytes) => String.fromCharCodes(bytes);

// `Uri.encodeQueryComponent` of any bytes, with the space as `%20`. Every `+`
// of its output is a space, since a `+` byte is written as `%2B`.
String _refStandard(List<int> bytes) =>
    Uri.encodeQueryComponent(_latin1(bytes), encoding: latin1)
        .replaceAll('+', '%20');

// The characters that [codec] writes as they are, in ASCII order.
String _kept(PercentCodec codec) => String.fromCharCodes([
      for (int c = 0; c < 256; c++)
        if (String.fromCharCodes(codec.encoder.convert([c])) ==
            String.fromCharCode(c))
          c,
    ]);

// [s] with the hexadecimal digits of its escapes in lowercase.
String _lowerEscapes(String s) =>
    s.replaceAllMapped(RegExp('%..'), (m) => m[0]!.toLowerCase());

String _sorted(String s) => String.fromCharCodes(s.codeUnits.toList()..sort());

void main() {
  group('Test percent', () {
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

    group('encoding', () {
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

    group('decoding', () {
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
        expect(fromPercent('a+b', codec: PercentCodec.custom('')),
            'a+b'.codeUnits);
        expect(
            fromPercent('a+b',
                codec: PercentCodec.custom('', spaceAsPlus: true)),
            'a b'.codeUnits);
      });
      test('accepts a Uint8List', () {
        expect(
            PercentCodec.standard.decoder
                .convert(Uint8List.fromList('a%20b'.codeUnits)),
            'a b'.codeUnits);
      });
    });

    group('invalid input', () {
      for (final s in [
        '%',
        '%4',
        'abc%',
        'abc%4',
        '%%41',
        '%G0',
        '%0G',
        '%0g',
        '%-1',
        '% 1',
        '%/0',
        '%:0',
        '%@0',
        '%`0',
        '%\u00800',
        '%0\u0080',
        'é',
        'a\u0080',
        '€',
        '😀',
      ]) {
        test('"$s"', () {
          expect(() => fromPercent(s), throwsFormatException);
          expect(() => fromPercent(s, form: true), throwsFormatException);
          expect(tryFromPercent(s), isNull);
        });
      }
      test('values outside 0..127', () {
        final d = PercentCodec.standard.decoder;
        expect(() => d.convert([-1]), throwsFormatException);
        expect(() => d.convert([0x80]), throwsFormatException);
        expect(() => d.convert([0x141]), throwsFormatException);
        expect(() => d.convert([0x25, -1, 0x30]), throwsFormatException);
        expect(() => d.convert([0x25, 0x30, -1]), throwsFormatException);
        expect(() => d.convert([0x25, 0x130, 0x30]), throwsFormatException);
        expect(() => d.convert([0x25, 0x30, 0x130]), throwsFormatException);
      });
      test('custom unreserved characters', () {
        expect(() => PercentCodec.custom('%'), throwsArgumentError);
        expect(() => PercentCodec.custom('aé'), throwsArgumentError);
        expect(() => PercentCodec.custom('\u0080'), throwsArgumentError);
        expect(() => PercentCodec.custom('+', spaceAsPlus: true),
            throwsArgumentError);
        expect(() => PercentCodec.custom(' ', spaceAsPlus: true),
            throwsArgumentError);
        expect(PercentCodec.custom('+ '), isA<PercentCodec>());
      });
    });

    group('differential', () {
      test('the characters each codec keeps', () {
        // Uri.encodeComponent and Uri.encodeQueryComponent of every byte.
        final all = List.generate(128, (i) => i);
        final component = Uri.encodeComponent(_latin1(all));
        final query = Uri.encodeQueryComponent(_latin1(all));
        String keptBy(String encoded) =>
            encoded.replaceAll(RegExp('%..'), '').replaceAll('+', '');
        expect(_kept(PercentCodec.component), keptBy(component));
        expect(_kept(PercentCodec.form), keptBy(query));
        expect(_kept(PercentCodec.standard), keptBy(query));
        expect(_kept(PercentCodec.standard), _sorted(_unreserved));
        expect(_kept(PercentCodec.component), _sorted("$_unreserved!'()*"));
        expect(_kept(PercentCodec.form), _sorted(_unreserved));
      });

      test('all bytes vs Uri.encodeQueryComponent (latin1)', () {
        final all = List.generate(256, (i) => i);
        final query = Uri.encodeQueryComponent(_latin1(all), encoding: latin1);
        expect(toPercent(all, form: true), query);
        expect(toPercent(all), _refStandard(all));
        expect(fromPercent(query, form: true), all);
        expect(fromPercent(_lowerEscapes(query), form: true), all);
      });

      test('random bytes vs Uri.*QueryComponent (latin1)', () {
        for (int i = 0; i < 200; ++i) {
          final b = randomBytes(i % 100);
          final query = Uri.encodeQueryComponent(_latin1(b), encoding: latin1);
          expect(toPercent(b, form: true), query, reason: '$b');
          expect(toPercent(b), _refStandard(b), reason: '$b');
          expect(fromPercent(query, form: true), b, reason: '$b');
          expect(
              fromPercent(toPercent(b)),
              Uri.decodeQueryComponent(toPercent(b), encoding: latin1)
                  .codeUnits,
              reason: '$b');
        }
      });

      test('random UTF-8 text vs Uri.encodeComponent', () {
        for (int i = 0; i < 200; ++i) {
          final s = String.fromCharCodes(randomCodePoints(i % 50));
          final b = utf8.encode(s);
          final e = Uri.encodeComponent(s);
          final q = Uri.encodeQueryComponent(s);
          expect(toPercent(b, component: true), e, reason: s);
          expect(toPercent(b, form: true), q, reason: s);
          expect(fromPercent(e), b, reason: s);
          expect(utf8.decode(fromPercent(e)), Uri.decodeComponent(e));
          expect(utf8.decode(fromPercent(q, form: true)),
              Uri.decodeQueryComponent(q));
        }
      });
    });
  });
}
