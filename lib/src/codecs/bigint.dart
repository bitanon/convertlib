// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' show Codec, Converter;
import 'dart:typed_data';

/// A converter that encodes an 8-bit integer sequence into a [BigInt].
///
/// {@category Byte encodings}
typedef BigIntEncoder = Converter<Iterable<int>, BigInt>;

/// A converter that decodes a [BigInt] back into an 8-bit integer sequence.
///
/// {@category Byte encodings}
typedef BigIntDecoder = Converter<BigInt, Uint8List>;

// ========================================================
// LSB First Encoder and Decoder
// ========================================================

class _BigIntLSBFirstEncoder extends BigIntEncoder {
  const _BigIntLSBFirstEncoder();

  @override
  @pragma('vm:prefer-inline')
  BigInt convert(Iterable<int> input) {
    final bytes = input is List<int> ? input : List<int>.of(input);
    if (bytes.isEmpty) {
      throw FormatException('Empty input');
    }
    return _fromLittleEndian(bytes, 0, bytes.length);
  }

  // Returns the value of the little-endian bytes b[s..e).
  static BigInt _fromLittleEndian(List<int> b, int s, int e) {
    int i, m, v, n = e - s;
    if (n <= 6) {
      v = 0;
      for (i = e - 1; i >= s; i--) {
        v = v * 256 + (b[i] & 0xFF);
      }
      return BigInt.from(v);
    }
    m = s + (n >>> 1);
    final x = _fromLittleEndian(b, m, e) << ((m - s) << 3);
    final y = _fromLittleEndian(b, s, m);
    return x | y;
  }
}

class _BigIntLSBFirstDecoder extends BigIntDecoder {
  const _BigIntLSBFirstDecoder();

  @override
  @pragma('vm:prefer-inline')
  Uint8List convert(BigInt input) => _toBytes(input, false);
}

// ========================================================
// MSB First Encoder and Decoder
// ========================================================

class _BigIntMSBFirstEncoder extends BigIntEncoder {
  const _BigIntMSBFirstEncoder();

  @override
  @pragma('vm:prefer-inline')
  BigInt convert(Iterable<int> input) {
    final bytes = input is List<int> ? input : List<int>.of(input);
    if (bytes.isEmpty) {
      throw FormatException('Empty input');
    }
    return _fromBigEndian(bytes, 0, bytes.length);
  }

  // Returns the value of the big-endian bytes b[s..e).
  static BigInt _fromBigEndian(List<int> b, int s, int e) {
    int i, m, v, n = e - s;
    if (n <= 6) {
      v = 0;
      for (i = s; i < e; i++) {
        v = v * 256 + (b[i] & 0xFF);
      }
      return BigInt.from(v);
    }
    m = s + (n >>> 1);
    final x = _fromBigEndian(b, s, m) << ((e - m) << 3);
    final y = _fromBigEndian(b, m, e);
    return x | y;
  }
}

class _BigIntMSBFirstDecoder extends BigIntDecoder {
  const _BigIntMSBFirstDecoder();

  @override
  @pragma('vm:prefer-inline')
  Uint8List convert(BigInt input) => _toBytes(input, true);
}

// ========================================================
// BigInt to bytes
// ========================================================

// Returns the bytes of the non-negative [input], least significant first, or
// most significant first if [msb] is true: the fewest bytes that hold it, or
// a single 0 for zero.
//
// `toRadixString(16)` costs about 45 ns per byte on the VM, so the bytes are
// read 48 bits at a time instead: `& mask` then `toInt()`, exact on the web
// too, where integers are doubles. Peeling with `>> 48` copies the remaining
// value each step, so the value is first split in halves down to [_leaf]
// bytes. On the VM that is 7x faster at 32 bytes, 6x at 1 KB and 11x at
// 1 MB; on node, 1.25x to 2x.
Uint8List _toBytes(BigInt input, bool msb) {
  if (input.isNegative) {
    throw FormatException('Negative numbers are not supported');
  }
  if (input == BigInt.zero) {
    return Uint8List(1);
  }
  int n = (input.bitLength + 7) >>> 3;
  var out = Uint8List(n);
  _split(input, out, 0, n, msb, BigInt.from(0xFFFFFFFFFFFF));
  return out;
}

// Up to this many bytes, peeling 48 bits a step beats splitting further.
const int _leaf = 96;

// Writes the [c] low bytes of [x] as bytes [s]..[s] + [c] of [out], counting
// from the least significant end. The low half is kept a multiple of 6 bytes
// so that every peel step but the last reads a whole 48 bits.
void _split(BigInt x, Uint8List out, int s, int c, bool msb, BigInt mask) {
  int i, k, e, w, h, n = out.length;
  if (c > _leaf) {
    h = ((c >>> 1) ~/ 6) * 6;
    _split(x.toUnsigned(h << 3), out, s, h, msb, mask);
    _split(x >> (h << 3), out, s + h, c - h, msb, mask);
    return;
  }
  for (i = 0; i < c; i += 6) {
    w = (x & mask).toInt();
    x = x >> 48;
    e = c - i < 6 ? c - i : 6;
    // dart2js shifts only the low 32 bits, so the top 16 bits are taken by
    // an exact division and shifted out separately.
    h = w ~/ 0x100000000;
    w = w & 0xFFFFFFFF;
    for (k = 0; k < e; k++) {
      if (k == 4) w = h;
      out[msb ? n - 1 - s - i - k : s + i + k] = w & 0xFF;
      w >>>= 8;
    }
  }
}

// ========================================================
// BigInt Codec
// ========================================================

/// Encodes an 8-bit byte sequence into a non-negative [BigInt] and decodes it
/// back into bytes.
///
/// See [msbFirst] (big-endian) and [lsbFirst] (little-endian) for the two byte
/// orderings.
///
/// {@category Byte encodings}
final class BigIntCodec extends Codec<Iterable<int>, BigInt> {
  @override
  final BigIntEncoder encoder;

  @override
  final BigIntDecoder decoder;

  const BigIntCodec._({
    required this.encoder,
    required this.decoder,
  });

  /// Codec instance to encode and decode 8-bit integer sequence to [BigInt]
  /// number treating the input bytes in big-endian order.
  static const BigIntCodec msbFirst = BigIntCodec._(
    encoder: _BigIntMSBFirstEncoder(),
    decoder: _BigIntMSBFirstDecoder(),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to [BigInt]
  /// number treating the input bytes in little-endian order.
  static const BigIntCodec lsbFirst = BigIntCodec._(
    encoder: _BigIntLSBFirstEncoder(),
    decoder: _BigIntLSBFirstDecoder(),
  );
}
