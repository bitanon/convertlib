// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Multibase against outside references: other packages, dart:convert and
// dart:core, or the spec's own algorithm written out.

import 'dart:convert' as cvt;
import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import '../utils.dart';
import 'fuzz.dart';
import 'package:multibase/multibase.dart' as mb;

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
  group('Multibase vs references, random inputs (seed=$seed)', () {
    final rng = seeded();

    test('multibase base8 and base10 vs bit strings and BigInt', () {
      for (int i = 0; i < rounds; ++i) {
        final b = rndBytes(rng, rng.nextInt(40));
        final bits = b.map((x) => x.toRadixString(2).padLeft(8, '0')).join();
        final padded = bits.padRight((bits.length + 2) ~/ 3 * 3, '0');
        final octal = [
          for (int k = 0; k < padded.length; k += 3)
            int.parse(padded.substring(k, k + 3), radix: 2)
        ].join();
        int zeros = 0;
        while (zeros < b.length && b[zeros] == 0) {
          zeros++;
        }
        final rest = b.sublist(zeros);
        final decimal = '0' * zeros +
            (rest.isEmpty
                ? ''
                : BigInt.parse(hexRef(rest), radix: 16).toString());
        expect(toMultibase(b, Multibase.base8), '7$octal', reason: 'round=$i');
        expect(toMultibase(b, Multibase.base10), '9$decimal',
            reason: 'round=$i');
        expect(fromMultibase('7$octal'), b, reason: 'round=$i');
        expect(fromMultibase('9$decimal'), b, reason: 'round=$i');
      }
    });
  });

  group('Multibase vs references, fixed inputs', () {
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
