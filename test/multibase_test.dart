import 'dart:convert' as cvt;

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:multibase/multibase.dart' as mb;
import 'package:test/test.dart';

import 'utils.dart';

// github.com/multiformats/multibase, multibase.csv: the prefix and name
// of each encoding, in table order, without the reserved prefixes,
// proquint and base256emoji.
const _table = <List<String>>[
  ["0", "base2"],
  ["7", "base8"],
  ["9", "base10"],
  ["f", "base16"],
  ["F", "base16upper"],
  ["v", "base32hex"],
  ["V", "base32hexupper"],
  ["t", "base32hexpad"],
  ["T", "base32hexpadupper"],
  ["b", "base32"],
  ["B", "base32upper"],
  ["c", "base32pad"],
  ["C", "base32padupper"],
  ["h", "base32z"],
  ["k", "base36"],
  ["K", "base36upper"],
  ["R", "base45"],
  ["z", "base58btc"],
  ["Z", "base58flickr"],
  ["m", "base64"],
  ["M", "base64pad"],
  ["u", "base64url"],
  ["U", "base64urlpad"],
];

// github.com/multiformats/multibase, tests/basic.csv: "yes mani !".
const _basic = <List<String>>[
  [
    "base2",
    "001111001011001010111001100100000011011010110000101101110011010010010000000100001"
  ],
  ["base8", "7362625631006654133464440102"],
  ["base10", "9573277761329450583662625"],
  ["base16", "f796573206d616e692021"],
  ["base16upper", "F796573206D616E692021"],
  ["base32", "bpfsxgidnmfxgsibb"],
  ["base32upper", "BPFSXGIDNMFXGSIBB"],
  ["base32hex", "vf5in683dc5n6i811"],
  ["base32hexupper", "VF5IN683DC5N6I811"],
  ["base32pad", "cpfsxgidnmfxgsibb"],
  ["base32padupper", "CPFSXGIDNMFXGSIBB"],
  ["base32hexpad", "tf5in683dc5n6i811"],
  ["base32hexpadupper", "TF5IN683DC5N6I811"],
  ["base32z", "hxf1zgedpcfzg1ebb"],
  ["base36", "k2lcpzo5yikidynfl"],
  ["base36upper", "K2LCPZO5YIKIDYNFL"],
  ["base58flickr", "Z7Pznk19XTTzBtx"],
  ["base58btc", "z7paNL19xttacUY"],
  ["base64", "meWVzIG1hbmkgIQ"],
  ["base64pad", "MeWVzIG1hbmkgIQ=="],
  ["base64url", "ueWVzIG1hbmkgIQ"],
  ["base64urlpad", "UeWVzIG1hbmkgIQ=="],
];

// github.com/multiformats/multibase, tests/leading_zero.csv: a zero byte, then "yes mani !".
const _leadingZero = <List<String>>[
  [
    "base2",
    "00000000001111001011001010111001100100000011011010110000101101110011010010010000000100001"
  ],
  ["base8", "7000745453462015530267151100204"],
  ["base10", "90573277761329450583662625"],
  ["base16", "f00796573206d616e692021"],
  ["base16upper", "F00796573206D616E692021"],
  ["base32", "bab4wk4zanvqw42jaee"],
  ["base32upper", "BAB4WK4ZANVQW42JAEE"],
  ["base32hex", "v01smasp0dlgmsq9044"],
  ["base32hexupper", "V01SMASP0DLGMSQ9044"],
  ["base32pad", "cab4wk4zanvqw42jaee======"],
  ["base32padupper", "CAB4WK4ZANVQW42JAEE======"],
  ["base32hexpad", "t01smasp0dlgmsq9044======"],
  ["base32hexpadupper", "T01SMASP0DLGMSQ9044======"],
  ["base32z", "hybhskh3ypiosh4jyrr"],
  ["base36", "k02lcpzo5yikidynfl"],
  ["base36upper", "K02LCPZO5YIKIDYNFL"],
  ["base58flickr", "Z17Pznk19XTTzBtx"],
  ["base58btc", "z17paNL19xttacUY"],
  ["base64", "mAHllcyBtYW5pICE"],
  ["base64pad", "MAHllcyBtYW5pICE="],
  ["base64url", "uAHllcyBtYW5pICE"],
  ["base64urlpad", "UAHllcyBtYW5pICE="],
];

