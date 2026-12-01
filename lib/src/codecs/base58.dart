// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import '../core/byte.dart';
import '../core/codec.dart';

// ignore: constant_identifier_names
const int __ = -1;

// ========================================================
// Base-58 Alphabets
// ========================================================

const _base58EncodingBitcoin = <int>[
  0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38, //
  0x39, 0x41, 0x42, 0x43, 0x44, 0x45, 0x46, 0x47,
  0x48, 0x4a, 0x4b, 0x4c, 0x4d, 0x4e, 0x50, 0x51,
  0x52, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58, 0x59,
  0x5a, 0x61, 0x62, 0x63, 0x64, 0x65, 0x66, 0x67,
  0x68, 0x69, 0x6a, 0x6b, 0x6d, 0x6e, 0x6f, 0x70,
  0x71, 0x72, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78,
  0x79, 0x7a,
];
const _base58DecodingBitcoin = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, __, __, __, __, __, __, __, __, __, 00, 01, 02, 03, 04, 05, 06, 07,
  08, __, __, __, __, __, __, __, 09, 10, 11, 12, 13, 14, 15, 16, __, 17, 18,
  19, 20, 21, __, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, __, __, __, __,
  __, __, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, __, 44, 45, 46, 47, 48,
  49, 50, 51, 52, 53, 54, 55, 56, 57, __, __, __, __, __, __, __, __, __, __,
];

const _base58EncodingFlickr = <int>[
  0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38, //
  0x39, 0x61, 0x62, 0x63, 0x64, 0x65, 0x66, 0x67,
  0x68, 0x69, 0x6a, 0x6b, 0x6d, 0x6e, 0x6f, 0x70,
  0x71, 0x72, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78,
  0x79, 0x7a, 0x41, 0x42, 0x43, 0x44, 0x45, 0x46,
  0x47, 0x48, 0x4a, 0x4b, 0x4c, 0x4d, 0x4e, 0x50,
  0x51, 0x52, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58,
  0x59, 0x5a,
];
const _base58DecodingFlickr = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, __, __, __, __, __, __, __, __, __, 00, 01, 02, 03, 04, 05, 06, 07,
  08, __, __, __, __, __, __, __, 34, 35, 36, 37, 38, 39, 40, 41, __, 42, 43,
  44, 45, 46, __, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, __, __, __, __,
  __, __, 09, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, __, 20, 21, 22, 23, 24,
  25, 26, 27, 28, 29, 30, 31, 32, 33, __, __, __, __, __, __, __, __, __, __,
];

const _base58EncodingRipple = <int>[
  0x72, 0x70, 0x73, 0x68, 0x6e, 0x61, 0x66, 0x33, //
  0x39, 0x77, 0x42, 0x55, 0x44, 0x4e, 0x45, 0x47,
  0x48, 0x4a, 0x4b, 0x4c, 0x4d, 0x34, 0x50, 0x51,
  0x52, 0x53, 0x54, 0x37, 0x56, 0x57, 0x58, 0x59,
  0x5a, 0x32, 0x62, 0x63, 0x64, 0x65, 0x43, 0x67,
  0x36, 0x35, 0x6a, 0x6b, 0x6d, 0x38, 0x6f, 0x46,
  0x71, 0x69, 0x31, 0x74, 0x75, 0x76, 0x41, 0x78,
  0x79, 0x7a,
];
const _base58DecodingRipple = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, __, __, __, __, __, __, __, __, __, 50, 33, 07, 21, 41, 40, 27, 45,
  08, __, __, __, __, __, __, __, 54, 10, 38, 12, 14, 47, 15, 16, __, 17, 18,
  19, 20, 13, __, 22, 23, 24, 25, 26, 11, 28, 29, 30, 31, 32, __, __, __, __,
  __, __, 05, 34, 35, 36, 37, 06, 39, 03, 49, 42, 43, __, 44, 04, 46, 01, 48,
  00, 02, 51, 52, 53, 09, 55, 56, 57, __, __, __, __, __, __, __, __, __, __,
];

