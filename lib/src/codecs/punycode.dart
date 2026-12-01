// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert';
import 'dart:typed_data';

// ignore: constant_identifier_names
const int __ = -1;

// ========================================================
// Punycode Alphabets
// ========================================================

const _punycodeEncoding = <int>[
  0x61, 0x62, 0x63, 0x64, 0x65, 0x66, 0x67, 0x68, //
  0x69, 0x6a, 0x6b, 0x6c, 0x6d, 0x6e, 0x6f, 0x70,
  0x71, 0x72, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78,
  0x79, 0x7a, 0x30, 0x31, 0x32, 0x33, 0x34, 0x35,
  0x36, 0x37, 0x38, 0x39,
];
const _punycodeDecoding = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, __, __, __, __, __, __, __, __, 26, 27, 28, 29, 30, 31, 32, 33, 34,
  35, __, __, __, __, __, __, __, 00, 01, 02, 03, 04, 05, 06, 07, 08, 09, 10,
  11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, __, __, __, __,
  __, __, 00, 01, 02, 03, 04, 05, 06, 07, 08, 09, 10, 11, 12, 13, 14, 15, 16,
  17, 18, 19, 20, 21, 22, 23, 24, 25, __, __, __, __, __, __, __, __, __, __,
];

// ========================================================
// Bootstring (RFC 3492)
// ========================================================

// The Punycode parameters of RFC 3492, section 5: base 36, tmin 1, tmax 26,
// skew 38, damp 700, initial bias 72, and initial n 128.

/// The largest value of the integers of the algorithm: the unsigned 32-bit
/// `maxint` of the RFC 3492 sample implementation. Every value stays at or
/// below it and is computed without bitwise operators, so the results are
/// exact and identical on the web, where integers are doubles.
const int _maxInt = 0xFFFFFFFF;

/// The largest Unicode code point.
const int _maxCodePoint = 0x10FFFF;

/// The ACE prefix of internationalized domain name labels, RFC 3490.
const String _acePrefix = 'xn--';

/// The bias adaptation function, RFC 3492 section 6.1.
int _adapt(int delta, int numPoints, bool first) {
  int k = 0;
  delta = first ? delta ~/ 700 : delta ~/ 2;
  delta += delta ~/ numPoints;
  // ((base - tmin) * tmax) div 2 = 455
  while (delta > 455) {
    delta ~/= 35;
    k += 36;
  }
  return k + (36 * delta) ~/ (delta + 38);
}

/// The threshold of the digit at position [k], clamped to tmin..tmax.
@pragma('vm:prefer-inline')
int _threshold(int k, int bias) =>
    k <= bias ? 1 : (k >= bias + 26 ? 26 : k - bias);

/// Whether [c] separates domain name labels: the full stop and the three
/// dots that RFC 3490 section 3.1 treats as one.
@pragma('vm:prefer-inline')
bool _isDot(int c) => c == 0x2e || c == 0x3002 || c == 0xff0e || c == 0xff61;

/// Writes the Punycode of the code points of [input] from [start] to [end]
/// to [out], RFC 3492 section 6.3.
///
/// Throws a [FormatException] if the input has an unpaired surrogate, or a
/// delta would exceed [_maxInt].
void _encode(String input, int start, int end, StringBuffer out) {
  final cps = Int32List(end - start);
  int i, c, d, j, m, q, k, t, count = 0, b = 0;
  int n = 128, delta = 0, bias = 72, h;

  // Collect the code points; write the basic ones.
  for (i = start; i < end; i++) {
    c = input.codeUnitAt(i);
    if (c >= 0xD800 && c <= 0xDFFF) {
      if (c <= 0xDBFF && i + 1 < end) {
        d = input.codeUnitAt(i + 1);
        if (d >= 0xDC00 && d <= 0xDFFF) {
          cps[count++] = 0x10000 + ((c - 0xD800) << 10) + (d - 0xDC00);
          i++;
          continue;
        }
      }
      throw FormatException('Unpaired surrogate $c at $i');
    }
    cps[count++] = c;
    if (c < 0x80) {
      out.writeCharCode(c);
      b++;
    }
  }
  if (b > 0) {
    out.writeCharCode(0x2d); // '-'
  }

  // Insert the non-basic code points in increasing order.
  for (h = b; h < count;) {
    m = _maxCodePoint;
    for (j = 0; j < count; j++) {
      c = cps[j];
      if (c >= n && c < m) m = c;
    }
    if (m - n > (_maxInt - delta) ~/ (h + 1)) {
      throw FormatException('Overflow: delta above $_maxInt');
    }
    delta += (m - n) * (h + 1);
    n = m;
    for (j = 0; j < count; j++) {
      c = cps[j];
      if (c < n) {
        if (++delta > _maxInt) {
          throw FormatException('Overflow: delta above $_maxInt');
        }
      } else if (c == n) {
        // Write delta as a generalized variable-length integer.
        q = delta;
        for (k = 36;; k += 36) {
          t = _threshold(k, bias);
          if (q < t) break;
          out.writeCharCode(_punycodeEncoding[t + (q - t) % (36 - t)]);
          q = (q - t) ~/ (36 - t);
        }
        out.writeCharCode(_punycodeEncoding[q]);
        bias = _adapt(delta, h + 1, h == b);
        delta = 0;
        h++;
      }
    }
    delta++;
    n++;
  }
}

