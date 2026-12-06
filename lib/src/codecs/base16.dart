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

class _Base16Encoder extends ByteEncoder {
  final List<int> alphabet;

  const _Base16Encoder._(this.alphabet) : super(bits: 4);

  static const upper = _Base16Encoder._(_upper);
  static const lower = _Base16Encoder._(_lower);

  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      ChunkedSink(this, sink);

  @override
  Uint8List convert(List<int> input) {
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

const int _zero = 0x30;
const int _smallA = 0x61;

extension on List<int> {
  @pragma('vm:prefer-inline')
  int dec(int p) {
    int x = this[p];
    if (x >= _zero && x <= _zero + 9) {
      return x - _zero;
    }
    x = (x | 0x20) - _smallA;
    if (x < 0 || x > 5) {
      throw FormatException('Invalid character ${this[p]} at $p');
    }
    return x + 10;
  }
}

class _Base16Decoder extends ByteDecoder {
  const _Base16Decoder() : super(bits: 4);

  // An odd number of digits puts the half byte first, which a stream cannot
  // know until it ends, so a stream rejects it.
  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      ChunkedSink(this, sink, block: 2, partial: 'Invalid length: odd');

  @override
  Uint8List convert(List<int> encoded) {
    int p, n, x, y;
    n = encoded.length;
    p = (n >>> 1) + (n & 1);
    final out = Uint8List(p);

    for (p--; n >= 2; n -= 2, p--) {
      x = encoded.dec(n - 1);
      y = encoded.dec(n - 2);
      out[p] = x ^ (y << 4);
    }

    if (n == 1) {
      out[p] = encoded.dec(0);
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
final class Base16Codec extends IterableCodec {
  @override
  final ByteEncoder encoder;

  @override
  final ByteDecoder decoder;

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
    encoder: _Base16Encoder.upper,
    decoder: _Base16Decoder(),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to 4-bit
  /// Base-16 or Hexadecimal character sequence using the alphabet:
  /// ```
  /// 0123456789abcdef
  /// ```
  static const Base16Codec lower = Base16Codec._(
    encoder: _Base16Encoder.lower,
    decoder: _Base16Decoder(),
  );
}
