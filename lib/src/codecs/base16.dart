// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import '../core/byte.dart';
import '../core/chunked.dart';
import '../core/codec.dart';

// ========================================================
// Base-16 Encoder
// ========================================================

const List<int> _upper = [
  0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39, //
  0x41, 0x42, 0x43, 0x44, 0x45, 0x46
];

const List<int> _lower = [
  0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39, //
  0x61, 0x62, 0x63, 0x64, 0x65, 0x66
];

/// Encodes 8-bit bytes as Base-16 (hexadecimal) character codes.
///
/// Each byte becomes two characters, its high 4 bits first, so the output is
/// twice as long as the input. Only the low 8 bits of each input value are
/// used.
///
/// Get an instance from [Base16Codec.upper] or [Base16Codec.lower].
///
/// {@category Byte encodings}
final class Base16Encoder extends ByteEncoder {
  /// The character codes of the 16 digits, for the 4-bit values 0 to 15.
  final List<int> alphabet;

  const Base16Encoder._(this.alphabet) : super(bits: 4);

  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      ChunkedSink(this, sink);

  @override
  @pragma('vm:unsafe:no-bounds-checks')
  Uint8List convert(List<int> input) {
    // In range: byte [p], below [n], writes its 2 characters at [i] = 2 * p,
    // and each index into [alphabet], one of the two 16-entry tables (the
    // constructor is private), is 4 bits.
    int i, n, p, x;
    n = input.length;
    final out = Uint8List(n << 1);
    for (i = p = 0; p < n; p++, i += 2) {
      x = input[p];
      out[i] = alphabet[(x >>> 4) & 0xF];
      out[i + 1] = alphabet[x & 0xF];
    }
    return out;
  }
}

// ========================================================
// Base-16 Decoder
// ========================================================

// ignore: constant_identifier_names
const int __ = -1;

const _base16Decoding = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, __, __, __, __, __, __, __, __, 00, 01, 02, 03, 04, 05, 06, 07, 08,
  09, __, __, __, __, __, __, __, 10, 11, 12, 13, 14, 15, __, __, __, __, __,
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, 10, 11, 12, 13, 14, 15, __, __, __, __, __, __, __, __, __, __, __,
];

/// Decodes Base-16 (hexadecimal) character codes to 8-bit bytes.
///
/// Uppercase and lowercase digits are both accepted, in any mix. An odd number
/// of digits decodes as if a `0` were prepended, so `abc` decodes to
/// `[0x0a, 0xbc]`. A chunked conversion cannot know the length until it ends,
/// so it throws a [FormatException] for an odd number of digits instead.
///
/// Get an instance from [Base16Codec.upper] or [Base16Codec.lower]; both
/// decode the same way.
///
/// {@category Byte encodings}
final class Base16Decoder extends ByteDecoder {
  const Base16Decoder._() : super(bits: 4);

  // An odd number of digits puts the half byte first, which a stream cannot
  // know until it ends, so a stream rejects it.
  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      ChunkedSink(this, sink, block: 2, partial: 'Invalid length: odd');

  // In range: [x] indexes the table only after the check against its
  // length.
  @pragma('vm:prefer-inline')
  @pragma('vm:unsafe:no-bounds-checks')
  static int _validate(int x, int p) {
    const table = _base16Decoding;
    if (x < 0 || x >= table.length || table[x] == __) {
      throw FormatException('Invalid character at $p');
    }
    return table[x];
  }

  @override
  @pragma('vm:unsafe:no-bounds-checks')
  Uint8List convert(List<int> encoded) {
    // In range: each loop steps [p] down by 2 from below [n] while it is at
    // least 0, and [i] down from m - 1 with it: the first loop takes
    // ceil(n / 2) = m steps and the second floor(n / 2), so [i] stays at or
    // above 0.
    int i, p;
    final n = encoded.length;
    final m = (n >>> 1) + (n & 1);
    final out = Uint8List(m);

    p = n - 1;
    for (i = m - 1; p >= 0; p -= 2, i--) {
      out[i] = _validate(encoded[p], p);
    }

    p = n - 2;
    for (i = m - 1; p >= 0; p -= 2, i--) {
      out[i] ^= _validate(encoded[p], p) << 4;
    }

    return out;
  }

  /// Decodes the hexadecimal text [input] to bytes.
  ///
  /// This is the same as [convert], but reads the code units of the [String]
  /// directly instead of a list of character codes.
  ///
  /// Throws:
  /// - [FormatException] if [input] contains a character that is not a
  ///   hexadecimal digit.
  @override
  @pragma('vm:unsafe:no-bounds-checks')
  Uint8List decode(String input) {
    // In range: as in [convert].
    int i, p;
    final n = input.length;
    final m = (n >>> 1) + (n & 1);
    final out = Uint8List(m);

    p = n - 1;
    for (i = m - 1; p >= 0; p -= 2, i--) {
      out[i] = _validate(input.codeUnitAt(p), p);
    }

    p = n - 2;
    for (i = m - 1; p >= 0; p -= 2, i--) {
      out[i] ^= _validate(input.codeUnitAt(p), p) << 4;
    }

    return out;
  }
}

// ========================================================
// Base-16 Codec
// ========================================================

/// Encodes and decodes 8-bit byte sequences as Base-16 (hexadecimal) text.
///
/// See [upper] and [lower] for the available alphabet variants.
///
/// {@category Byte encodings}
final class Base16Codec extends IterableCodec {
  @override
  final Base16Encoder encoder;

  @override
  final Base16Decoder decoder;

  const Base16Codec._({
    required this.encoder,
    required this.decoder,
  });

  /// Codec instance to encode and decode 8-bit integer sequence to 4-bit
  /// Base-16 or Hexadecimal character sequence using the alphabet:
  /// ```
  /// 0123456789ABCDEF
  /// ```
  static const Base16Codec upper = Base16Codec._(
    encoder: Base16Encoder._(_upper),
    decoder: Base16Decoder._(),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to 4-bit
  /// Base-16 or Hexadecimal character sequence using the alphabet:
  /// ```
  /// 0123456789abcdef
  /// ```
  static const Base16Codec lower = Base16Codec._(
    encoder: Base16Encoder._(_lower),
    decoder: Base16Decoder._(),
  );
}
