// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import '../core/byte.dart';
import '../core/chunked.dart';
import '../core/codec.dart';
import '../typed_data.dart' show asUint8List;

// ignore: constant_identifier_names
const int __ = -1;

// ========================================================
// Base-45 Alphabets
// ========================================================

const _base45Encoding = <int>[
  0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, //
  0x38, 0x39, 0x41, 0x42, 0x43, 0x44, 0x45, 0x46,
  0x47, 0x48, 0x49, 0x4a, 0x4b, 0x4c, 0x4d, 0x4e,
  0x4f, 0x50, 0x51, 0x52, 0x53, 0x54, 0x55, 0x56,
  0x57, 0x58, 0x59, 0x5a, 0x20, 0x24, 0x25, 0x2a,
  0x2b, 0x2d, 0x2e, 0x2f, 0x3a,
];
const _base45Decoding = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, 36, __, __, __, 37, 38,
  __, __, __, __, 39, 40, __, 41, 42, 43, 00, 01, 02, 03, 04, 05, 06, 07, 08,
  09, 44, __, __, __, __, __, __, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20,
  21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, __, __, __, __,
];

// ========================================================
// Base-45 Converters
// ========================================================

/// Writes each group of 2 bytes as 3 characters: the group read as a
/// big-endian 16-bit number, in radix 45, least significant digit first. A
/// final single byte is written as 2 characters.
class _Base45Encoder extends ByteEncoder {
  const _Base45Encoder() : super(bits: 7);

  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      ChunkedSink(this, sink, block: 2);

  @override
  @pragma('vm:unsafe:no-bounds-checks')
  Uint8List convert(List<int> input) {
    // In range: [out] holds 3 characters per 2 bytes and 2 for a last one,
    // and each table index is a digit below 45: [v] is below 2^16, so the
    // multiply-shift divisions are exact.
    const table = _base45Encoding;
    final int n = input.length, end = n & ~1;
    int i, v, q, t, p = 0;
    final bytes = asUint8List(input);
    final out = Uint8List((n >>> 1) * 3 + ((n & 1) << 1));
    for (i = 0; i < end; i += 2, p += 3) {
      v = (bytes[i] << 8) | (bytes[i + 1]);
      q = (v * 11651) >>> 19; // `v ~/ 45` for v < 2^16
      t = (q * 1457) >>> 16; // `q ~/ 45` for q < 1457
      out[p] = table[v - q * 45];
      out[p + 1] = table[q - t * 45];
      out[p + 2] = table[t];
    }
    if (end < n) {
      v = bytes[end];
      q = (v * 1457) >>> 16; // `v ~/ 45` for v < 2^16
      out[p] = table[v - q * 45];
      out[p + 1] = table[q];
    }
    return out;
  }
}

/// Reads each group of 3 characters as a 16-bit number in radix 45, least
/// significant digit first, and writes its 2 bytes, big-endian. A final group
/// of 2 characters is a single byte.
class _Base45Decoder extends ByteDecoder {
  const _Base45Decoder() : super(bits: 7);

  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      ChunkedSink(this, sink, block: 3);

  /// Throws:
  /// - [FormatException] if the [encoded] input contains a character outside
  ///   the alphabet, a group of 3 characters above 65535, a final group of 2
  ///   characters above 255, or a final group of 1 character.
  @override
  @pragma('vm:unsafe:no-bounds-checks')
  Uint8List convert(List<int> encoded) {
    // In range: [out] holds 2 bytes per 3 characters and 1 for a last 2,
    // reads stay below [n], and a character indexes the table only once it
    // is below [tlen].
    const table = _base45Decoding;
    int i, x, x1, x2, c, d, e, v, p = 0;
    final int tlen = table.length;
    final int n = encoded.length, rest = n % 3, end = n - rest;
    final out = Uint8List(((n ~/ 3) << 1) + (rest >>> 1));
    if (rest == 1) {
      throw FormatException('Invalid length');
    }

    for (i = 0; i < end; i += 3, p += 2) {
      x = encoded[i];
      x1 = encoded[i + 1];
      x2 = encoded[i + 2];
      if (x < 0 || x >= tlen || x1 < 0 || x1 >= tlen || x2 < 0 || x2 >= tlen) {
        throw _error(encoded, i, 3);
      }
      c = table[x];
      d = table[x1];
      e = table[x2];
      v = c + d * 45 + e * 2025;
      if (((c | d | e | (0xFFFF - v)) & 0x80000000) != 0) {
        throw _error(encoded, i, 3);
      }
      out[p] = v >>> 8;
      out[p + 1] = v;
    }

    if (rest == 2) {
      x = encoded[end];
      x1 = encoded[end + 1];
      if (x < 0 || x >= tlen || x1 < 0 || x1 >= tlen) {
        throw _error(encoded, end, 2);
      }
      c = table[x];
      d = table[x1];
      v = c + d * 45;
      if (((c | d | (0xFF - v)) & 0x80000000) != 0) {
        throw _error(encoded, end, 2);
      }
      out[p] = v;
    }

    return out;
  }

