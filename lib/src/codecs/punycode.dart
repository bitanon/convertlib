// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' show Codec, Converter;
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

const int _mask32 = 0xFFFFFFFF;

/// The largest Unicode code point.
const int _maxCodePoint = 0x10FFFF;

/// The most digits of one delta: every digit after the first divides it by
/// at least 36 - tmax = 10, and a delta is below 2^32 < 10^10.
const int _maxDigits = 11;

/// The most characters of a label with the ACE prefix `xn--`: a DNS label
/// has at most 63 octets ([RFC 1034, section 3.1][rfc1034]), which ToASCII
/// checks ([RFC 3490, section 4.1][rfc3490], step 8). It also bounds the
/// time Punycode takes, which grows with the square of the length.
///
/// [rfc1034]: https://www.rfc-editor.org/rfc/rfc1034#section-3.1
/// [rfc3490]: https://www.rfc-editor.org/rfc/rfc3490#section-4.1
const int _maxLabel = 63;

/// Whether [c] is one of the three dots other than `.` that
/// [RFC 3490, section 3.1][rfc3490] treats as a full stop: U+3002, U+FF0E
/// and U+FF61.
///
/// [rfc3490]: https://www.rfc-editor.org/rfc/rfc3490#section-3.1
@pragma('vm:prefer-inline')
bool _isOtherDot(int c) => c == 0x3002 || c == 0xff0e || c == 0xff61;

/// The bias adaptation function, RFC 3492 section 6.1.
int _adapt(int delta, int numPoints, bool first) {
  int k = 0;
  delta = first ? delta ~/ 700 : delta ~/ 2;
  delta += delta ~/ numPoints;
  // ((base - tmin) * tmax) div 2 = 455
  for (; delta > 455; k += 36) {
    delta ~/= 35;
  }
  return k + (36 * delta) ~/ (delta + 38);
}

/// The state of one encoding: the output, and a scratch list for the code
/// points of the label being encoded.
///
/// The output is ASCII, so it is a [Uint8List]: the VM makes a string from
/// one with a copy, but from a [Uint16List] one code unit at a time, many
/// times slower.
class _Encoding {
  /// The number of characters written to [out].
  int pos = 0;

  /// The output characters; the first [pos] of them are written.
  Uint8List out;

  /// The code points of the current label.
  Int32List cps;

  _Encoding(int size, int label)
      : out = Uint8List(size),
        cps = Int32List(label);
}

/// The state of one decoding: the output as UTF-16, and a scratch list for
/// the code points of the label being decoded.
class _Decoding {
  /// The number of code units written to [out].
  int pos = 0;

  /// The output code units; the first [pos] of them are written.
  Uint16List out;

  /// The code points of the current label.
  Int32List cps;

  _Decoding(int size, int label)
      : out = Uint16List(size),
        cps = Int32List(label);
}

/// Returns a copy of the first [pos] characters of [out], with room for [n]
/// more after them.
@pragma('vm:prefer-inline')
Uint8List _grow8(Uint8List out, int pos, int n) =>
    Uint8List(2 * out.length + n)..setRange(0, pos, out);

/// Returns a copy of the first [pos] code units of [out], with room for [n]
/// more after them.
@pragma('vm:prefer-inline')
Uint16List _grow16(Uint16List out, int pos, int n) =>
    Uint16List(2 * out.length + n)..setRange(0, pos, out);