/// Decodes the Punycode of [input] from [start] to [end] into code points,
/// RFC 3492 section 6.2.
///
/// Throws a [FormatException] if a character before the last delimiter is
/// not ASCII, a character after it is not a digit, the input ends inside a
/// delta, an integer would exceed [_maxInt], or a decoded value is a
/// surrogate or above U+10FFFF.
List<int> _decode(String input, int start, int end) {
  final out = <int>[];
  int p, c, b, k, t, w, digit, oldi, size;
  int n = 128, i = 0, bias = 72;

  // Copy the code points before the last delimiter, if there is one.
  for (b = end - 1; b >= start; b--) {
    if (input.codeUnitAt(b) == 0x2d) break;
  }
  if (b < start) b = start;
  for (p = start; p < b; p++) {
    c = input.codeUnitAt(p);
    if (c >= 0x80) {
      throw FormatException('Invalid character $c at $p');
    }
    out.add(c);
  }

  // The delimiter is consumed only after at least one basic code point.
  for (p = b > start ? b + 1 : start; p < end;) {
    oldi = i;
    w = 1;
    for (k = 36;; k += 36) {
      if (p >= end) {
        throw FormatException('Incomplete input: missing digit at $p');
      }
      c = input.codeUnitAt(p);
      digit = c < _punycodeDecoding.length ? _punycodeDecoding[c] : -1;
      if (digit < 0) {
        throw FormatException('Invalid character $c at $p');
      }
      if (digit > (_maxInt - i) ~/ w) {
        throw FormatException('Overflow at $p: integer above $_maxInt');
      }
      p++;
      i += digit * w;
      t = _threshold(k, bias);
      if (digit < t) break;
      // RFC 3492 also fails here when w would exceed maxint, which can not
      // happen with these parameters: bias is at most 204, and for every
      // bias up to that the check above fails first. (Were it to happen, w
      // is still exact on the web, and a next digit above 0 fails above.)
      w *= 36 - t;
    }
    size = out.length + 1;
    bias = _adapt(i - oldi, size, oldi == 0);
    // n never decreases, so a value above U+10FFFF can not recover.
    if (i ~/ size > _maxCodePoint - n) {
      throw FormatException('Invalid code point at $p: above U+10FFFF');
    }
    n += i ~/ size;
    i %= size;
    if (n >= 0xD800 && n <= 0xDFFF) {
      throw FormatException('Invalid code point $n at $p: a surrogate');
    }
    out.insert(i++, n);
  }
  return out;
}

/// Writes each label of the domain name [input] to [out]: as it is if it is
/// ASCII, and otherwise as the ACE prefix `xn--` and its Punycode.
void _encodeDomain(String input, StringBuffer out) {
  final int n = input.length;
  int i, c, start = 0;
  bool ascii = true;
  for (i = 0; i <= n; i++) {
    c = i < n ? input.codeUnitAt(i) : 0x2e;
    if (_isDot(c)) {
      if (start > 0) out.writeCharCode(0x2e);
      if (ascii) {
        out.write(input.substring(start, i));
      } else {
        out.write(_acePrefix);
        _encode(input, start, i, out);
      }
      start = i + 1;
      ascii = true;
    } else if (c >= 0x80) {
      ascii = false;
    }
  }
}