  /// [convert], reading the code units of the [String] directly.
  @override
  @pragma('vm:unsafe:no-bounds-checks')
  Uint8List decode(String input) {
    // In range: as in [convert], with [input] in place of [encoded]; a code
    // unit is never negative.
    const table = _base45Decoding;
    int i, x, x1, x2, c, d, e, v, p = 0;
    final int tlen = table.length;
    final int n = input.length, rest = n % 3, end = n - rest;
    final out = Uint8List(((n ~/ 3) << 1) + (rest >>> 1));
    if (rest == 1) {
      throw FormatException('Invalid length');
    }

    for (i = 0; i < end; i += 3, p += 2) {
      x = input.codeUnitAt(i);
      x1 = input.codeUnitAt(i + 1);
      x2 = input.codeUnitAt(i + 2);
      if (x >= tlen || x1 >= tlen || x2 >= tlen) {
        throw _error(input.codeUnits, i, 3);
      }
      c = table[x];
      d = table[x1];
      e = table[x2];
      v = c + d * 45 + e * 2025;
      if (((c | d | e | (0xFFFF - v)) & 0x80000000) != 0) {
        throw _error(input.codeUnits, i, 3);
      }
      out[p] = v >>> 8;
      out[p + 1] = v;
    }

    if (rest == 2) {
      x = input.codeUnitAt(end);
      x1 = input.codeUnitAt(end + 1);
      if (x >= tlen || x1 >= tlen) {
        throw _error(input.codeUnits, end, 2);
      }
      c = table[x];
      d = table[x1];
      v = c + d * 45;
      if (((c | d | (0xFF - v)) & 0x80000000) != 0) {
        throw _error(input.codeUnits, end, 2);
      }
      out[p] = v;
    }

    return out;
  }

  static FormatException _error(List<int> encoded, int b, int k) {
    const table = _base45Decoding;
    for (int x, i = b, e = b + k; i < e; i++) {
      x = encoded[i];
      if (x < 0 || x >= table.length || table[x] < 0) {
        return FormatException('Invalid character at $i');
      }
    }
    return FormatException('Invalid group at $b');
  }
}

// ========================================================
// Base-45 Codec
// ========================================================

/// Encodes an 8-bit integer sequence as Base-45 characters, and decodes them
/// back, as [RFC 9285][rfc9285] describes.
///
/// Base-45 writes each group of 2 bytes as 3 characters from the alphanumeric
/// mode of QR codes, which stores 2 such characters in 11 bits. It is the
/// encoding of the EU Digital COVID Certificate QR codes.
///
/// [rfc9285]: https://www.rfc-editor.org/rfc/rfc9285
///
/// {@category Byte encodings}
final class Base45Codec extends IterableCodec {
  @override
  final ByteEncoder encoder;

  @override
  final ByteDecoder decoder;

  const Base45Codec._({
    required this.encoder,
    required this.decoder,
  });

  /// Codec instance to encode and decode 8-bit integer sequence to Base-45
  /// character sequence using the alphabet described in
  /// [RFC 9285][rfc9285]:
  /// ```
  /// 0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:
  /// ```
  ///
  /// Each group of 2 bytes is written as 3 characters, least significant
  /// digit first, and a final single byte as 2 characters. It is not padded,
  /// and decoding accepts only the uppercase letters.
  ///
  /// [rfc9285]: https://www.rfc-editor.org/rfc/rfc9285
  static const Base45Codec standard = Base45Codec._(
    encoder: _Base45Encoder(),
    decoder: _Base45Decoder(),
  );
}