/// Writes the Punycode of the code points of [input] from [start] to [end]
/// to [s], RFC 3492 section 6.3. The caller reserves room in [s] for the
/// basic code points and the delimiter: `end - start + 1` characters.
///
/// Throws a [FormatException] if the input has an unpaired surrogate, or a
/// delta would exceed [_mask32].
// In range: [cps] holds at least end - start code points, more than the
// units give. [out] has the room the caller reserves for the basic code
// points and the delimiter, and grows to [_maxDigits] more before each
// delta: each digit divides it by at least 10, so a delta up to [_mask32]
// takes at most 11. Each digit, below 36, indexes the table of 36.
@pragma('vm:unsafe:no-bounds-checks')
void _encode(String input, int start, int end, _Encoding s) {
  int i, c, d, j, q, r, k, t, count = 0, b = 0;
  int n = 128, m = _maxCodePoint, delta = 0, bias = 72, h;
  Int32List cps = s.cps;
  Uint8List out = s.out;
  int pos = s.pos;
  if (cps.length < end - start) {
    cps = s.cps = Int32List(end - start);
  }

  // Collect the code points, write the basic ones, and find the smallest
  // non-basic one.
  for (i = start; i < end; i++) {
    c = input.codeUnitAt(i);
    if (c < 0x80) {
      out[pos++] = c;
      cps[count++] = c;
      b++;
      continue;
    }
    if (c >= 0xD800 && c <= 0xDFFF) {
      if (c <= 0xDBFF && i + 1 < end) {
        d = input.codeUnitAt(i + 1);
        if (d >= 0xDC00 && d <= 0xDFFF) {
          c = 0x10000 + ((c - 0xD800) << 10) + (d - 0xDC00);
          i++;
        }
      }
      if (c < 0x10000) {
        throw FormatException('Unpaired surrogate at $i');
      }
    }
    cps[count++] = c;
    if (c < m) m = c;
  }
  if (b > 0) {
    out[pos++] = 0x2d; // '-'
  }

  // Insert the non-basic code points in increasing order. Each pass also
  // finds m, the smallest code point above n, for the next one.
  for (h = b; h < count;) {
    if (m - n > (_mask32 - delta) ~/ (h + 1)) {
      throw FormatException('Overflow: delta above $_mask32');
    }
    delta += (m - n) * (h + 1);
    n = m;
    m = _maxCodePoint;
    for (j = 0; j < count; j++) {
      c = cps[j];
      if (c < n) {
        if (++delta > _mask32) {
          throw FormatException('Overflow: delta above $_mask32');
        }
      } else if (c == n) {
        if (pos + _maxDigits > out.length) {
          out = _grow8(out, pos, _maxDigits);
        }
        // Write delta as a generalized variable-length integer. The digit
        // t + (q - t) % (36 - t) is q - r * (36 - t).
        q = delta;
        for (k = 36;; k += 36) {
          t = k <= bias ? 1 : (k >= bias + 26 ? 26 : k - bias);
          if (q < t) break;
          d = 36 - t;
          r = (q - t) ~/ d;
          out[pos++] = _punycodeEncoding[q - r * d];
          q = r;
        }
        out[pos++] = _punycodeEncoding[q];
        bias = _adapt(delta, h + 1, h == b);
        delta = 0;
        h++;
      } else if (c < m) {
        m = c;
      }
    }
    delta++;
    n++;
  }
  s.out = out;
  s.pos = pos;
}

/// Decodes the Punycode of [input] from [start] to [end], and writes it to
/// [s] as UTF-16, RFC 3492 section 6.2. Returns the number of non-basic code
/// points.
///
/// Throws a [FormatException] if a character before the last delimiter is
/// not ASCII, a character after it is not a digit, the input ends inside a
/// delta, an integer would exceed [_mask32], or a decoded value is a
/// surrogate or above U+10FFFF.
// In range: [cps] holds at least end - start code points, and each code
// point takes at least one character, so an insertion at [len] fits; [i] is
// below len + 1 after the division. [out] grows to 2 units per code point
// first, and a code unit indexes the decoding table only below its length.
@pragma('vm:unsafe:no-bounds-checks')
int _decode(String input, int start, int end, _Decoding s) {
  int p, c, b, j, k, t, w, digit, oldi, size, len, basic;
  int n = 128, i = 0, bias = 72;
  // Every code point takes at least one character of the input.
  Int32List cps = s.cps;
  if (cps.length < end - start) {
    cps = s.cps = Int32List(end - start);
  }

  // Copy the code points before the last delimiter, if there is one.
  for (b = end - 1; b >= start; b--) {
    if (input.codeUnitAt(b) == 0x2d) break;
  }
  if (b < start) b = start;
  for (p = start; p < b; p++) {
    c = input.codeUnitAt(p);
    if (c >= 0x80) {
      throw FormatException('Invalid character at $p');
    }
    cps[p - start] = c;
  }
  len = basic = b - start;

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
        throw FormatException('Invalid character at $p');
      }
      if (digit > (_mask32 - i) ~/ w) {
        throw FormatException('Overflow at $p: integer above $_mask32');
      }
      p++;
      i += digit * w;
      t = k <= bias ? 1 : (k >= bias + 26 ? 26 : k - bias);
      if (digit < t) break;
      // RFC 3492 also fails here when w would exceed maxint, which can not
      // happen with these parameters: bias is at most 204, and for every
      // bias up to that the check above fails first. (Were it to happen, w
      // is still exact on the web, and a next digit above 0 fails above.)
      w *= 36 - t;
    }
    size = len + 1;
    bias = _adapt(i - oldi, size, oldi == 0);
    // n never decreases, so a value above U+10FFFF can not recover.
    t = i ~/ size;
    if (t > _maxCodePoint - n) {
      throw FormatException('Invalid code point at $p: above U+10FFFF');
    }
    n += t;
    i -= t * size;
    if (n >= 0xD800 && n <= 0xDFFF) {
      throw FormatException('Invalid code point at $p: a surrogate');
    }
    for (j = len; j > i; j--) {
      cps[j] = cps[j - 1];
    }
    cps[i++] = n;
    len++;
  }

  // Write the code points as UTF-16.
  Uint16List out = s.out;
  int pos = s.pos;
  if (pos + 2 * len > out.length) {
    out = _grow16(out, pos, 2 * len);
  }
  for (j = 0; j < len; j++) {
    c = cps[j];
    if (c < 0x10000) {
      out[pos++] = c;
    } else {
      c -= 0x10000;
      out[pos++] = 0xD800 + (c >>> 10);
      out[pos++] = 0xDC00 + (c & 0x3FF);
    }
  }
  s.out = out;
  s.pos = pos;
  return len - basic;
}