// ========================================================
// Base-58 Encoder and Decoder
// ========================================================

// Base-58 encodes the whole input as one big number, so it is not bit-aligned
// like Base-32 or Base-64, and takes time quadratic in the input length. The
// number is kept in "limbs" small enough that every intermediate value stays
// below 2^53, so the same arithmetic is exact on the VM and on the web, where
// integers are doubles:
//
// - the encoder keeps limbs of 4 Base-58 digits (below 58^4, about 2^23.4)
//   and folds in up to 3 input bytes at a time: limb * 2^24 + carry < 2^48;
// - the decoder keeps limbs of 3 bytes (below 2^24) and folds in up to 4
//   characters at a time: limb * 58^4 + carry < 2^48.
//
// Each leading zero byte is written as the first alphabet character, and
// each leading first alphabet character decodes to a zero byte.
//
// `BitConverter` requires word sizes of 2 to 64, so the encoder and decoder
// declare 6 bits, rounded up from log2(58), about 5.86. The value is never
// used: both override `convert`.

const int _limb58 = 58 * 58 * 58 * 58; // 4 digits per encoder limb
const int _limb256 = 0x1000000; // 3 bytes per decoder limb

class _Base58Encoder extends ByteEncoder {
  final List<int> alphabet;

  const _Base58Encoder(this.alphabet) : super(bits: 6);

  @override
  Uint8List convert(List<int> input) {
    int i, j, c, x, carry, top, p, n = input.length, z = 0, nl = 0;

    // Leading zero bytes.
    while (z < n && (input[z] & 0xFF) == 0) {
      z++;
    }

    // n bytes need at most n * log(256) / log(58) + 1 digits, which is
    // n * 0.3415 + 1 limbs of 4 digits.
    var limbs = Uint32List(((n - z) * 35) ~/ 100 + 1);
    for (i = z; i < n;) {
      c = n - i < 3 ? n - i : 3;
      carry = 0;
      for (j = 0; j < c; j++) {
        carry = (carry << 8) | (input[i++] & 0xFF);
      }
      c = 1 << (c << 3); // 256^c
      for (j = 0; j < nl; j++) {
        x = limbs[j] * c + carry;
        carry = x ~/ _limb58;
        limbs[j] = x - carry * _limb58;
      }
      while (carry > 0) {
        x = carry ~/ _limb58;
        limbs[nl++] = carry - x * _limb58;
        carry = x;
      }
    }

    // Every limb but the top one is exactly 4 digits.
    top = 0;
    if (nl > 0) {
      for (x = limbs[nl - 1]; x > 0; x ~/= 58) {
        top++;
      }
      top += (nl - 1) << 2;
    }
    var out = Uint8List(z + top);
    for (i = 0; i < z; i++) {
      out[i] = alphabet[0];
    }
    p = out.length;
    for (j = 0; j < nl - 1; j++) {
      x = limbs[j];
      for (i = 0; i < 4; i++) {
        c = x ~/ 58;
        out[--p] = alphabet[x - c * 58];
        x = c;
      }
    }
    if (nl > 0) {
      for (x = limbs[nl - 1]; x > 0; x = c) {
        c = x ~/ 58;
        out[--p] = alphabet[x - c * 58];
      }
    }
    return out;
  }
}

class _Base58Decoder extends ByteDecoder {
  final List<int> alphabet;

  const _Base58Decoder(this.alphabet) : super(bits: 6);

