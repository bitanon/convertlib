import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import './utils.dart';

// Expected values: the test vectors of BIP-173 and BIP-350 (vendored below;
// no Dart package or Python standard module implements Bech32), the NIP-19
// examples for Nostr keys, and the reference checksum of BIP-173 in
// `_refEncode`, transcribed with its five conditional XORs instead of the
// codec's lookup table.

const _alphabet = 'qpzry9x8gf2tvdw0s3jn54khce6mua7l';

// BIP-173 and BIP-350, "Test vectors".
const _validBech32 = [
  'A12UEL5L',
  'a12uel5l',
  'an83characterlonghumanreadablepartthatcontainsthenumber1andtheexcludedcharactersbio1tt5tgs',
  'abcdef1qpzry9x8gf2tvdw0s3jn54khce6mua7lmqqqxw',
  '11qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqc8247j',
  'split1checkupstagehandshakeupstreamerranterredcaperred2y9e3w',
  '?1ezyfcl',
];
const _validBech32m = [
  'A1LQFN3A',
  'a1lqfn3a',
  'an83characterlonghumanreadablepartthatcontainsthetheexcludedcharactersbioandnumber11sg7hg6',
  'abcdef1l7aum6echk45nj3s0wdvt2fg8x9yrzpqzd3ryx',
  '11llllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllludsr8',
  'split1checkupstagehandshakeupstreamerranterredcaperredlc445v',
  '?1v759aa',
];
// Each with the reason this codec gives.
const _invalidBech32 = {
  '\x201nwldj5': 'Invalid character 32 at 0',
  '\x7f1axkwrx': 'Invalid character 127 at 0',
  '\x801eym55h': 'Invalid character 128 at 0',
  'an84characterslonghumanreadablepartthatcontainsthenumber1andtheexcludedcharactersbio1569pvx':
      'Invalid length 91: above 90',
  'pzry9x0s0muk': 'Missing separator 1',
  '1pzry9x0s0muk': 'Empty human-readable part',
  'x1b4n0q5v': 'Invalid character 98 at 2',
  'li1dgmt3': 'Invalid checksum: shorter than 6 characters',
  'de1lg7wt\xff': 'Invalid character 255 at 8',
  'A1G7SGD8': 'Invalid checksum',
  '10a06t8': 'Empty human-readable part',
  '1qzzfhee': 'Empty human-readable part',
};
const _invalidBech32m = {
  '\x201xj0phk': 'Invalid character 32 at 0',
  '\x7f1g6xzxy': 'Invalid character 127 at 0',
  '\x801vctc34': 'Invalid character 128 at 0',
  'an84characterslonghumanreadablepartthatcontainsthetheexcludedcharactersbioandnumber11d6pts4':
      'Invalid length 91: above 90',
  'qyrz8wqd2c9m': 'Missing separator 1',
  '1qyrz8wqd2c9m': 'Empty human-readable part',
  'y1b0jsk6g': 'Invalid character 98 at 2',
  'lt1igcx5c0': 'Invalid character 105 at 3',
  'in1muywd': 'Invalid checksum: shorter than 6 characters',
  'mm1crxm3i': 'Invalid character 105 at 8',
  'au1s5cgom': 'Invalid character 111 at 7',
  'M1VUXWEZ': 'Invalid checksum',
  '16plkw9': 'Empty human-readable part',
  '1p2gdwpf': 'Empty human-readable part',
};
// Address and scriptPubKey: the version (0, or 0x50 + version), the program
// length, and the program.
const _validSegwit = {
  'BC1QW508D6QEJXTDG4Y5R3ZARVARY0C5XW7KV8F3T4':
      '0014751e76e8199196d454941c45d1b3a323f1433bd6',
  'tb1qrp33g0q5c5txsp9arysrx4k6zdkfs4nce4xj0gdcccefvpysxf3q0sl5k7':
      '00201863143c14c5166804bd19203356da136c985678cd4d27a1b8c6329604903262',
  'bc1pw508d6qejxtdg4y5r3zarvary0c5xw7kw508d6qejxtdg4y5r3zarvary0c5xw7kt5nd6y':
      '5128751e76e8199196d454941c45d1b3a323f1433bd6751e76e8199196d454941c45d1b3a323f1433bd6',
  'BC1SW50QGDZ25J': '6002751e',
  'bc1zw508d6qejxtdg4y5r3zarvaryvaxxpcs':
      '5210751e76e8199196d454941c45d1b3a323',
  'tb1qqqqqp399et2xygdj5xreqhjjvcmzhxw4aywxecjdzew6hylgvsesrxh6hy':
      '0020000000c4a5cad46221b2a187905e5266362b99d5e91c6ce24d165dab93e86433',
  'tb1pqqqqp399et2xygdj5xreqhjjvcmzhxw4aywxecjdzew6hylgvsesf3hn0c':
      '5120000000c4a5cad46221b2a187905e5266362b99d5e91c6ce24d165dab93e86433',
  'bc1p0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7vqzk5jj0':
      '512079be667ef9dcbbac55a06295ce870b07029bfcdb2dce28d959f2815b16f81798',
};
// Each with the BIP's reason, and this codec's message.
const _invalidSegwit = {
  // Invalid human-readable part (checked with hrp: 'bc' or 'tb').
  'tc1p0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7vq5zuyut':
      'Invalid human-readable part: tc',
  // Invalid checksum (Bech32 instead of Bech32m).
  'bc1p0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7vqh2y7hd':
      'Invalid checksum for version 1',
  'tb1z0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7vqglt7rf':
      'Invalid checksum for version 2',
  'BC1S0XLXVLHEMJA6C4DQV22UAPCTQUPFHLXM9H8Z3K2E72Q4K9HCZ7VQ54WELL':
      'Invalid checksum for version 16',
  // Invalid checksum (Bech32m instead of Bech32).
  'bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kemeawh':
      'Invalid checksum for version 0',
  'tb1q0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7vq24jc47':
      'Invalid checksum for version 0',
  // Invalid character in checksum.
  'bc1p38j9r5y49hruaue7wxjce0updqjuyyx0kh56v8s25huc6995vvpql3jow4':
      'Invalid character 111 at 59',
  // Invalid witness version.
  'BC130XLXVLHEMJA6C4DQV22UAPCTQUPFHLXM9H8Z3K2E72Q4K9HCZ7VQ7ZWS8R':
      'Invalid version: not between 0 and 16',
  // Invalid program length (1 byte).
  'bc1pw5dgrnzv': 'Invalid program: length not between 2 and 40',
  // Invalid program length (41 bytes).
  'bc1p0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7v8n0nx0muaewav253zgeav':
      'Invalid program: length not between 2 and 40',
  // Invalid program length for witness version 0 (per BIP141).
  'BC1QR508D6QEJXTDG4Y5R3ZARVARYV98GJ9P':
      'Invalid program: length not 20 or 32 for version 0',
  // Mixed case.
  'tb1p0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7vq47Zagq':
      'Invalid case: both lowercase and uppercase',
  // Zero padding of more than 4 bits.
  'bc1p0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7v07qwwzcrf':
      'Invalid padding: 6 bits',
  // Non-zero padding in 8-to-5 conversion.
  'tb1p0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7vpggkg4j':
      'Invalid padding: not zero',
  // Empty data section.
  'bc1gmk9yu': 'Invalid data: empty',
};

