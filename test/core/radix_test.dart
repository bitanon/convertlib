// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import '../utils.dart';

// RadixEncoder/RadixDecoder in any radix, checked against BigInt: the digits
// of the big-endian number, after one zero digit per leading zero byte.
// Identity alphabets keep the digits readable: digit d is character code d.

List<int> referenceDigits(List<int> bytes, int radix) {
  int z = 0;
  while (z < bytes.length && bytes[z] == 0) {
    z++;
  }
  var v = BigInt.zero;
  for (final b in bytes) {
    v = (v << 8) | BigInt.from(b);
  }
  final r = BigInt.from(radix);
  final digits = <int>[];
  for (; v > BigInt.zero; v ~/= r) {
    digits.add((v % r).toInt());
  }
  return [...List.filled(z, 0), ...digits.reversed];
}

void main() {
  // Every power of two has no slack in the buffer size estimates.
  const radixes = [2, 3, 7, 10, 16, 36, 58, 62, 64, 85, 128, 200, 255, 256];

  for (final radix in radixes) {
    group('radix $radix', () {
      final identity = List<int>.generate(radix, (i) => i);
      final encoder = RadixEncoder(bits: 8, alphabet: identity);
      final decoder = RadixDecoder(bits: 8, alphabet: identity, radix: radix);

      test('random bytes match BigInt and roundtrip', () {
        for (int n = 0; n < 80; n++) {
          final b = randomBytes(n);
          if (n % 4 == 0) b.fillRange(0, n ~/ 4, 0);
          final digits = encoder.convert(b);
          expect(digits, referenceDigits(b, radix), reason: '$b');
          expect(decoder.convert(digits), b, reason: '$b');
          expect(decoder.decode(String.fromCharCodes(digits)), b, reason: '$b');
        }
      });

      test('all 0xFF and all zeros', () {
        for (final n in [1, 2, 3, 4, 5, 31, 32, 33, 100]) {
          final ff = Uint8List(n)..fillRange(0, n, 0xFF);
          expect(encoder.convert(ff), referenceDigits(ff, radix));
          expect(decoder.convert(encoder.convert(ff)), ff);
          expect(encoder.convert(Uint8List(n)), List.filled(n, 0));
          expect(decoder.convert(List.filled(n, 0)), Uint8List(n));
          expect(decoder.decode('\x00' * n), Uint8List(n));
          expect(decoder.decode(String.fromCharCodes(encoder.convert(ff))), ff);
        }
      });

      test('digit radix is out of range', () {
        expect(
            () => decoder.convert([radix]),
            throwsWith<FormatException>(
                'FormatException: Invalid character $radix at 0'));
        expect(
            () => decoder.decode(String.fromCharCode(radix)),
            throwsWith<FormatException>(
                'FormatException: Invalid character $radix at 0'));
      });

      // The decoder reads several groups of digits a pass; a bad digit is
      // reported at its own position in any of them.
      test('invalid digit at every position', () {
        for (int p = 0; p < 100; p++) {
          final digits = List<int>.filled(100, 1)..[p] = radix;
          expect(
            () => decoder.convert(digits),
            throwsWith<FormatException>(
                'FormatException: Invalid character $radix at $p'),
          );
          expect(
            () => decoder.decode(String.fromCharCodes(digits)),
            throwsWith<FormatException>(
                'FormatException: Invalid character $radix at $p'),
          );
        }
      });

      // A table value of [radix] or more is not a digit either, in any of
      // the groups.
      test('table value radix at every position', () {
        final wide =
            RadixDecoder(bits: 8, alphabet: [...identity, radix], radix: radix);
        for (int p = 0; p < 100; p++) {
          final digits = List<int>.filled(100, 1)..[p] = radix;
          expect(
            () => wide.convert(digits),
            throwsWith<FormatException>(
                'FormatException: Invalid character $radix at $p'),
          );
          expect(
            () => wide.decode(String.fromCharCodes(digits)),
            throwsWith<FormatException>(
                'FormatException: Invalid character $radix at $p'),
          );
        }
      });
    });
  }

  // With fewer than 2 digits there is no positional number: the loop that
  // sizes a limb multiplied by the radix until a limit and never ended. Above
  // 256, the encoder can only repeat bytes, and a radix of 2^32 made the
  // decoder's loop wrap to 0 and never end.
  test('a radix outside 2 to 256 throws instead of hanging', () {
    for (final n in [0, 1, 257]) {
      expect(
          () => RadixEncoder(bits: 1, alphabet: List.filled(n, 0x30))
              .convert([1]),
          throwsWith<ArgumentError>('Invalid argument (alphabet): '
              'should have 2 to 256 characters: $n'),
          reason: '$n');
    }
    for (final radix in [-1, 0, 1, 257, 0x80000000, 0x100000000]) {
      expect(
          () => RadixDecoder(bits: 1, alphabet: [0], radix: radix)
              .convert([0x30]),
          throwsWith<ArgumentError>(
              'Invalid argument (radix): should be between 2 to 256: $radix'),
          reason: '$radix');
      expect(
          () => RadixDecoder(bits: 1, alphabet: [0], radix: radix).decode('0'),
          throwsWith<ArgumentError>(
              'Invalid argument (radix): should be between 2 to 256: $radix'),
          reason: '$radix');
    }
  });

  test('a table entry of -1 is not a digit', () {
    final decoder = RadixDecoder(bits: 2, alphabet: [0, -1, 1], radix: 2);
    expect(decoder.convert([2, 0, 2]), [5]); // binary 101
    expect(decoder.decode('\x02\x00\x02'), [5]);
    expect(
        () => decoder.convert([2, 1]),
        throwsWith<FormatException>(
            'FormatException: Invalid character 1 at 1'));
    expect(
        () => decoder.decode('\x02\x01'),
        throwsWith<FormatException>(
            'FormatException: Invalid character 1 at 1'));
  });

  // On the VM and wasm, the encoder estimates each limb's quotient by a
  // multiplication, which can come out one too low, and then fixes the
  // remainder. These inputs need that fix in both steps of a pass, in
  // Base-58's specialized path and in the generic one.
  test('quotient estimate one too low', () {
    // Bytes (a * i + b) & 0xFF, as the search for them generated them.
    final inputs = {
      58: List.generate(9, (i) => (0x70 * i + 0x8c) & 0xFF),
      36: List.generate(13, (i) => (0x67 * i + 0xc0) & 0xFF),
    };
    inputs.forEach((radix, b) {
      final identity = List<int>.generate(radix, (i) => i);
      final encoder = RadixEncoder(bits: 8, alphabet: identity);
      final decoder = RadixDecoder(bits: 8, alphabet: identity, radix: radix);
      final digits = encoder.convert(b);
      expect(digits, referenceDigits(b, radix), reason: 'radix $radix');
      expect(decoder.convert(digits), b, reason: 'radix $radix');
      expect(decoder.decode(String.fromCharCodes(digits)), b,
          reason: 'radix $radix');
    });
  });
}
