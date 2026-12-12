// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import '../core/alphabet.dart';
import '../core/bit.dart';
import '../core/codec.dart';
import '../core/radix.dart';
import 'base16.dart';
import 'base2.dart';
import 'base32.dart';
import 'base36.dart';
import 'base45.dart';
import 'base58.dart';
import 'base64/base64.dart';

// ignore: constant_identifier_names
const int __ = -1;

const int _padding = 0x3d; // =

// ========================================================
// Multibase Alphabets
// ========================================================

const _base8Encoding = <int>[
  0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, //
];
const _base8Decoding = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, __, __, __, __, __, __, __, __, 00, 01, 02, 03, 04, 05, 06, 07, __,
];
const _base10Encoding = <int>[
  0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, //
  0x38, 0x39,
];
const _base10Decoding = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, __, __, __, __, __, __, __, __, 00, 01, 02, 03, 04, 05, 06, 07, 08,
  09, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
];

// ========================================================
// Multibase-only codecs
// ========================================================

/// A codec made of an [encoder] and a [decoder], for the encodings that only
/// multibase uses.
class _Codec extends IterableCodec {
  @override
  final BitEncoder encoder;

  @override
  final BitDecoder decoder;

  const _Codec(this.encoder, this.decoder);
}

// Octal in 3-bit groups from the start, as RFC 4648 groups bits, with the
// last group padded with zero bits. Unlike `Base8Codec`, which groups from
// the end.
const _base8 = _Codec(
  AlphabetEncoder(bits: 3, alphabet: _base8Encoding),
  AlphabetDecoder(bits: 3, alphabet: _base8Decoding),
);

// The input as one big-endian decimal number, with a `0` for each leading
// zero byte.
const _base10 = _Codec(
  RadixEncoder(bits: 4, alphabet: _base10Encoding),
  RadixDecoder(bits: 4, alphabet: _base10Decoding, radix: 10),
);

// ========================================================
// Multibase
// ========================================================

/// The encodings of [multibase][spec], which writes a byte sequence as text
/// that starts with a [prefix] character naming its encoding: `z` for
/// base58btc, `m` for Base-64, and so on.
///
/// Each value encodes the bytes after its [prefix], and decodes text that
/// starts with it. [Multibase.of] finds the encoding of a text from its
/// first character. All encodings in the multibase table are here except
/// `proquint` and `base256emoji`, and the reserved prefixes.
///
/// Every encoding keeps leading zero bytes: the radix ones (base10, base36,
/// base58) write each as their zero digit, as Bitcoin's Base-58 does.
/// Decoding accepts both cases for the encodings the table calls
/// case-insensitive: base16, base32, and base36.
///
/// Decoding is lenient in other ways too, as the codec of each encoding is,
/// so several texts can decode to the same bytes: an encoding with padding
/// also takes text with more, less or no `=` at the end; base64 and
/// base64url each take the other's alphabet; and a base2, base8, base16,
/// base32 or base64 text may have a length that no encoder writes, such as
/// an odd number of hex digits, or one base32 character too many. Compare
/// decoded bytes, not text.
///
/// [spec]: https://github.com/multiformats/multibase
enum Multibase {
  /// `0`: Base-2, each byte as 8 binary digits ([Base2Codec]).
  base2('0', 'base2', Base2Codec.standard),

  /// `7`: Base-8 in 3-bit groups from the start, as RFC 4648 groups bits,
  /// the last padded with zero bits. This is not `Base8Codec`, which groups
  /// from the end.
  base8('7', 'base8', _base8),

  /// `9`: Base-10, the bytes as one big-endian decimal number, with a `0`
  /// for each leading zero byte.
  base10('9', 'base10', _base10),

  /// `f`: lowercase hexadecimal ([Base16Codec.lower]).
  base16('f', 'base16', Base16Codec.lower),

  /// `F`: uppercase hexadecimal ([Base16Codec.upper]).
  base16Upper('F', 'base16upper', Base16Codec.upper),

  /// `v`: lowercase base32hex of RFC 4648, without padding
  /// ([Base32Codec.hexLower]).
  base32Hex('v', 'base32hex', Base32Codec.hexLower, unpadded: true),

  /// `V`: uppercase base32hex of RFC 4648, without padding
  /// ([Base32Codec.hex]).
  base32HexUpper('V', 'base32hexupper', Base32Codec.hex, unpadded: true),

  /// `t`: lowercase base32hex of RFC 4648, with padding
  /// ([Base32Codec.hexLower]).
  base32HexPad('t', 'base32hexpad', Base32Codec.hexLower),

