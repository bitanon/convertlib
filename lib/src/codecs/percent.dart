// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import '../core/byte.dart';
import '../core/chunked.dart';
import '../core/codec.dart';

// ignore: constant_identifier_names
const int __ = -1;

const int _percent = 0x25; // %
const int _plus = 0x2b; // +
const int _space = 0x20;

// ========================================================
// Percent-Encoding Alphabets
// ========================================================

const _percentHexEncoding = <int>[
  0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, //
  0x38, 0x39, 0x41, 0x42, 0x43, 0x44, 0x45, 0x46,
];
const _percentHexDecoding = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, __, __, __, __, __, __, __, __, 00, 01, 02, 03, 04, 05, 06, 07, 08,
  09, __, __, __, __, __, __, __, 10, 11, 12, 13, 14, 15, __, __, __, __, __,
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, 10, 11, 12, 13, 14, 15, __, __, __, __, __, __, __, __, __, __, __,
];
const _percentUnreservedStandard = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, __, __, __, __, __, 62, 63, __, 52, 53, 54, 55, 56, 57, 58, 59, 60,
  61, __, __, __, __, __, __, __, 00, 01, 02, 03, 04, 05, 06, 07, 08, 09, 10,
  11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, __, __, __, __,
  64, __, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42,
  43, 44, 45, 46, 47, 48, 49, 50, 51, __, __, __, 65, __, __, __, __, __, __,
];
const _percentUnreservedComponent = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, 66, __, __, __, __,
  __, 67, 68, 69, 70, __, __, 62, 63, __, 52, 53, 54, 55, 56, 57, 58, 59, 60,
  61, __, __, __, __, __, __, __, 00, 01, 02, 03, 04, 05, 06, 07, 08, 09, 10,
  11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, __, __, __, __,
  64, __, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42,
  43, 44, 45, 46, 47, 48, 49, 50, 51, __, __, __, 65, __, __, __, __, __, __,
];

// ========================================================
// Percent-Encoding Converters
// ========================================================

/// Writes each byte that is in the [unreserved] table as its ASCII character,
/// a space as `+` if [plus] is true, and every other byte as `%` followed by
/// its two uppercase hexadecimal digits.
class _PercentEncoder extends ByteEncoder {
  /// A value of 0 or more for each unreserved character, indexed by its
  /// ASCII code, or `__` (-1) if the character is percent-encoded.
  final List<int> unreserved;

  /// Whether a space is written as `+`.
  final bool plus;

  const _PercentEncoder(this.unreserved, this.plus) : super(bits: 7);

  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      ChunkedSink(this, sink);

  @override
  Uint8List convert(List<int> input) {
    const hex = _percentHexEncoding;
    final table = unreserved;
    final int n = input.length, tlen = table.length;
    int i, b, p = 0, m = n;
    for (i = 0; i < n; i++) {
      b = input[i] & 0xFF;
      if ((b >= tlen || table[b] < 0) && (b != _space || !plus)) {
        m += 2;
      }
    }
    final out = Uint8List(m);
    for (i = 0; i < n; i++) {
      b = input[i] & 0xFF;
      if (b < tlen && table[b] >= 0) {
        out[p++] = b;
      } else if (b == _space && plus) {
        out[p++] = _plus;
      } else {
        out[p] = _percent;
        out[p + 1] = hex[b >>> 4];
        out[p + 2] = hex[b & 15];
        p += 3;
      }
    }
    return out;
  }
}

/// Writes each `%` followed by two hexadecimal digits, in either case, as the
/// byte they encode, a `+` as a space if [plus] is true, and every other
/// ASCII character as its code.
class _PercentDecoder extends ByteDecoder {
  /// Whether a `+` is read as a space.
  final bool plus;

  const _PercentDecoder(this.plus) : super(bits: 7);

  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      _PercentSink(this, sink);

  /// Throws:
  /// - [FormatException] if the [encoded] input has a character outside
  ///   ASCII, or a `%` that is not followed by two hexadecimal digits.
  @override
  Uint8List convert(List<int> encoded) {
    const hex = _percentHexDecoding;
    final int n = encoded.length, hlen = hex.length;
    int i, x, x1, x2, p = 0, m = n;
    // The first pass validates the input and counts the output bytes, so the
    // second can write them without checks.
    for (i = 0; i < n; i++) {
      x = encoded[i];
      if (x == _percent) {
        if (i + 2 >= n) {
          throw FormatException('Truncated escape at $i');
        }
        x1 = encoded[i + 1];
        x2 = encoded[i + 2];
        if (x1 < 0 ||
            x1 >= hlen ||
            x2 < 0 ||
            x2 >= hlen ||
            hex[x1] < 0 ||
            hex[x2] < 0) {
          throw FormatException('Invalid escape at $i');
        }
        i += 2;
        m -= 2;
      } else if (x < 0 || x > 0x7F) {
        throw FormatException('Invalid character at $i');
      }
    }
    final out = Uint8List(m);
    for (i = 0; i < n; i++, p++) {
      x = encoded[i];
      if (x == _percent) {
        out[p] = (hex[encoded[i + 1]] << 4) | hex[encoded[i + 2]];
        i += 2;
      } else if (x == _plus && plus) {
        out[p] = _space;
      } else {
        out[p] = x;
      }
    }
    return out;
  }