// github.com/multiformats/multibase, tests/two_leading_zeros.csv: two zero bytes, then "yes mani !".
const _twoLeadingZeros = <List<String>>[
  [
    "base2",
    "0000000000000000001111001011001010111001100100000011011010110000101101110011010010010000000100001"
  ],
  ["base8", "700000171312714403326055632220041"],
  ["base10", "900573277761329450583662625"],
  ["base16", "f0000796573206d616e692021"],
  ["base16upper", "F0000796573206D616E692021"],
  ["base32", "baaahszltebwwc3tjeaqq"],
  ["base32upper", "BAAAHSZLTEBWWC3TJEAQQ"],
  ["base32hex", "v0007ipbj41mm2rj940gg"],
  ["base32hexupper", "V0007IPBJ41MM2RJ940GG"],
  ["base32pad", "caaahszltebwwc3tjeaqq===="],
  ["base32padupper", "CAAAHSZLTEBWWC3TJEAQQ===="],
  ["base32hexpad", "t0007ipbj41mm2rj940gg===="],
  ["base32hexpadupper", "T0007IPBJ41MM2RJ940GG===="],
  ["base32z", "hyyy813murbssn5ujryoo"],
  ["base36", "k002lcpzo5yikidynfl"],
  ["base36upper", "K002LCPZO5YIKIDYNFL"],
  ["base58flickr", "Z117Pznk19XTTzBtx"],
  ["base58btc", "z117paNL19xttacUY"],
  ["base64", "mAAB5ZXMgbWFuaSAh"],
  ["base64pad", "MAAB5ZXMgbWFuaSAh"],
  ["base64url", "uAAB5ZXMgbWFuaSAh"],
  ["base64urlpad", "UAAB5ZXMgbWFuaSAh"],
];

// github.com/multiformats/multibase, tests/case_insensitivity.csv: "hello world", in non-canonical mixed case.
const _caseInsensitivity = <List<String>>[
  ["base16", "f68656c6c6f20776F726C64"],
  ["base16upper", "F68656c6c6f20776F726C64"],
  ["base32", "bnbswy3dpeB3W64TMMQ"],
  ["base32upper", "Bnbswy3dpeB3W64TMMQ"],
  ["base32hex", "vd1imor3f41RMUSJCCG"],
  ["base32hexupper", "Vd1imor3f41RMUSJCCG"],
  ["base32pad", "cnbswy3dpeB3W64TMMQ======"],
  ["base32padupper", "Cnbswy3dpeB3W64TMMQ======"],
  ["base32hexpad", "td1imor3f41RMUSJCCG======"],
  ["base32hexpadupper", "Td1imor3f41RMUSJCCG======"],
  ["base36", "kfUvrsIvVnfRbjWaJo"],
  ["base36upper", "KfUVrSIVVnFRbJWAJo"],
];

Multibase _byCode(String code) =>
    Multibase.values.firstWhere((b) => b.code == code);

/// The bits of [bytes] as a string of `0` and `1`, most significant first.
String _bits(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(2).padLeft(8, '0')).join();

/// Octal in 3-bit groups from the start, the last padded with zero bits:
/// built from the bits, independent of the codec.
String _octal(List<int> bytes) {
  var bits = _bits(bytes);
  if (bits.length % 3 != 0) {
    bits = bits.padRight(bits.length + 3 - bits.length % 3, '0');
  }
  return [
    for (int i = 0; i < bits.length; i += 3)
      int.parse(bits.substring(i, i + 3), radix: 2).toString()
  ].join();
}

/// Decimal of the bytes as one big-endian number, with a `0` for each
/// leading zero byte: built with `BigInt`, independent of the codec.
String _decimal(List<int> bytes) {
  int zeros = 0;
  while (zeros < bytes.length && bytes[zeros] == 0) {
    zeros++;
  }
  if (zeros == bytes.length) return '0' * zeros;
  var n = BigInt.zero;
  for (final b in bytes) {
    n = (n << 8) | BigInt.from(b);
  }
  return '0' * zeros + n.toString();
}