  /// `T`: uppercase base32hex of RFC 4648, with padding ([Base32Codec.hex]).
  base32HexPadUpper('T', 'base32hexpadupper', Base32Codec.hex),

  /// `b`: lowercase Base-32 of RFC 4648, without padding
  /// ([Base32Codec.lowercaseNoPadding]).
  base32('b', 'base32', Base32Codec.lowercaseNoPadding),

  /// `B`: uppercase Base-32 of RFC 4648, without padding
  /// ([Base32Codec.standardNoPadding]).
  base32Upper('B', 'base32upper', Base32Codec.standardNoPadding),

  /// `c`: lowercase Base-32 of RFC 4648, with padding
  /// ([Base32Codec.lowercase]).
  base32Pad('c', 'base32pad', Base32Codec.lowercase),

  /// `C`: uppercase Base-32 of RFC 4648, with padding
  /// ([Base32Codec.standard]).
  base32PadUpper('C', 'base32padupper', Base32Codec.standard),

  /// `h`: z-base-32 ([Base32Codec.z]).
  base32Z('h', 'base32z', Base32Codec.z),

  /// `k`: lowercase Base-36 ([Base36Codec.standard]).
  base36('k', 'base36', Base36Codec.standard),

  /// `K`: uppercase Base-36 ([Base36Codec.upper]).
  base36Upper('K', 'base36upper', Base36Codec.upper),

  /// `R`: Base-45 of RFC 9285 ([Base45Codec.standard]).
  base45('R', 'base45', Base45Codec.standard),

  /// `z`: Base-58 with the Bitcoin alphabet ([Base58Codec.standard]).
  base58Btc('z', 'base58btc', Base58Codec.standard),

  /// `Z`: Base-58 with the Flickr alphabet ([Base58Codec.flickr]).
  base58Flickr('Z', 'base58flickr', Base58Codec.flickr),

  /// `m`: Base-64 of RFC 4648, without padding
  /// ([Base64Codec.standardNoPadding]).
  base64('m', 'base64', Base64Codec.standardNoPadding),

  /// `M`: Base-64 of RFC 4648, with padding ([Base64Codec.standard]).
  base64Pad('M', 'base64pad', Base64Codec.standard),

  /// `u`: URL-safe Base-64 of RFC 4648, without padding
  /// ([Base64Codec.urlSafeNoPadding]).
  base64Url('u', 'base64url', Base64Codec.urlSafeNoPadding),

  /// `U`: URL-safe Base-64 of RFC 4648, with padding
  /// ([Base64Codec.urlSafe]).
  base64UrlPad('U', 'base64urlpad', Base64Codec.urlSafe);

  const Multibase(
    this.prefix,
    this.code,
    this.codec, {
    bool unpadded = false,
  }) : _unpadded = unpadded;

  /// The character that starts each text in this encoding.
  final String prefix;

  /// The name of this encoding in the multibase table, like `base58btc`.
  final String code;

  /// The codec of the text after the [prefix].
  final IterableCodec codec;

  // Whether the padding that [codec] writes is removed, and not accepted.
  final bool _unpadded;

  /// Returns the encoding of [input] from its first character, or `null` if
  /// it is empty or its first character is not a prefix of one.
  static Multibase? of(String input) {
    if (input.isEmpty) return null;
    final c = input.codeUnitAt(0);
    for (final base in values) {
      if (base.prefix.codeUnitAt(0) == c) return base;
    }
    return null;
  }

  /// Encodes [input] as text in this encoding: the [prefix], then the
  /// encoded bytes.
  String encode(List<int> input) {
    final out = codec.encoder.convert(input);
    int end = out.length;
    if (_unpadded) {
      while (end > 0 && out[end - 1] == _padding) {
        end--;
      }
    }
    return prefix + String.fromCharCodes(out, 0, end);
  }

  /// Decodes [input], text in this encoding that starts with its [prefix],
  /// to bytes.
  ///
  /// Throws:
  /// - [FormatException] if [input] does not start with the [prefix], or the
  ///   rest of it is not valid in this encoding.
  Uint8List decode(String input) {
    if (input.isEmpty || !input.startsWith(prefix)) {
      throw FormatException('Not $code: the prefix is not $prefix');
    }
    // A typed copy of the text after the prefix: the decoders read a typed
    // list much faster than a `codeUnits` sublist.
    final int n = input.length - 1;
    final body = Uint16List(n);
    int i, c;
    for (i = 0; i < n; i++) {
      c = input.codeUnitAt(i + 1);
      if (c == _padding && _unpadded) {
        throw FormatException('Padding in $code, which has none');
      }
      body[i] = c;
    }
    return codec.decoder.convert(body) as Uint8List;
  }
}