// NIP-19: a public and a private key.
const _nostr = {
  'npub180cvv07tjdrrgpa0j7j7tmnyl2yr6yr7l8j4s3evf6u64th6gkwsyjh6w6':
      '3bf0c63fcb93463407af97a5e5ee64fa883d107ef9e558472c4eb9aaaefa459d',
  'nsec1vl029mgpspedva04g90vltkh6fvh240zqtv9k0t9af8935ke9laqsnlfe5':
      '67dea2ed018072d675f5415ecfaed7d2597555e202d85b3d65ea4e58d2d92ffa',
};

List<int> _hex(String s) => List.generate(
    s.length ~/ 2, (i) => int.parse(s.substring(2 * i, 2 * i + 2), radix: 16));

String _toHex(List<int> b) =>
    b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

List<int> _scriptPubKey(SegwitAddress a) =>
    [a.version == 0 ? 0 : 0x50 + a.version, a.program.length, ...a.program];

// BIP-173, "Checksum": the reference `bech32_polymod`, `bech32_hrp_expand`
// and `bech32_create_checksum`.
const _generators = [
  0x3b6a57b2,
  0x26508e6d,
  0x1ea119fa,
  0x3d4233dd,
  0x2a1462b3
];

int _refPolymod(List<int> values) {
  int chk = 1;
  for (final v in values) {
    final b = chk >> 25;
    chk = (chk & 0x1ffffff) << 5 ^ v;
    for (int i = 0; i < 5; i++) {
      if ((b >> i) & 1 == 1) chk ^= _generators[i];
    }
  }
  return chk;
}