/// Writes each label of the domain name [input] to [out]: decoded if it
/// starts with the ACE prefix `xn--` (in any case), and as it is otherwise.
///
/// Throws a [FormatException] if [input] is not ASCII, a label with the ACE
/// prefix is not valid Punycode, or it decodes to ASCII only: such a label
/// would be encoded without the prefix, RFC 3490 section 4.
void _decodeDomain(String input, StringBuffer out) {
  final int n = input.length;
  int i, j, c, start = 0;
  List<int> label;
  for (i = 0; i <= n; i++) {
    c = i < n ? input.codeUnitAt(i) : 0x2e;
    if (c >= 0x80) {
      throw FormatException('Invalid character $c at $i');
    }
    if (c != 0x2e) continue;
    if (start > 0) out.writeCharCode(0x2e);
    if (i - start >= 4 &&
        (input.codeUnitAt(start) | 0x20) == 0x78 && // x
        (input.codeUnitAt(start + 1) | 0x20) == 0x6e && // n
        input.codeUnitAt(start + 2) == 0x2d &&
        input.codeUnitAt(start + 3) == 0x2d) {
      label = _decode(input, start + 4, i);
      for (j = 0; j < label.length; j++) {
        if (label[j] >= 0x80) break;
      }
      if (j == label.length) {
        throw FormatException('Invalid label at $start: decodes to ASCII');
      }
      out.write(String.fromCharCodes(label));
    } else {
      out.write(input.substring(start, i));
    }
    start = i + 1;
  }
}

// ========================================================
// Punycode Codec
// ========================================================

class _PunycodeEncoder extends Converter<String, String> {
  final bool domain;

  const _PunycodeEncoder(this.domain);

  /// Throws:
  /// - [FormatException] if the [input] has an unpaired surrogate, or is so
  ///   long that a delta would exceed 32 bits.
  @override
  String convert(String input) {
    final out = StringBuffer();
    if (domain) {
      _encodeDomain(input, out);
    } else {
      _encode(input, 0, input.length, out);
    }
    return out.toString();
  }
}

class _PunycodeDecoder extends Converter<String, String> {
  final bool domain;

  const _PunycodeDecoder(this.domain);

  /// Throws:
  /// - [FormatException] if the [input] is not valid Punycode: a character
  ///   before the last `-` is not ASCII, a character after it is not a digit,
  ///   it ends inside a number, a number exceeds 32 bits, or it decodes to a
  ///   surrogate or a value above U+10FFFF.
  @override
  String convert(String input) {
    if (domain) {
      final out = StringBuffer();
      _decodeDomain(input, out);
      return out.toString();
    }
    return String.fromCharCodes(_decode(input, 0, input.length));
  }
}

/// Encodes a Unicode string as [Punycode][rfc3492], and decodes it back.
///
/// Punycode is the Bootstring encoding of RFC 3492 that internationalized
/// domain names use. It writes the ASCII characters of a string first, then a
/// `-` if there were any, then the positions and values of the other
/// characters as numbers in base 36 with the digits:
/// ```
/// abcdefghijklmnopqrstuvwxyz0123456789
/// ```
///
/// The output digits are lowercase, and decoding accepts both cases. The
/// ASCII characters keep their case. Mixed-case annotation (RFC 3492,
/// appendix A) is not written, and is ignored when decoding.
///
/// The instances are [standard], for a single string, and [domain], for the
/// labels of a domain name with the `xn--` prefix.
///
/// [rfc3492]: https://www.rfc-editor.org/rfc/rfc3492
class PunycodeCodec extends Codec<String, String> {
  @override
  final Converter<String, String> encoder;

  @override
  final Converter<String, String> decoder;

  const PunycodeCodec._({
    required this.encoder,
    required this.decoder,
  });

  /// Codec instance for Punycode as defined in [RFC 3492][rfc3492], applied
  /// to the whole string, without a prefix: `bücher` encodes to `bcher-kva`.
  ///
  /// [rfc3492]: https://www.rfc-editor.org/rfc/rfc3492
  static const PunycodeCodec standard = PunycodeCodec._(
    encoder: _PunycodeEncoder(false),
    decoder: _PunycodeDecoder(false),
  );

  /// Codec instance for domain names, as the ToASCII and ToUnicode
  /// operations of [IDNA][rfc3490] apply Punycode: each label that is not
  /// ASCII is encoded with the prefix `xn--`, and the others are kept as
  /// they are. `münchen.de` encodes to `xn--mnchen-3ya.de`.
  ///
  /// Labels are separated by `.`, and when encoding also by `。` (U+3002),
  /// `．` (U+FF0E) and `｡` (U+FF61), which are written as `.`. Decoding
  /// rejects a non-ASCII input, and a label with the prefix that decodes to
  /// ASCII only.
  ///
  /// This is not a full IDNA implementation: it does not map or normalize
  /// the labels (Nameprep, [UTS #46][uts46]), such as converting them to
  /// lowercase, nor check their characters or lengths.
  ///
  /// [rfc3490]: https://www.rfc-editor.org/rfc/rfc3490
  /// [uts46]: https://www.unicode.org/reports/tr46/
  static const PunycodeCodec domain = PunycodeCodec._(
    encoder: _PunycodeEncoder(true),
    decoder: _PunycodeDecoder(true),
  );
}