void main() {
  final yesMani = 'yes mani !'.codeUnits;

  group('the multibase table', () {
    test('prefixes and names, in table order', () {
      expect([
        for (final b in Multibase.values) [b.prefix, b.code]
      ], _table);
    });

    test('Multibase.of finds the encoding from the first character', () {
      for (final b in Multibase.values) {
        expect(Multibase.of('${b.prefix}rest'), b);
        expect(Multibase.of(b.prefix), b);
      }
      // reserved (`1`, `Q`, `/`), proquint (`p`), and not in the table
      for (final s in ['', '1', 'Q', '/', 'p', 'x', ' ']) {
        expect(Multibase.of(s), isNull, reason: cvt.jsonEncode(s));
      }
      expect(Multibase.of(String.fromCharCode(0)), isNull);
      expect(Multibase.of(String.fromCharCodes([0xD83D, 0xDE80])), isNull);
    });
  });

  group('encoding <-> decoding', () {
    for (final b in Multibase.values) {
      test(b.code, () {
        for (int n = 0; n < 100; n++) {
          final input = randomBytes(n);
          final text = toMultibase(input, b);
          expect(text.startsWith(b.prefix), isTrue);
          expect(fromMultibase(text), input, reason: '$n: $text');
          expect(b.decode(text), input);
        }
      });
    }
  });

  group('encoding', () {
    void check(List<List<String>> vectors, List<int> input) {
      for (final v in vectors) {
        expect(toMultibase(input, _byCode(v[0])), v[1], reason: v[0]);
      }
    }

    test('official basic vectors', () => check(_basic, yesMani));
    test('official leading zero vectors', () {
      check(_leadingZero, [0, ...yesMani]);
    });
    test('official two leading zeros vectors', () {
      check(_twoLeadingZeros, [0, 0, ...yesMani]);
    });

    test('the vectors cover every encoding but base45', () {
      final covered = {for (final v in _basic) v[0]};
      expect(
        [
          for (final b in Multibase.values)
            if (!covered.contains(b.code)) b
        ],
        [Multibase.base45],
      );
    });

    test('base45 is the Base-45 of RFC 9285', () {
      // RFC 9285, section 4.4: "AB" is "BB8", and "Hello!!" is "%69 VD92EX0"
      expect(toMultibase('AB'.codeUnits, Multibase.base45), 'RBB8');
      expect(
          toMultibase('Hello!!'.codeUnits, Multibase.base45), 'R%69 VD92EX0');
    });

    test('an empty input is the prefix alone', () {
      for (final b in Multibase.values) {
        expect(toMultibase(const [], b), b.prefix);
        expect(fromMultibase(b.prefix), isEmpty);
      }
    });
  });

  group('decoding', () {
    void check(List<List<String>> vectors, List<int> output) {
      for (final v in vectors) {
        expect(fromMultibase(v[1]), output, reason: v[0]);
        expect(Multibase.of(v[1]), _byCode(v[0]), reason: v[0]);
      }
    }

    test('official basic vectors', () => check(_basic, yesMani));
    test('official leading zero vectors', () {
      check(_leadingZero, [0, ...yesMani]);
    });
    test('official two leading zeros vectors', () {
      check(_twoLeadingZeros, [0, 0, ...yesMani]);
    });
    test('official case insensitivity vectors', () {
      check(_caseInsensitivity, 'hello world'.codeUnits);
    });
  });

  group('invalid input', () {
    test('an empty text or an unknown prefix', () {
      for (final s in ['', '1rest', 'Qrest', '/rest', 'prest', 'xrest']) {
        expect(() => fromMultibase(s), throwsFormatException,
            reason: cvt.jsonEncode(s));
        expect(tryFromMultibase(s), isNull);
      }
    });

    test('decode checks its own prefix', () {
      expect(() => Multibase.base16.decode('z7paNL19xttacUY'),
          throwsFormatException);
      expect(() => Multibase.base16.decode(''), throwsFormatException);
    });

    test('padding in an encoding without it', () {
      for (final s in ['vf5in683dc5n6i811=', 'bpfsxgidnmfxgsibb=', 'me===']) {
        expect(() => fromMultibase(s), throwsFormatException, reason: s);
      }
      // the padded twins accept it
      expect(fromMultibase('t01smasp0dlgmsq9044======'), [0, ...yesMani]);
    });

    test('a character outside the encoding', () {
      for (final s in [
        '02',
        '78',
        '9a',
        'fzz',
        'b1',
        'k!',
        'z0',
        'm!',
        'R~',
        'h0',
      ]) {
        expect(() => fromMultibase(s), throwsFormatException, reason: s);
      }
    });
  });

  group('differential', () {
    test('base2, base8, base10, base16 and base64 vs independent models', () {
      for (int n = 0; n < 200; n++) {
        final input = randomBytes(n % 40);
        expect(toMultibase(input, Multibase.base2), '0${_bits(input)}');
        expect(toMultibase(input, Multibase.base8), '7${_octal(input)}');
        expect(toMultibase(input, Multibase.base10), '9${_decimal(input)}');
        expect(toMultibase(input, Multibase.base16),
            'f${input.map((b) => b.toRadixString(16).padLeft(2, '0')).join()}');
        expect(toMultibase(input, Multibase.base64Pad),
            'M${cvt.base64.encode(input)}');
        expect(toMultibase(input, Multibase.base64Url),
            'u${cvt.base64Url.encode(input).replaceAll('=', '')}');
      }
    });

    // The `multibase` package matches the test vectors only for base58btc
    // and base64urlpad: it writes base16, base32 and base64 as one big
    // number, not in RFC 4648 bit groups.
    test('base58btc and base64urlpad vs package:multibase', () {
      for (int n = 0; n < 200; n++) {
        final input = randomBytes(n % 40);
        for (final pair in [
          [Multibase.base58Btc, mb.Multibase.base58btc],
          [Multibase.base64UrlPad, mb.Multibase.base64urlpad],
        ]) {
          final ours = pair[0] as Multibase;
          final want = mb.multibaseEncode(pair[1] as mb.Multibase, input);
          expect(toMultibase(input, ours), want, reason: '$input');
          expect(fromMultibase(want), input, reason: want);
          expect(mb.multibaseDecode(toMultibase(input, ours)), input);
        }
      }
    });

    test('package:multibase differs from RFC 4648 for base16', () {
      // why base16, base32 and base64 are not compared with it
      final input = Uint8List.fromList([5]);
      expect(mb.multibaseEncode(mb.Multibase.base16, input), 'f5');
      expect(toMultibase(input, Multibase.base16), 'f05');
    });
  });
}