  @override
  Uint8List convert(List<int> encoded) {
    final table = alphabet;
    int i, j, c, d, m, x, carry, top, p, n = encoded.length, z = 0, nl = 0;

    // Leading zero digits. An invalid character ends the run here and is
    // reported below.
    while (z < n) {
      x = encoded[z];
      if (x < 0 || x >= table.length || table[x] != 0) break;
      z++;
    }

    // n digits need at most n * log(58) / log(256) + 1 bytes, which is
    // n * 0.2441 + 1 limbs of 3 bytes.
    var limbs = Uint32List(((n - z) * 25) ~/ 100 + 1);
    for (i = z; i < n;) {
      c = n - i < 4 ? n - i : 4;
      carry = 0;
      m = 1;
      for (j = 0; j < c; j++, i++) {
        x = encoded[i];
        d = x < 0 || x >= table.length ? -1 : table[x];
        if (d < 0) {
          throw FormatException('Invalid character $x at $i');
        }
        carry = carry * 58 + d;
        m *= 58;
      }
      for (j = 0; j < nl; j++) {
        x = limbs[j] * m + carry;
        carry = x ~/ _limb256;
        limbs[j] = x - carry * _limb256;
      }
      while (carry > 0) {
        limbs[nl++] = carry & 0xFFFFFF;
        carry >>>= 24;
      }
    }

    // Every limb but the top one is exactly 3 bytes.
    top = 0;
    if (nl > 0) {
      for (x = limbs[nl - 1]; x > 0; x >>>= 8) {
        top++;
      }
      top += (nl - 1) * 3;
    }
    var out = Uint8List(z + top);
    p = out.length;
    for (j = 0; j < nl - 1; j++) {
      x = limbs[j];
      out[--p] = x;
      out[--p] = x >>> 8;
      out[--p] = x >>> 16;
    }
    if (nl > 0) {
      for (x = limbs[nl - 1]; x > 0; x >>>= 8) {
        out[--p] = x;
      }
    }
    return out;
  }
}

// ========================================================
// Base-58 Codec
// ========================================================

/// Encodes an 8-bit integer sequence as Base-58 characters, and decodes them
/// back, following [draft-msporny-base58][spec].
///
/// Base-58 treats the whole input as one big number, so encoding and decoding
/// take time quadratic in the input length; it suits short values like keys,
/// hashes, and identifiers. There is no padding: each leading zero byte is
/// written as the first character of the alphabet.
///
/// See [standard], [flickr], and [ripple] for the codec instances.
///
/// [spec]: https://datatracker.ietf.org/doc/html/draft-msporny-base58-03
class Base58Codec extends IterableCodec {
  @override
  final ByteEncoder encoder;

  @override
  final ByteDecoder decoder;

  const Base58Codec._({
    required this.encoder,
    required this.decoder,
  });

  /// Codec instance to encode and decode 8-bit integer sequence to Base-58
  /// character sequence using the Bitcoin alphabet, described in
  /// [draft-msporny-base58][spec]:
  /// ```
  /// 123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz
  /// ```
  ///
  /// It is used by Bitcoin addresses, IPFS identifiers, and Solana keys.
  ///
  /// [spec]: https://datatracker.ietf.org/doc/html/draft-msporny-base58-03
  static const Base58Codec standard = Base58Codec._(
    encoder: _Base58Encoder(_base58EncodingBitcoin),
    decoder: _Base58Decoder(_base58DecodingBitcoin),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to Base-58
  /// character sequence using the Flickr alphabet, which swaps the case
  /// ranges of [standard]:
  /// ```
  /// 123456789abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ
  /// ```
  ///
  /// It is used by Flickr's short photo URLs ([Wikipedia][wiki]).
  ///
  /// [wiki]: https://en.wikipedia.org/wiki/Binary-to-text_encoding#Base58
  static const Base58Codec flickr = Base58Codec._(
    encoder: _Base58Encoder(_base58EncodingFlickr),
    decoder: _Base58Decoder(_base58DecodingFlickr),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to Base-58
  /// character sequence using the Ripple alphabet:
  /// ```
  /// rpshnaf39wBUDNEGHJKLM4PQRST7VWXYZ2bcdeCg65jkm8oFqi1tuvAxyz
  /// ```
  ///
  /// It is used by XRP Ledger addresses ([XRPL documentation][xrpl]).
  ///
  /// [xrpl]: https://xrpl.org/docs/references/protocol/data-types/base58-encodings
  static const Base58Codec ripple = Base58Codec._(
    encoder: _Base58Encoder(_base58EncodingRipple),
    decoder: _Base58Decoder(_base58DecodingRipple),
  );
}