String _refEncode(String hrp, List<int> words, int constant) {
  final expanded = [
    ...hrp.codeUnits.map((c) => c >> 5),
    0,
    ...hrp.codeUnits.map((c) => c & 31),
  ];
  final p = _refPolymod([...expanded, ...words, 0, 0, 0, 0, 0, 0]) ^ constant;
  final checksum = List.generate(6, (i) => (p >> (5 * (5 - i))) & 31);
  return '${hrp}1${[...words, ...checksum].map((w) => _alphabet[w]).join()}';
}

// BIP-173, `convertbits(data, 8, 5)`: regroups bytes into 5-bit words.
List<int> _refWords(List<int> bytes) {
  final out = <int>[];
  int acc = 0, bits = 0;
  for (final b in bytes) {
    acc = (acc << 8) | b;
    bits += 8;
    while (bits >= 5) {
      bits -= 5;
      out.add((acc >> bits) & 31);
    }
  }
  if (bits > 0) out.add((acc << (5 - bits)) & 31);
  return out;
}

void main() {
  group('Test bech32', () {
    test('parameter overrides', () {
      final b = [1, 2, 3];
      final s = toBech32('a', b);
      final sm = toBech32('a', b, m: true);
      expect(s, isNot(sm));
      expect(toBech32('a', b, m: true, codec: Bech32Codec.bech32), s);
      expect(toBech32('a', b, codec: Bech32Codec.bech32m), sm);
      expect(fromBech32(s, m: true, codec: Bech32Codec.bech32).bytes, b);
      expect(fromBech32(sm, codec: Bech32Codec.bech32m).bytes, b);
      expect(fromBech32(sm, m: true).bytes, b);
      expect(tryFromBech32(sm), isNull);
      expect(tryFromBech32(sm, m: true)!.bytes, b);
      expect(tryFromBech32(s, codec: Bech32Codec.lightning)!.bytes, b);
      expect(toSegwitAddress('bc', 1, [1, 2], codec: SegwitCodec.standard),
          toSegwitAddress('bc', 1, [1, 2]));
    });

    group('encoding <-> decoding', () {
      for (final e in {
        'bech32': Bech32Codec.bech32,
        'bech32m': Bech32Codec.bech32m,
        'lightning': Bech32Codec.lightning,
      }.entries) {
        test('${e.key} bytes', () {
          for (int i = 0; i < 50; ++i) {
            final b = randomBytes(i);
            final s = toBech32('hrp', b, codec: e.value);
            expect(s.length, 3 + 1 + (i * 8 + 4) ~/ 5 + 6);
            final d = fromBech32(s, codec: e.value);
            expect(d.hrp, 'hrp');
            expect(d.bytes, equals(b), reason: s);
            expect(fromBech32(s.toUpperCase(), codec: e.value).bytes, b);
          }
        });
        test('${e.key} words', () {
          for (int i = 0; i < 80; ++i) {
            final w = randomNumbers(i, stop: 31);
            final s = e.value.encoder.convert(Bech32Data('x', w));
            expect(e.value.decoder.convert(s).words, equals(w), reason: s);
          }
        });
      }
      test('lightning beyond 90 characters', () {
        final b = randomBytes(300);
        final s = toBech32('lnbc', b, codec: Bech32Codec.lightning);
        expect(s.length, greaterThan(90));
        expect(fromBech32(s, codec: Bech32Codec.lightning).bytes, b);
      });
      test('segwit', () {
        for (int v = 0; v <= 16; v++) {
          for (final n in v == 0 ? [20, 32] : [2, 3, 20, 31, 32, 40]) {
            final p = randomBytes(n);
            final s = toSegwitAddress('bc', v, p);
            final a = fromSegwitAddress(s, hrp: 'bc');
            expect(a.hrp, 'bc');
            expect(a.version, v);
            expect(a.program, equals(p), reason: s);
          }
        }
      });
    });

    group('encoding', () {
      for (final s in [..._validBech32, ..._validBech32m]) {
        test('re-encodes $s', () {
          final m = _validBech32m.contains(s);
          final d = fromBech32(s, m: m);
          final codec = m ? Bech32Codec.bech32m : Bech32Codec.bech32;
          expect(codec.encoder.convert(d), s.toLowerCase());
        });
      }
      _nostr.forEach((s, h) {
        test('NIP-19 ${s.substring(0, 4)}', () {
          expect(toBech32(s.substring(0, 4), _hex(h)), s);
        });
      });
      _validSegwit.forEach((s, spk) {
        test('segwit $s', () {
          final b = _hex(spk);
          final v = b[0] == 0 ? 0 : b[0] - 0x50;
          expect(toSegwitAddress(s.substring(0, 2), v, b.sublist(2)),
              s.toLowerCase());
        });
      });
      test('empty data and the smallest strings', () {
        expect(toBech32('a', []), 'a12uel5l');
        expect(toBech32('a', [], m: true), 'a1lqfn3a');
      });
      test('writes the human-readable part in lowercase', () {
        expect(toBech32('A', []), 'a12uel5l');
        expect(fromBech32('A12UEL5L').hrp, 'a');
      });
      test('uses only the low 8 bits of each byte', () {
        expect(toBech32('a', [0x101, -1]), toBech32('a', [1, 255]));
      });
      test('Bech32Data.fromBytes pads with zero bits', () {
        expect(Bech32Data.fromBytes('a', [0xFF]).words, [31, 28]);
        expect(Bech32Data.fromBytes('a', [0xFF, 0xFF]).words, [31, 31, 31, 16]);
        expect(Bech32Data.fromBytes('a', []).words, isEmpty);
      });
    });

    group('decoding', () {
      for (final s in _validBech32) {
        test('bech32 $s', () {
          expect(fromBech32(s).hrp,
              s.substring(0, s.lastIndexOf('1')).toLowerCase());
          expect(tryFromBech32(s, m: true), isNull);
        });
      }
      for (final s in _validBech32m) {
        test('bech32m $s', () {
          expect(fromBech32(s, m: true).hrp,
              s.substring(0, s.lastIndexOf('1')).toLowerCase());
          expect(tryFromBech32(s), isNull);
        });
      }
      test('the words of abcdef1qpzry9x8...', () {
        // BIP-173: the data part is every character of the alphabet, in
        // order.
        final d = fromBech32('abcdef1qpzry9x8gf2tvdw0s3jn54khce6mua7lmqqqxw');
        expect(d.hrp, 'abcdef');
        expect(d.words, List.generate(32, (i) => i));
      });
      _nostr.forEach((s, h) {
        test('NIP-19 ${s.substring(0, 4)}', () {
          final d = fromBech32(s);
          expect(d.hrp, s.substring(0, 4));
          expect(_toHex(d.bytes), h);
        });
      });
      _validSegwit.forEach((s, spk) {
        test('segwit $s', () {
          final a = fromSegwitAddress(s);
          expect(_toHex(_scriptPubKey(a)), spk);
          expect(a.hrp, s.substring(0, 2).toLowerCase());
          expect(fromSegwitAddress(s, hrp: a.hrp.toUpperCase()).version,
              a.version);
        });
      });
    });

    group('invalid input', () {
      void rejects(Object? Function() f, String message) {
        expect(
          f,
          throwsA(isA<FormatException>()
              .having((e) => e.message, 'message', message)),
        );
      }

      _invalidBech32.forEach((s, why) {
        test('bech32 ${s.codeUnits.take(12)}', () {
          rejects(() => fromBech32(s), why);
          expect(tryFromBech32(s), isNull);
        });
      });
      _invalidBech32m.forEach((s, why) {
        test('bech32m ${s.codeUnits.take(12)}', () {
          rejects(() => fromBech32(s, m: true), why);
          expect(tryFromBech32(s, m: true), isNull);
        });
      });
      _invalidSegwit.forEach((s, why) {
        test('segwit $s', () {
          final hrp = s.startsWith('tc') ? 'tb' : null;
          rejects(() => fromSegwitAddress(s, hrp: hrp), why);
          expect(tryFromSegwitAddress(s, hrp: hrp), isNull);
        });
      });
      test('a character above 126 in the data part', () {
        rejects(() => fromBech32('a1Āuel5l'), 'Invalid character 256 at 2');
      });
      test('the wrong network prefix', () {
        rejects(
            () => fromSegwitAddress(
                'bc1p0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7vqzk5jj0',
                hrp: 'tb'),
            'Invalid human-readable part: bc');
      });
      test('Bech32Data.bytes padding and values', () {
        // 3 words = 15 bits: 1 byte, and 7 bits of padding.
        rejects(
            () => Bech32Data('a', [0, 0, 0]).bytes, 'Invalid padding: 7 bits');
        rejects(
            () => Bech32Data('a', [31, 30]).bytes, 'Invalid padding: not zero');
        rejects(() => Bech32Data('a', [32]).bytes,
            'Invalid value 32 at 0: not 5 bits');
        rejects(() => Bech32Data('a', [-1]).bytes,
            'Invalid value -1 at 0: not 5 bits');
        expect(Bech32Data('a', [31, 28]).bytes, [0xFF]);
      });
      test('encoding rejects bad arguments', () {
        const c = Bech32Codec.bech32;
        expect(() => toBech32('', []), throwsArgumentError);
        expect(() => toBech32('a b', []), throwsArgumentError);
        expect(() => toBech32('a\u007f', []), throwsArgumentError);
        expect(() => c.encoder.convert(Bech32Data('a', [32])),
            throwsArgumentError);
        expect(() => c.encoder.convert(Bech32Data('a', [-1])),
            throwsArgumentError);
        // 1 + 1 + 82 + 6 = 90 characters fit; one more word does not.
        expect(
            c.encoder.convert(Bech32Data('a', List.filled(82, 0))).length, 90);
        expect(() => c.encoder.convert(Bech32Data('a', List.filled(83, 0))),
            throwsArgumentError);
        expect(() => toSegwitAddress('bc', 17, List.filled(20, 0)),
            throwsArgumentError);
        expect(() => toSegwitAddress('bc', -1, List.filled(20, 0)),
            throwsArgumentError);
        expect(() => toSegwitAddress('bc', 0, List.filled(21, 0)),
            throwsArgumentError);
        expect(() => toSegwitAddress('bc', 1, [0]), throwsArgumentError);
        expect(() => toSegwitAddress('bc', 1, List.filled(41, 0)),
            throwsArgumentError);
        expect(() => toSegwitAddress('', 1, [0, 0]), throwsArgumentError);
      });
    });

    group('differential', () {
      // About 25,000 checksum steps, each indexing the codec's polymod table
      // by 5 bits of state: all 32 entries are compared with the generators.
      test('every word vs the alphabet string', () {
        final s = Bech32Codec.bech32.encoder
            .convert(Bech32Data('a', List.generate(32, (i) => i)));
        expect(s.substring(2, 34), _alphabet);
      });
      test('random input vs the BIP-173 reference', () {
        for (int i = 0; i < 300; i++) {
          final b = randomBytes(i % 40);
          final hrp = String.fromCharCodes(
                  randomNumbers(1 + i % 10, stop: 93).map((x) => 33 + x))
              .toLowerCase();
          final w = _refWords(b);
          expect(toBech32(hrp, b), _refEncode(hrp, w, 1), reason: '$hrp $b');
          expect(toBech32(hrp, b, m: true), _refEncode(hrp, w, 0x2bc830a3),
              reason: '$hrp $b');
          expect(fromBech32(_refEncode(hrp, w, 1)).bytes, b);
        }
      });
      test('Uint8List and List<int> data agree', () {
        final b = randomBytes(40);
        expect(toBech32('a', b), toBech32('a', b.toList()));
        expect(toBech32('a', Uint8List(0)), 'a12uel5l');
      });
    });
  });
}