  /// [convert], reading the code units of the [String] directly.
  @override
  Uint8List decode(String input) {
    const hex = _percentHexDecoding;
    final int n = input.length, hlen = hex.length;
    int i, x, x1, x2, p = 0, m = n;
    // The first pass validates the input and counts the output bytes, so the
    // second can write them without checks.
    for (i = 0; i < n; i++) {
      x = input.codeUnitAt(i);
      if (x == _percent) {
        if (i + 2 >= n) {
          throw FormatException('Truncated escape at $i');
        }
        x1 = input.codeUnitAt(i + 1);
        x2 = input.codeUnitAt(i + 2);
        if (x1 >= hlen || x2 >= hlen || hex[x1] < 0 || hex[x2] < 0) {
          throw FormatException('Invalid escape at $i');
        }
        i += 2;
        m -= 2;
      } else if (x > 0x7F) {
        throw FormatException('Invalid character at $i');
      }
    }
    final out = Uint8List(m);
    for (i = 0; i < n; i++, p++) {
      x = input.codeUnitAt(i);
      if (x == _percent) {
        out[p] =
            (hex[input.codeUnitAt(i + 1)] << 4) | hex[input.codeUnitAt(i + 2)];
        i += 2;
      } else if (x == _plus && plus) {
        out[p] = _space;
      } else {
        out[p] = x;
      }
    }
    return out;
  }
}

/// The sink of a chunked percent-decoding, which holds back an escape that
/// is cut by the end of a chunk.
class _PercentSink extends ChunkedSink {
  _PercentSink(super.converter, super.sink);

  @override
  @pragma('vm:prefer-inline')
  int split(List<int> data) {
    final n = data.length;
    if (n > 0 && data[n - 1] == _percent) return n - 1;
    if (n > 1 && data[n - 2] == _percent) return n - 2;
    return n;
  }
}

// ========================================================
// Percent-Encoding Codec
// ========================================================

/// Encodes an 8-bit integer sequence with percent-encoding, and decodes it
/// back, as [RFC 3986, section 2.1][rfc3986] describes.
///
/// Each byte that is an unreserved character is written as that character,
/// and every other byte as `%` followed by its two hexadecimal digits, which
/// are uppercase: the UTF-8 of `a b/é` encodes to `a%20b%2F%C3%A9`. The
/// instances differ in their unreserved characters.
///
/// Unlike `Uri.encodeComponent`, this works on bytes, not on the UTF-8 of a
/// string, so it encodes any binary data. Encode a string with
/// `utf8.encode` first.
///
/// Decoding accepts hexadecimal digits in either case, and any ASCII
/// character outside an escape, unreserved or not, as `Uri.decodeComponent`
/// does.
///
/// [rfc3986]: https://www.rfc-editor.org/rfc/rfc3986#section-2.1
///
/// {@category Byte encodings}
final class PercentCodec extends IterableCodec {
  @override
  final ByteEncoder encoder;

  @override
  final ByteDecoder decoder;

  const PercentCodec._({
    required this.encoder,
    required this.decoder,
  });

  /// Creates a codec that writes the characters of [unreserved] as they are,
  /// and percent-encodes every other byte.
  ///
  /// Parameters:
  /// - [unreserved] is the characters to keep. Letters and digits are not
  ///   added for you: with `'abc'`, every byte except `a`, `b` and `c` is
  ///   percent-encoded.
  /// - If [spaceAsPlus] is true, a space is written as `+`, and decoding
  ///   reads a `+` as a space, as [form] does.
  ///
  /// Throws:
  /// - [ArgumentError] if [unreserved] has a character outside ASCII or a
  ///   `%`, or, with [spaceAsPlus], a space or a `+`.
  factory PercentCodec.custom(
    String unreserved, {
    bool spaceAsPlus = false,
  }) {
    final table = List<int>.filled(128, __);
    for (int c, i = 0; i < unreserved.length; i++) {
      c = unreserved.codeUnitAt(i);
      if (c > 0x7F ||
          c == _percent ||
          (spaceAsPlus && (c == _space || c == _plus))) {
        throw ArgumentError.value(
            unreserved, 'unreserved', 'Invalid character $c at $i');
      }
      table[c] = i;
    }
    return PercentCodec._(
      encoder: _PercentEncoder(table, spaceAsPlus),
      decoder: _PercentDecoder(spaceAsPlus),
    );
  }

  /// Codec instance that keeps the unreserved characters of
  /// [RFC 3986, section 2.3][rfc3986]:
  /// ```
  /// ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~
  /// ```
  ///
  /// Its output is safe in any part of a URI.
  ///
  /// [rfc3986]: https://www.rfc-editor.org/rfc/rfc3986#section-2.3
  static const PercentCodec standard = PercentCodec._(
    encoder: _PercentEncoder(_percentUnreservedStandard, false),
    decoder: _PercentDecoder(false),
  );

  /// Codec instance that keeps the characters that `Uri.encodeComponent` and
  /// the JavaScript `encodeURIComponent` keep: the unreserved characters of
  /// [RFC 3986][rfc3986], and `!'()*`.
  /// ```
  /// ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~!'()*
  /// ```
  ///
  /// [rfc3986]: https://www.rfc-editor.org/rfc/rfc3986#section-2.3
  static const PercentCodec component = PercentCodec._(
    encoder: _PercentEncoder(_percentUnreservedComponent, false),
    decoder: _PercentDecoder(false),
  );

  /// Codec instance for the query strings of HTML forms
  /// ([application/x-www-form-urlencoded][form]), as
  /// `Uri.encodeQueryComponent` writes them. It keeps the same characters as
  /// [standard], but writes a space as `+`, and decoding reads a `+` as a
  /// space.
  /// ```
  /// ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~
  /// ```
  ///
  /// [form]: https://url.spec.whatwg.org/#application/x-www-form-urlencoded
  static const PercentCodec form = PercentCodec._(
    encoder: _PercentEncoder(_percentUnreservedStandard, true),
    decoder: _PercentDecoder(true),
  );
}
