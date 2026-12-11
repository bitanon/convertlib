// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:base_codecs/base_codecs.dart' as base_codecs;
import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

// Expected values: Python's base64.a85encode (Ascii85) and b85encode (git);
// the test vector of ZeroMQ RFC 32 (Z85); the example of RFC 1924 (IPv6);
// and the `base_codecs` package for Ascii85 (without its <~ ~> frame), Z85
// and the IPv6 form.

void main() {
  group('Base-85 encoding known answers', () {
    // Python: base64.a85encode(x), base64.b85encode(x).
    for (final c in [
      ['', '', ''],
      ['f', 'Ac', 'W&'],
      ['fo', 'Ao@', r'W^V'],
      ['foo', 'AoDS', r'W^Zo'],
      ['foob', 'AoDTs', r'W^Zp|'],
      ['fooba', r'AoDTs@/', r'W^Zp|VE'],
      ['foobar', r'AoDTs@<)', r'W^Zp|VR8'],
      ['Hello World!', r'87cURD]i,"Ebo80', r'NM&qnZy;B1a%^NF'],
    ]) {
      test('"${c[0]}" -> ${c[1]}', () {
        expect(toBase85(c[0].codeUnits), c[1]);
        expect(toBase85(c[0].codeUnits, codec: Base85Codec.git), c[2]);
      });
    }
    test('Ascii85 writes an all-zero group as z', () {
      expect(toBase85([0, 0, 0, 0]), 'z');
      expect(toBase85([0, 0, 0, 0, 0]), 'z!!');
      expect(toBase85([1, 0, 0, 0, 0, 0, 0, 0]), r'!<<*"z');
      expect(toBase85([0, 0, 0, 0], codec: Base85Codec.git), '00000');
    });
    // Python: a85encode and b85encode. base_codecs gets these wrong (see
    // compare/base85_test.dart), so they are pinned here.
    test('partial groups ending in zero bytes', () {
      final cases = <List<int>, List<String>>{
        [0]: ['!!', '00'],
        [1, 0]: ['!<<', '0RR'],
        [1, 2, 0]: ['!<N6', '0RjL'],
        [1, 2, 3, 4, 0]: ['!<N?+!!', '0RjUA00'],
        [1, 2, 3, 4, 5, 0, 0]: [r'!<N?+"TSN', '0RjUA1poj'],
      };
      cases.forEach((b, want) {
        expect(toBase85(b), want[0], reason: '$b');
        expect(toBase85(b, codec: Base85Codec.git), want[1], reason: '$b');
        expect(fromBase85(want[0]), b);
        expect(fromBase85(want[1], codec: Base85Codec.git), b);
      });
    });
    test('the largest group', () {
      expect(toBase85([255, 255, 255, 255]), r's8W-!');
      expect(toBase85([255, 255, 255, 255], codec: Base85Codec.git), r'|NsC0');
    });
    test('Z85: ZeroMQ RFC 32 test vector', () {
      final b = [0x86, 0x4F, 0xD2, 0x6F, 0xB5, 0x59, 0xF7, 0x5B];
      expect(toBase85(b, codec: Base85Codec.z85), 'HelloWorld');
    });
    test('IPv6: RFC 1924 example', () {
      // 1080:0:0:0:8:800:200C:417A
      final b = [16, 128, 0, 0, 0, 0, 0, 0, 0, 8, 8, 0, 32, 12, 65, 122];
      expect(toBase85(b, codec: Base85Codec.ipv6), r'4)+k&C#VzJ4br>0wv%Yp');
    });
    test('IPv6: zero and the largest value', () {
      expect(toBase85(Uint8List(16), codec: Base85Codec.ipv6), '0' * 20);
      expect(
          toBase85(List.filled(16, 255), codec: Base85Codec.ipv6),
          base_codecs
              .base85IPv6Encode(Uint8List.fromList(List.filled(16, 255))));
    });
    test('uses only the low 8 bits of each element', () {
      expect(toBase85([0x166, 0x16f]), toBase85('fo'.codeUnits));
    });
  });

  group('Base-85 decoding known answers', () {
    test(r'AoDTs@<) -> foobar', () {
      expect(fromBase85(r'AoDTs@<)'), 'foobar'.codeUnits);
    });
    test('Ascii85 accepts the frame and whitespace', () {
      final want = 'Hello World!'.codeUnits;
      expect(fromBase85(r'<~87cURD]i,"Ebo80~>'), want);
      expect(fromBase85(' <~87cU\nRD]i,\t"Eb\r\no80~>\n'), want);
      expect(fromBase85(r'87cURD]i,"Ebo80~>'), want);
      expect(fromBase85(r'<~87cURD]i,"Ebo80'), want);
      expect(fromBase85('<~~>'), isEmpty);
    });
    test('Ascii85 whitespace anywhere', () {
      const spaces = [' ', '\n', '\t', '\r\n'];
      for (int i = 1; i < 100; i++) {
        final b = randomBytes(i);
        if (i % 3 == 0) b.fillRange(0, i ~/ 2, 0);
        final r = toBase85(b);
        final k = i * 7 % r.length;
        final m = i * 13 % r.length;
        final s = r.substring(0, k) +
            spaces[i % 4] +
            r.substring(k, m < k ? k : m) +
            spaces[(i + 1) % 4] +
            r.substring(m < k ? k : m);
        expect(fromBase85(s), b, reason: s);
      }
    });
    test('Ascii85 z is four zero bytes', () {
      expect(fromBase85('z'), [0, 0, 0, 0]);
      expect(fromBase85('zz!!'), List.filled(9, 0));
      expect(fromBase85(r'!<<*"z'), [1, 0, 0, 0, 0, 0, 0, 0]);
    });
    test('Z85: ZeroMQ RFC 32 test vector', () {
      expect(fromBase85('HelloWorld', codec: Base85Codec.z85),
          [0x86, 0x4F, 0xD2, 0x6F, 0xB5, 0x59, 0xF7, 0x5B]);
    });
    test('IPv6: RFC 1924 example', () {
      expect(fromBase85(r'4)+k&C#VzJ4br>0wv%Yp', codec: Base85Codec.ipv6),
          [16, 128, 0, 0, 0, 0, 0, 0, 0, 8, 8, 0, 32, 12, 65, 122]);
    });
    test('"" -> []', () {
      expect(fromBase85(''), isEmpty);
      expect(fromBase85('', codec: Base85Codec.git), isEmpty);
      expect(fromBase85('', codec: Base85Codec.z85), isEmpty);
    });
  });

  group('Base-85 alphabet matches the spec', () {
    // The last character of the group 85^4 + v is digit v; the group is never
    // zero, so Ascii85 does not shorten it to `z`. Expected strings: the
    // Wikipedia "Ascii85" page, ZeroMQ RFC 32, and RFC 1924.
    String alpha85(Base85Codec c) =>
        String.fromCharCodes(List.generate(85, (v) {
          final n = 52200625 + v; // 85^4 + v
          final group = [n ~/ 0x1000000, n ~/ 0x10000, n ~/ 0x100, n]
              .map((x) => x & 0xFF)
              .toList();
          return c.encoder.convert(group)[4];
        }));

    test('base85 ascii85', () {
      expect(alpha85(Base85Codec.standard),
          String.fromCharCodes(List.generate(85, (i) => 33 + i)));
    });
    test('base85 z85', () {
      expect(alpha85(Base85Codec.z85),
          r'0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ.-:+=^!/*?&<>()[]{}@%$#');
    });
    test('base85 git (RFC 1924 alphabet)', () {
      expect(alpha85(Base85Codec.git),
          r'0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz!#$%&()*+-;<=>?@^_`{|}~');
    });
  });

  group('Base-85 round trip', () {
    for (final e in {
      'standard': Base85Codec.standard,
      'git': Base85Codec.git,
    }.entries) {
      test(e.key, () {
        for (int i = 0; i < 100; ++i) {
          final b = randomBytes(i);
          // Some all-zero groups, which Ascii85 writes as `z`.
          if (i % 5 == 0 && i > 0) b.fillRange(0, i ~/ 5 * 4 % (i + 1), 0);
          final r = toBase85(b, codec: e.value);
          expect(fromBase85(r, codec: e.value), equals(b), reason: '$b');
        }
      });
    }
    test('z85', () {
      for (int i = 0; i < 100; i += 4) {
        final b = randomBytes(i);
        final r = toBase85(b, codec: Base85Codec.z85);
        expect(r.length, i ~/ 4 * 5);
        expect(fromBase85(r, codec: Base85Codec.z85), equals(b));
      }
    });
    test('ipv6', () {
      for (int i = 0; i < 100; i++) {
        final b = randomBytes(16);
        if (i % 4 == 0) b.fillRange(0, i % 16, i.isEven ? 0 : 0xFF);
        final r = toBase85(b, codec: Base85Codec.ipv6);
        expect(r.length, 20);
        expect(fromBase85(r, codec: Base85Codec.ipv6), equals(b));
      }
    });
  });

  group('Base-85 paths agree', () {
    test('parameter overrides', () {
      final s = 'foobar'.codeUnits;
      expect(toBase85(s), r'AoDTs@<)');
      expect(toBase85(s, codec: Base85Codec.git), r'W^Zp|VR8');
      expect(toBase85Bytes(s, codec: Base85Codec.git), r'W^Zp|VR8'.codeUnits);
      expect(fromBase85(r'W^Zp|VR8', codec: Base85Codec.git), s);
      expect(
          toBase85([0x86, 0x4F, 0xD2, 0x6F, 0xB5, 0x59, 0xF7, 0x5B],
              codec: Base85Codec.z85),
          'HelloWorld');
    });

    test('input types agree: toBase85(b)', () {
      expectInputTypesAgree((b) => toBase85(b));
    });
  });

  group('Base-85 rejection', () {
    void rejects(String s, Base85Codec codec, String message) {
      expect(
        () => fromBase85(s, codec: codec),
        throwsWith<FormatException>('FormatException: $message'),
        reason: s,
      );
      expect(tryFromBase85(s, codec: codec), isNull);
    }

    test('characters outside the alphabet', () {
      // Whitespace is skipped, so the bad `v` is at index 3.
      rejects('Ao v', Base85Codec.standard, 'Invalid character 118 at 3');
      rejects('W^ Zo', Base85Codec.git, 'Invalid character 32 at 2');
      rejects('W"Zo', Base85Codec.git, 'Invalid character 34 at 1');
      rejects('Hello"orld', Base85Codec.z85, 'Invalid character 34 at 5');
      rejects('AoĀ', Base85Codec.standard, 'Invalid character 256 at 2');
    });
    test('codes beyond 32 bits in a whole group', () {
      // On the web `|` sees only the low 32 bits, 0x30 ('0') for both.
      for (final x in [0x100000030, -0xFFFFFFD0]) {
        expect(
          () => Base85Codec.z85.decoder.convert([x, 0x30, 0x30, 0x30, 0x30]),
          throwsWith<FormatException>(
              'FormatException: Invalid character $x at 0'),
        );
      }
    });
    test('z inside a group', () {
      rejects('Azooo', Base85Codec.standard, 'Invalid character 122 at 1');
    });
    test('a final group of one character', () {
      rejects('AoDTsA', Base85Codec.standard, 'Invalid length');
      rejects('W', Base85Codec.git, 'Invalid length');
    });
    test('a group above 2^32 - 1', () {
      rejects(r's8W-"', Base85Codec.standard, 'Invalid group at 0');
      // Split by whitespace: the group is read one character at a time.
      rejects(r's8W -"', Base85Codec.standard, 'Invalid group at 0');
      rejects(r'!!!!!uuuu', Base85Codec.standard, 'Invalid group at 5');
      rejects(r'|NsC1', Base85Codec.git, 'Invalid group at 0');
      rejects(r'%%%%%', Base85Codec.z85, 'Invalid group at 0');
    });
    test('Z85 lengths that are not whole groups', () {
      rejects('HelloWorl', Base85Codec.z85, 'Invalid length');
      expect(
          () => toBase85([1, 2, 3], codec: Base85Codec.z85),
          throwsWith<FormatException>(
              'FormatException: Invalid length 3: not a multiple of 4'));
    });
    test('IPv6 lengths and range', () {
      expect(
          () => toBase85([1, 2, 3], codec: Base85Codec.ipv6),
          throwsWith<FormatException>(
              'FormatException: Invalid length 3: not 16 bytes'));
      rejects('0' * 19, Base85Codec.ipv6, 'Invalid length 19: not 20');
      rejects('~' * 20, Base85Codec.ipv6, 'Invalid value: above 128 bits');
      rejects('${'0' * 19}"', Base85Codec.ipv6, 'Invalid character 34 at 19');
    });
    test('valid input is not null', () {
      expect(tryFromBase85(r'AoDTs@<)'), 'foobar'.codeUnits);
    });
  });
}
