// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' show Codec, Converter;
import 'dart:typed_data';

const int _zero = 0x30;
const int _smallA = 0x61;

/// A converter that encodes an 8-bit integer sequence into a [BigInt].
typedef BigIntEncoder = Converter<Iterable<int>, BigInt>;

/// A converter that decodes a [BigInt] back into an 8-bit integer sequence.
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
  Uint8List convert(BigInt input) {
    if (input.isNegative) {
      throw FormatException('Negative numbers are not supported');
    }
    if (input == BigInt.zero) {
      return Uint8List(1);
    }
    var hex = input.toRadixString(16).codeUnits;
    int h = hex.length;
    var out = Uint8List((h + 1) >>> 1);
    int i, a, b, k = 0;
    for (i = h - 2; i >= 0; i -= 2) {
      a = hex[i];
      b = hex[i + 1];
      a -= a < _smallA ? _zero : _smallA - 10;
      b -= b < _smallA ? _zero : _smallA - 10;
      out[k++] = (a << 4) | b;
    }
    if (i == -1) {
      a = hex[0];
      a -= a < _smallA ? _zero : _smallA - 10;
      out[k++] = a;
    }
    return out;
  }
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
  Uint8List convert(BigInt input) {
    if (input.isNegative) {
      throw FormatException('Negative numbers are not supported');
    }
    if (input == BigInt.zero) {
      return Uint8List(1);
    }
    var hex = input.toRadixString(16).codeUnits;
    int n = hex.length;
    var out = Uint8List((n + 1) >>> 1);
    int i = 1, a, b, k = 0;
    if (n & 1 == 1) {
      a = hex[0];
      a -= a < _smallA ? _zero : _smallA - 10;
      out[k++] = a;
      i++;
    }
    for (; i < n; i += 2) {
      a = hex[i - 1];
      b = hex[i];
      a -= a < _smallA ? _zero : _smallA - 10;
      b -= b < _smallA ? _zero : _smallA - 10;
      out[k++] = (a << 4) | b;
    }
    return out;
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
class BigIntCodec extends Codec<Iterable<int>, BigInt> {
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
