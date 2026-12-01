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
  const radixes = [2, 3, 7, 10, 16, 36, 58, 62, 64, 85, 128, 200, 255];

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
        }
      });

      test('all 0xFF and all zeros', () {
        for (final n in [1, 2, 3, 4, 5, 31, 32, 33, 100]) {
          final ff = Uint8List(n)..fillRange(0, n, 0xFF);
          expect(encoder.convert(ff), referenceDigits(ff, radix));
          expect(decoder.convert(encoder.convert(ff)), ff);
          expect(encoder.convert(Uint8List(n)), List.filled(n, 0));
          expect(decoder.convert(List.filled(n, 0)), Uint8List(n));
        }
      });

      test('digit radix is out of range', () {
        expect(() => decoder.convert([radix]), throwsFormatException);
      });
    });
  }

  test('a table entry of -1 is not a digit', () {
    final decoder = RadixDecoder(bits: 2, alphabet: [0, -1, 1], radix: 2);
    expect(decoder.convert([2, 0, 2]), [5]); // binary 101
    expect(() => decoder.convert([2, 1]), throwsFormatException);
  });
}