/// Writes each label of the domain name [input] to [s]: as it is if it is
/// ASCII, and otherwise as the ACE prefix `xn--` and its Punycode.
///
/// Throws a [FormatException] if a label with the prefix would be longer
/// than [_maxLabel] characters.
// In range: before each label, [out] grows to hold a dot, the ACE prefix
// and the label with its delimiter, i - start + 6, which [_encode] expects;
// reads stay below [n].
@pragma('vm:unsafe:no-bounds-checks')
void _encodeDomain(String input, _Encoding s) {
  final int n = input.length;
  int i, j, c, pos, start = 0;
  bool ascii = true;
  Uint8List out;
  for (i = 0; i <= n; i++) {
    if (i < n) {
      c = input.codeUnitAt(i);
      if (c != 0x2e) {
        if (c < 0x80) continue;
        if (!_isOtherDot(c)) {
          ascii = false;
          continue;
        }
      }
    }
    // Room for a dot, the ACE prefix, and the label from start to i with
    // the delimiter, as _encode expects.
    out = s.out;
    pos = s.pos;
    if (pos + i - start + 6 > out.length) {
      out = s.out = _grow8(out, pos, i - start + 6);
    }
    if (start > 0) out[pos++] = 0x2e;
    if (ascii) {
      for (j = start; j < i; j++) {
        out[pos++] = input.codeUnitAt(j);
      }
      s.pos = pos;
    } else {
      // Each code point, at most 2 code units, takes at least 1 character:
      // a longer label can not fit, and is not encoded at all.
      if (i - start > 2 * (_maxLabel - 4)) {
        throw FormatException(
            'Invalid label at $start: encodes to more than $_maxLabel characters');
      }
      out[pos++] = 0x78; // x
      out[pos++] = 0x6e; // n
      out[pos++] = 0x2d; // -
      out[pos++] = 0x2d; // -
      s.pos = pos;
      _encode(input, start, i, s);
      if (s.pos - pos + 4 > _maxLabel) {
        throw FormatException(
            'Invalid label at $start: encodes to more than $_maxLabel characters');
      }
    }
    start = i + 1;
    ascii = true;
  }
}

