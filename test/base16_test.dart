import 'dart:typed_data';

import 'package:base_codecs/base_codecs.dart' as base_codecs;
import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import './utils.dart';

void main() {
  group('Test base16', () {
    test('parameter overrides', () {
      var a = toHex([12]);
      expect(a, "0c");
      a = toHex(
        [12],
        codec: Base16Codec.upper,
      );
      expect(a, "0C");
      a = toHex(
        [12],
        codec: Base16Codec.lower,
        upper: true,
      );
      expect(a, "0c");
    });

    test('encoding <-> decoding', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var r = toHex(b);
        expect(fromHex(r), equals(b), reason: 'length $i');
      }
    });

    test('encoding <-> decoding uppercase', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var r = toHex(b, upper: true);
        expect(fromHex(r), equals(b), reason: 'length $i');
      }
    });

    group("encoding", () {
      test('[] => empty string', () {
        expect(toHex([]), "");
      });
      test('[5] => 05', () {
        expect(toHex([5]), "05");
      });
      test('[12] => 0c', () {
        expect(toHex([12]), "0c");
      });
      test('[16] => 10', () {
        expect(toHex([16]), "10");
      });
      test('[0,0,0] => 000000 ', () {
        var inp = [0, 0, 0];
        var out = "000000";
        expect(toHex(inp), equals(out));
      });
      test('random', () {
        for (int i = 0; i < 100; ++i) {
          var b = randomBytes(i);
          var hex = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
          expect(toHex(b), hex, reason: 'length $i');
        }
      });
      group('buffer', () {
        var buf = [
          244, 11, 21, 63, 222, 56, 63, 111, 57, 64, 22, 56, 32, //
          55, 115, 178, 138, 230, 251
        ];
        var lowerHex = "f40b153fde383f6f39401638203773b28ae6fb";
        var upperHex = "F40B153FDE383F6F39401638203773B28AE6FB";
        test("lower", () {
          expect(toHex(buf), lowerHex);
        });
        test("upper", () {
          expect(toHex(buf, upper: true), upperHex);
        });
      });
    });

    group("decoding", () {
      test('empty string => []', () {
        expect(fromHex(""), <int>[]);
      });
      // The fromHex dartdoc example: odd length decodes as if `0` prepended.
      test('abc => [0x0a, 0xbc]', () {
        expect(fromHex("abc"), [0x0a, 0xbc]);
        expect(fromHex("abc"), fromHex("0abc"));
      });
      test('5 => [5]', () {
        expect(fromHex("5"), [5]);
      });
      test('c => [12]', () {
        expect(fromHex("c"), [12]);
      });
      test('0c => [12]', () {
        expect(fromHex("0c"), [12]);
      });
      test('00c => [0, 12]', () {
        expect(fromHex("00c"), [0, 12]);
      });
      test('000c => [0, 12]', () {
        expect(fromHex("000c"), [0, 12]);
      });
      test('0000c => [0, 0, 12]', () {
        expect(fromHex("0000c"), [0, 0, 12]);
      });
      test('000000 => [0,0,0]', () {
        var inp = [0, 0, 0];
        var out = "000000";
        expect(fromHex(out), equals(inp));
      });
      test('random', () {
        for (int i = 0; i < 100; ++i) {
          var b = randomBytes(i);
          var hex = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
          expect(fromHex(hex), equals(b), reason: 'length $i');
        }
      });
      test('special characters', () {
        expect(
            () => fromHex(":;<=>?"),
            throwsA(isA<FormatException>().having(
                (e) => e.message, 'message', 'Invalid character 63 at 5')));
      });
      // Regression: the decoder masked each code unit with 0xFF, so U+0130 and
      // U+0131 (low bytes '0' and '1') decoded as [0x01].
      test('U+0130 U+0131 and U+0141 are not hex digits', () {
        expect(() => fromHex('İı'), throwsFormatException);
        expect(() => fromHex('0Ł'), throwsFormatException);
        expect(tryFromHex('İı'), isNull);
      });

      group('buffer', () {
        var buf = [
          244, 11, 21, 63, 222, 56, 63, 111, 57, 64, 22, 56, 32, //
          55, 115, 178, 138, 230, 251
        ];
        var lowerHex = "f40b153fde383f6f39401638203773b28ae6fb";
        var upperHex = "F40B153FDE383F6F39401638203773B28AE6FB";
        test("lower", () {
          expect(fromHex(lowerHex), equals(buf));
        });
        test("upper", () {
          expect(fromHex(upperHex), equals(buf));
        });
      });
      group('with invalid chars', () {
        test('Error', () {
          expect(
            () => fromHex("Error"),
            throwsA(isA<FormatException>().having(
                (e) => e.message, 'message', 'Invalid character 114 at 4')),
          );
        });
        test('-10', () {
          expect(
            () => fromHex("-10"),
            throwsA(isA<FormatException>().having(
                (e) => e.message, 'message', 'Invalid character 45 at 0')),
          );
        });
        test('something', () {
          expect(
            () => fromHex("something"),
            throwsA(isA<FormatException>().having(
                (e) => e.message, 'message', 'Invalid character 103 at 8')),
          );
        });
      });

      // The decoder has three loops: a `String` read through `codeUnitAt`
      // (`fromHex`), a `Uint8List`, and any other `List<int>`. They must agree
      // on the output and on which character an error reports: the last
      // invalid one, since decoding scans right to left.
      group('input types agree', () {
        final decoder = Base16Codec.lower.decoder;
        Matcher fails(String message) => throwsA(isA<FormatException>()
            .having((e) => e.message, 'message', message));

        final valid = {
          '': <int>[],
          'f40b153FDE383F6F': [244, 11, 21, 63, 222, 56, 63, 111],
          'abc': [0x0a, 0xbc],
        };
        valid.forEach((input, expected) {
          test('"$input"', () {
            expect(fromHex(input), equals(expected));
            expect(decoder.convert(Uint8List.fromList(input.codeUnits)),
                equals(expected));
            expect(decoder.convert(List<int>.of(input.codeUnits)),
                equals(expected));
          });
        });

        final invalid = {
          'abcd:f': 'Invalid character 58 at 4',
          'g0': 'Invalid character 103 at 0',
          '0g': 'Invalid character 103 at 1',
          '??': 'Invalid character 63 at 1',
          'q1': 'Invalid character 113 at 0', // last table entry
          'r1': 'Invalid character 114 at 0', // just past the table
          'zz': 'Invalid character 122 at 1',
          'xab': 'Invalid character 120 at 0', // odd leading digit
          'ÿ0': 'Invalid character 255 at 0',
        };
        invalid.forEach((input, message) {
          test('"$input" throws "$message"', () {
            expect(() => fromHex(input), fails(message));
            expect(() => decoder.convert(Uint8List.fromList(input.codeUnits)),
                fails(message));
            expect(() => decoder.convert(List<int>.of(input.codeUnits)),
                fails(message));
          });
        });

        test('code units above 0xFF', () {
          expect(() => fromHex('İ0'), fails('Invalid character 304 at 0'));
          expect(() => decoder.convert([0x30, 0x141]),
              fails('Invalid character 321 at 1'));
        });

        test('negative values', () {
          expect(() => decoder.convert([-1, 0x30]),
              fails('Invalid character -1 at 0'));
        });
      });
    });

    group('RFC 4648 known-answer vectors', () {
      // RFC 4648 Section 10 "foobar" test vectors. The RFC shows Base16 in
      // UPPERCASE; our `toHex` defaults to lowercase, `upper: true` gives
      // uppercase. Input is the ASCII string passed as `input.codeUnits`.
      const vectors = <List<String>>[
        // [input, lower, upper]
        ['', '', ''],
        ['f', '66', '66'],
        ['fo', '666f', '666F'],
        ['foo', '666f6f', '666F6F'],
        ['foob', '666f6f62', '666F6F62'],
        ['fooba', '666f6f6261', '666F6F6261'],
        ['foobar', '666f6f626172', '666F6F626172'],
      ];
      for (var v in vectors) {
        var input = v[0];
        var lower = v[1];
        var upper = v[2];
        test('encoding "$input" => "$lower" (lower)', () {
          expect(toHex(input.codeUnits), equals(lower));
        });
        test('encoding "$input" => "$upper" (upper)', () {
          expect(toHex(input.codeUnits, upper: true), equals(upper));
        });
        test('decoding "$lower" => "$input" (lower)', () {
          expect(fromHex(lower), equals(input.codeUnits));
        });
        test('decoding "$upper" => "$input" (upper)', () {
          expect(fromHex(upper), equals(input.codeUnits));
        });
      }
    });

    group('compare against package: base_codecs', () {
      test('encoding', () {
        for (int i = 0; i < 100; ++i) {
          var b = randomBytes(i);
          var hashlib = toHex(b, upper: true);
          var base = base_codecs.base16.encode(b);
          expect(base, hashlib, reason: 'length $i');
        }
      });
      test('decoding (lowercase)', () {
        for (int i = 0; i < 100; ++i) {
          var b = randomBytes(i);
          var h = toHex(b);
          var hashlib = fromHex(h);
          var base = base_codecs.base16.decode(h);
          expect(base, hashlib, reason: 'length $i');
        }
      });
      test('decoding (uppercase)', () {
        for (int i = 0; i < 100; ++i) {
          var b = randomBytes(i);
          var h = toHex(b, upper: true);
          var hashlib = fromHex(h);
          var base = base_codecs.base16.decode(h);
          expect(base, hashlib, reason: 'length $i');
        }
      });
    });
  });
}
