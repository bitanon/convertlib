// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'fixtures/bech32_vectors.dart';

import 'utils.dart';

// Expected values: the test vectors of BIP-173 and BIP-350 (vendored below;
// no Dart package or Python standard module implements Bech32), the NIP-19
// examples for Nostr keys, and the reference checksum of BIP-173 in
// `_refEncode`, transcribed with its five conditional XORs instead of the
// codec's lookup table.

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

void main() {
  group('Bech32 encoding known answers', () {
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
    bech32ValidSegwit.forEach((s, spk) {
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

  group('Bech32 decoding known answers', () {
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
    bech32ValidSegwit.forEach((s, spk) {
      test('segwit $s', () {
        final a = fromSegwitAddress(s);
        expect(_toHex(_scriptPubKey(a)), spk);
        expect(a.hrp, s.substring(0, 2).toLowerCase());
        expect(
            fromSegwitAddress(s, hrp: a.hrp.toUpperCase()).version, a.version);
      });
    });
  });

  group('Bech32 alphabet matches the spec', () {
    // The data part of the words 0 to 31 is the alphabet. Expected string:
    // BIP-173, "Bech32".
    test('bech32', () {
      final s = Bech32Codec.bech32.encoder
          .convert(Bech32Data('a', List.generate(32, (i) => i)));
      expect(s.substring(2, 34), 'qpzry9x8gf2tvdw0s3jn54khce6mua7l');
    });
  });

  group('Bech32 round trip', () {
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

  group('Bech32 paths agree', () {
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
  });

  group('Bech32 rejection', () {
    void rejects(Object? Function() f, String message) {
      expect(
        f,
        throwsWith<FormatException>('FormatException: $message'),
      );
    }

    bech32InvalidBech32.forEach((s, why) {
      test('bech32 ${s.codeUnits.take(12)}', () {
        rejects(() => fromBech32(s), why);
        expect(tryFromBech32(s), isNull);
      });
    });
    bech32InvalidBech32m.forEach((s, why) {
      test('bech32m ${s.codeUnits.take(12)}', () {
        rejects(() => fromBech32(s, m: true), why);
        expect(tryFromBech32(s, m: true), isNull);
      });
    });
    bech32InvalidSegwit.forEach((s, why) {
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
      expect(
          () => toBech32('', []),
          throwsWith<ArgumentError>(
              'Invalid argument (hrp): must not be empty: ""'));
      expect(
          () => toBech32('a b', []),
          throwsWith<ArgumentError>(
              'Invalid argument (hrp): invalid character 32 at 1: "a b"'));
      expect(
          () => toBech32('a\u007f', []),
          throwsWith<ArgumentError>(
              'Invalid argument (hrp): invalid character 127 at 1: "a\u007F"'));
      expect(
          () => c.encoder.convert(Bech32Data('a', [32])),
          throwsWith<ArgumentError>(
              'Invalid argument (words[0]): not a 5-bit value: 32'));
      expect(
          () => c.encoder.convert(Bech32Data('a', [-1])),
          throwsWith<ArgumentError>(
              'Invalid argument (words[0]): not a 5-bit value: -1'));
      // 1 + 1 + 82 + 6 = 90 characters fit; one more word does not.
      expect(c.encoder.convert(Bech32Data('a', List.filled(82, 0))).length, 90);
      expect(
          () => c.encoder.convert(Bech32Data('a', List.filled(83, 0))),
          throwsWith<ArgumentError>(
              'Invalid argument (words): too long: 91 characters, above 90: 83'));
      expect(
          () => toSegwitAddress('bc', 17, List.filled(20, 0)),
          throwsWith<ArgumentError>(
              'Invalid argument (version): not between 0 and 16: 17'));
      expect(
          () => toSegwitAddress('bc', -1, List.filled(20, 0)),
          throwsWith<ArgumentError>(
              'Invalid argument (version): not between 0 and 16: -1'));
      expect(
          () => toSegwitAddress('bc', 0, List.filled(21, 0)),
          throwsWith<ArgumentError>(
              'Invalid argument (program): length not 20 or 32 for version 0: 21'));
      expect(
          () => toSegwitAddress('bc', 1, [0]),
          throwsWith<ArgumentError>(
              'Invalid argument (program): length not between 2 and 40: 1'));
      expect(
          () => toSegwitAddress('bc', 1, List.filled(41, 0)),
          throwsWith<ArgumentError>(
              'Invalid argument (program): length not between 2 and 40: 41'));
      expect(
          () => toSegwitAddress('', 1, [0, 0]),
          throwsWith<ArgumentError>(
              'Invalid argument (hrp): must not be empty: ""'));
    });
  });
}
