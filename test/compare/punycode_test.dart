// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Punycode against outside references: other packages, dart:convert and
// dart:core, or the spec's own algorithm written out.

import 'dart:math';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'fuzz.dart';

const _alphabet = 'abcdefghijklmnopqrstuvwxyz0123456789';

// RFC 3492, appendix C "Punycode sample implementation": `punycode_encode`
// and `punycode_decode`, transcribed without case flags. `maxint` is the
// unsigned 32-bit maximum; null stands for a failure.
const int _maxint = 0xFFFFFFFF;

int _adapt(int delta, int numpoints, bool firsttime) {
  int k;
  delta = firsttime ? delta ~/ 700 : delta ~/ 2;
  delta += delta ~/ numpoints;
  for (k = 0; delta > ((36 - 1) * 26) ~/ 2; k += 36) {
    delta ~/= 36 - 1;
  }
  return k + (36 - 1 + 1) * delta ~/ (delta + 38);
}

// encode_digit: 0..25 map to a..z, 26..35 map to 0..9.
int _encodeDigit(int d) => d + 22 + (d < 26 ? 75 : 0);

// decode_digit: the digit value of a code point, or 36 if it has none.
int _decodeDigit(int cp) => cp >= 48 && cp - 48 < 10
    ? cp - 22
    : cp >= 65 && cp - 65 < 26
        ? cp - 65
        : cp >= 97 && cp - 97 < 26
            ? cp - 97
            : 36;

String? _refEncode(List<int> input) {
  int n = 0x80, delta = 0, bias = 72, h, b, j, m, q, k, t;
  final output = <int>[];
  for (j = 0; j < input.length; ++j) {
    if (input[j] < 0x80) output.add(input[j]);
  }
  h = b = output.length;
  if (b > 0) output.add(0x2D);
  while (h < input.length) {
    m = _maxint;
    for (j = 0; j < input.length; ++j) {
      if (input[j] >= n && input[j] < m) m = input[j];
    }
    if (m - n > (_maxint - delta) ~/ (h + 1)) return null;
    delta += (m - n) * (h + 1);
    n = m;
    for (j = 0; j < input.length; ++j) {
      if (input[j] < n) {
        if (++delta > _maxint) return null;
      }
      if (input[j] == n) {
        q = delta;
        for (k = 36;; k += 36) {
          t = k <= bias
              ? 1
              : k >= bias + 26
                  ? 26
                  : k - bias;
          if (q < t) break;
          output.add(_encodeDigit(t + (q - t) % (36 - t)));
          q = (q - t) ~/ (36 - t);
        }
        output.add(_encodeDigit(q));
        bias = _adapt(delta, h + 1, h == b);
        delta = 0;
        ++h;
      }
    }
    ++delta;
    ++n;
  }
  return String.fromCharCodes(output);
}

List<int>? _refDecode(String input) {
  int n = 0x80, i = 0, bias = 72, b, j, inp, oldi, w, k, digit, t;
  final output = <int>[];
  b = 0;
  for (j = 0; j < input.length; ++j) {
    if (input.codeUnitAt(j) == 0x2D) b = j;
  }
  for (j = 0; j < b; ++j) {
    if (input.codeUnitAt(j) >= 0x80) return null;
    output.add(input.codeUnitAt(j));
  }
  for (inp = b > 0 ? b + 1 : 0; inp < input.length;) {
    oldi = i;
    w = 1;
    for (k = 36;; k += 36) {
      if (inp >= input.length) return null;
      digit = _decodeDigit(input.codeUnitAt(inp++));
      if (digit >= 36) return null;
      if (digit > (_maxint - i) ~/ w) return null;
      i += digit * w;
      t = k <= bias
          ? 1
          : k >= bias + 26
              ? 26
              : k - bias;
      if (digit < t) break;
      if (w > _maxint ~/ (36 - t)) return null;
      w *= (36 - t);
    }
    bias = _adapt(i - oldi, output.length + 1, oldi == 0);
    if (i ~/ (output.length + 1) > _maxint - n) return null;
    n += i ~/ (output.length + 1);
    i %= (output.length + 1);
    output.insert(i++, n);
  }
  return output;
}