/// Writes each label of the domain name [input] to [s]: decoded if it
/// starts with the ACE prefix `xn--` (in any case), and as it is otherwise.
///
/// Throws a [FormatException] if [input] is not ASCII, or a label with the
/// ACE prefix is longer than [_maxLabel] characters, is not valid Punycode,
/// or decodes to ASCII only, which would be encoded without the prefix (RFC
/// 3490, section 4), or to one of the dots of [_isOtherDot], which would
/// split it into two labels.
// In range: before each label, [out] grows to hold a dot and the label,
// i - start + 1, and [_decode] grows it itself; `s.out` is read below
// `s.pos`, and the prefix only in a label of at least 4 characters.
@pragma('vm:unsafe:no-bounds-checks')
void _decodeDomain(String input, _Decoding s) {
  final int n = input.length;
  int i, j, c, pos, start = 0;
  Uint16List out;
  for (i = 0; i <= n; i++) {
    if (i < n) {
      c = input.codeUnitAt(i);
      if (c >= 0x80) {
        throw FormatException('Invalid character at $i');
      }
      if (c != 0x2e) continue;
    }
    out = s.out;
    pos = s.pos;
    if (pos + i - start + 1 > out.length) {
      out = s.out = _grow16(out, pos, i - start + 1);
    }
    if (start > 0) {
      out[pos++] = 0x2e;
    }
    if (i - start >= 4 &&
        (input.codeUnitAt(start) | 0x20) == 0x78 && // x
        (input.codeUnitAt(start + 1) | 0x20) == 0x6e && // n
        input.codeUnitAt(start + 2) == 0x2d &&
        input.codeUnitAt(start + 3) == 0x2d) {
      if (i - start > _maxLabel) {
        throw FormatException(
            'Invalid label at $start: more than $_maxLabel characters');
      }
      s.pos = pos;
      if (_decode(input, start + 4, i, s) == 0) {
        throw FormatException('Invalid label at $start: decodes to ASCII');
      }
      for (j = pos; j < s.pos; j++) {
        c = s.out[j];
        if (_isOtherDot(c)) {
          throw FormatException('Invalid label at $start: decodes to a dot');
        }
      }
    } else {
      for (j = start; j < i; j++) {
        out[pos++] = input.codeUnitAt(j);
      }
      s.pos = pos;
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
  ///   long that a delta would exceed 32 bits. If [domain], also if a label
  ///   would be longer than 63 characters with the prefix `xn--`.
  @override
  String convert(String input) {
    final s = _Encoding(input.length + 16, domain ? 64 : 0);
    if (domain) {
      _encodeDomain(input, s);
    } else {
      _encode(input, 0, input.length, s);
    }
    return String.fromCharCodes(s.out, 0, s.pos);
  }
}

class _PunycodeDecoder extends Converter<String, String> {
  final bool domain;

  const _PunycodeDecoder(this.domain);

  /// Throws:
  /// - [FormatException] if the [input] is not valid Punycode: a character
  ///   before the last `-` is not ASCII, a character after it is not a digit,
  ///   it ends inside a number, a number exceeds 32 bits, or it decodes to a
  ///   surrogate or a value above U+10FFFF. If [domain], also if a label with
  ///   the prefix `xn--` is longer than 63 characters, or decodes to ASCII
  ///   only or to text with a dot.
  @override
  String convert(String input) {
    final s = _Decoding(input.length + 16, domain ? 64 : 0);
    if (domain) {
      _decodeDomain(input, s);
    } else {
      _decode(input, 0, input.length, s);
    }
    return String.fromCharCodes(s.out, 0, s.pos);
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
///
/// {@category Text encodings}
final class PunycodeCodec extends Codec<String, String> {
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
  /// Its time grows with the square of the length, and this instance has
  /// no length limit: 100,000 characters take seconds. Limit the length of
  /// untrusted input, or use [domain], which limits each label.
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
  /// `．` (U+FF0E) and `｡` (U+FF61), which are written as `.`. A label with
  /// the prefix has at most 63 characters, the limit of a DNS label.
  /// Decoding rejects a non-ASCII input, and a label with the prefix that
  /// decodes to ASCII only or to text with one of those three dots, which
  /// would read as two labels.
  ///
  /// This is not a full IDNA implementation: it does not map or normalize
  /// the labels (Nameprep, [UTS #46][uts46]), such as converting them to
  /// lowercase, nor check their characters, nor the length of ASCII labels
  /// and of the whole name.
  ///
  /// [rfc3490]: https://www.rfc-editor.org/rfc/rfc3490
  /// [uts46]: https://www.unicode.org/reports/tr46/
  static const PunycodeCodec domain = PunycodeCodec._(
    encoder: _PunycodeEncoder(true),
    decoder: _PunycodeDecoder(true),
  );
}