/// Random code points: ASCII (with `-`) half of the time, so that the basic
/// part, the delimiter and the deltas all vary.
List<int> _mixed(Random rng, int n) => List.generate(n, (_) {
      if (rng.nextBool()) return rng.nextInt(0x80);
      for (;;) {
        final c = 0x80 + rng.nextInt(0x110000 - 0x80);
        if (c < 0xD800 || c > 0xDFFF) return c;
      }
    });

void main() {
  group('Punycode vs references, random inputs (seed=$seed)', () {
    final rng = seeded();

    // RFC 3492, appendix C: no package implements Punycode, so the
    // `punycode_encode` of the sample implementation (no case flags; the
    // inputs are too short to overflow).
    test('punycode vs the RFC 3492 sample encoder', () {
      int adapt(int delta, int numpoints, bool firsttime) {
        int k = 0;
        delta = firsttime ? delta ~/ 700 : delta ~/ 2;
        delta += delta ~/ numpoints;
        for (; delta > ((36 - 1) * 26) ~/ 2; k += 36) {
          delta ~/= 36 - 1;
        }
        return k + (36 - 1 + 1) * delta ~/ (delta + 38);
      }

      int digit(int d) => d + 22 + (d < 26 ? 75 : 0);

      String ref(List<int> input) {
        int n = 0x80, delta = 0, bias = 72, h, b, m, q, k, t;
        final out = [...input.where((c) => c < 0x80)];
        h = b = out.length;
        if (b > 0) out.add(0x2D);
        while (h < input.length) {
          m = input.where((c) => c >= n).reduce(min);
          delta += (m - n) * (h + 1);
          n = m;
          for (final c in input) {
            if (c < n) ++delta;
            if (c != n) continue;
            q = delta;
            for (k = 36;; k += 36) {
              t = k <= bias
                  ? 1
                  : k >= bias + 26
                      ? 26
                      : k - bias;
              if (q < t) break;
              out.add(digit(t + (q - t) % (36 - t)));
              q = (q - t) ~/ (36 - t);
            }
            out.add(digit(q));
            bias = adapt(delta, h + 1, h == b);
            delta = 0;
            ++h;
          }
          ++delta;
          ++n;
        }
        return String.fromCharCodes(out);
      }

      for (int i = 0; i < rounds; ++i) {
        final cps = rndCodePoints(rng, rng.nextInt(30))
            .map((c) => rng.nextBool() ? c % 0x80 : c)
            .toList();
        final s = String.fromCharCodes(cps), want = ref(cps);
        expect(toPunycode(s), want, reason: 'round=$i input=$cps');
        expect(fromPunycode(want), s, reason: 'round=$i');
        expect(fromPunycode(want.toUpperCase()).toLowerCase(), s.toLowerCase(),
            reason: 'round=$i');
      }
    });
  });

  group('Punycode vs references, fixed inputs', () {
    // RFC 3492, section 5: a-z are 0 to 25 and 0-9 are 26 to 35. The first
    // delta of U+0080 + v is v, so its first digit is digit v.
    test('every digit vs the alphabet string', () {
      final s = String.fromCharCodes(List.generate(
          36, (v) => toPunycode(String.fromCharCode(0x80 + v)).codeUnitAt(0)));
      expect(s, _alphabet);
    });
    test('random input vs the RFC 3492 reference', () {
      final rng = Random();
      for (int i = 0; i < 300; ++i) {
        final cps = _mixed(rng, rng.nextInt(40));
        final want = _refEncode(cps)!;
        final s = String.fromCharCodes(cps);
        expect(toPunycode(s), want, reason: '$cps');
        expect(fromPunycode(want), s, reason: want);
        expect(_refDecode(want), cps, reason: want);
      }
    });
    test('random strings vs the RFC 3492 reference decoder', () {
      // Random digit strings: both accept or both reject, and agree when
      // they accept (the reference allows surrogates; this codec not).
      final rng = Random();
      const chars = 'abcdefghijklmnopqrstuvwxyzABZ0123456789-';
      for (int i = 0; i < 2000; ++i) {
        final s = String.fromCharCodes(List.generate(rng.nextInt(12),
            (_) => chars.codeUnitAt(rng.nextInt(chars.length))));
        final want = _refDecode(s);
        final valid = want != null &&
            want.every((c) => c <= 0x10FFFF && (c < 0xD800 || c > 0xDFFF));
        final got = tryFromPunycode(s);
        expect(got, valid ? String.fromCharCodes(want) : isNull, reason: s);
      }
    });
  });
}
