// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' as cvt;
import 'dart:typed_data';

import 'base16.dart' show toHex;
import 'base16.dart' show tryFromHex;
import 'base2.dart' show toBinary;
import 'base32.dart' show toBase32;
import 'base36.dart' show toBase36;
import 'base45.dart' show toBase45;
import 'base58.dart' show toBase58;
import 'base62.dart' show toBase62;
import 'base64.dart' show toBase64;
import 'base8.dart' show toOctal;
import 'base85.dart' show toBase85;
import 'bech32.dart' show toBech32;
import 'bigint.dart' show toBigInt;
import 'codecs/base32.dart' show Base32Codec;
import 'codecs/base58.dart' show Base58Codec;
import 'codecs/base62.dart' show Base62Codec;
import 'codecs/base64/base64.dart' show Base64Codec;
import 'codecs/base85/base85.dart' show Base85Codec;
import 'codecs/bech32.dart' show Bech32Codec;
import 'codecs/multibase.dart' show Multibase;
import 'codecs/utf16.dart' show UTF16Codec;
import 'codecs/utf32.dart' show UTF32Codec;
import 'constant_time.dart' show constantTimeEquals;
import 'multibase.dart' show toMultibase;
import 'utf16.dart' show fromUtf16;
import 'utf32.dart' show fromUtf32;
import 'utf8.dart' show fromUtf8;

/// A container for digest bytes produced by a hash or encoding function.
///
/// It provides a rich set of methods to extract the underlying bytes as
/// different encoded strings (hex, binary, octal, Base-32, Base-36, Base-45,
/// Base-58, Base-62, Base-64, Base-85, Bech32, multibase),
/// `BigInt`, numbers of arbitrary length, or decode them as ASCII, UTF-8,
/// UTF-16 or UTF-32.
///
/// It also features convenient equality checks and utilities for converting
/// and comparing digests across representations.
///
/// {@category Bytes and words}
abstract class ByteCollector {
  /// Creates a new [ByteCollector].
  const ByteCollector();

  /// The collected bytes.
  Uint8List get bytes;

  /// Returns the length of this digest in bytes.
  int get length => bytes.length;

  /// Returns the byte buffer associated with this digest.
  ByteBuffer get buffer => bytes.buffer;

  /// The message digest as a string of hexadecimal digits.
  @override
  String toString() => hex();

  /// The message digest as a binary string.
  String binary() => toBinary(bytes);

  /// The message digest as an octal string.
  String octal() => toOctal(bytes);

  /// The message digest as a hexadecimal string.
  ///
  /// Parameters:
  /// - If [upper] is true, the string will be in uppercase alphabets.
  String hex([bool upper = false]) => toHex(bytes, upper: upper);

  /// The message digest as a Base-32 string.
  ///
  /// Parameters:
  /// - If [upper] is true, the output will have uppercase alphabets.
  /// - If [padding] is true, the output will have `=` padding at the end.
  /// - [codec] is the [Base32Codec] to use, such as [Base32Codec.crockford]
  ///   or [Base32Codec.z]. It overrides [upper], and [padding] can only take
  ///   away the padding it writes.
  String base32({bool upper = true, bool padding = true, Base32Codec? codec}) =>
      toBase32(bytes, lower: !upper, padding: padding, codec: codec);

  /// The message digest as a Base-64 string.
  ///
  /// Parameters:
  /// - If [urlSafe] is true, the output will have URL-safe base64 alphabets.
  /// - If [padding] is true, the output will have `=` padding at the end.
  /// - [codec] is the [Base64Codec] to use, such as [Base64Codec.bcrypt] or
  ///   [Base64Codec.mime]. It overrides [urlSafe], and [padding] can only
  ///   take away the padding it writes.
  String base64({
    bool urlSafe = false,
    bool padding = true,
    Base64Codec? codec,
  }) =>
      toBase64(bytes, padding: padding, url: urlSafe, codec: codec);

  /// The message digest as a Base-36 string.
  ///
  /// Parameters:
  /// - If [upper] is true, the output will have uppercase alphabets.
  ///
  /// Each leading zero byte is written as `0`.
  String base36({bool upper = false}) => toBase36(bytes, upper: upper);

  /// The message digest as a Base-45 string, following [RFC-9285][rfc].
  ///
  /// [rfc]: https://datatracker.ietf.org/doc/html/rfc9285
  String base45() => toBase45(bytes);

  /// The message digest as a Base-58 string.
  ///
  /// Parameters:
  /// - [codec] is the [Base58Codec] to use. Default: [Base58Codec.standard],
  ///   the Bitcoin alphabet.
  ///
  /// Each leading zero byte is written as the first character of the alphabet.
  String base58({Base58Codec codec = Base58Codec.standard}) =>
      toBase58(bytes, codec: codec);

  /// The message digest as a Base-62 string.
  ///
  /// Parameters:
  /// - If [lowerFirst] is true, the [Base62Codec.lowerFirst] alphabet
  ///   (`0-9a-zA-Z`) is used instead of [Base62Codec.standard] (`0-9A-Za-z`).
  ///
  /// Each leading zero byte is written as `0`.
  String base62({bool lowerFirst = false}) =>
      toBase62(bytes, lowerFirst: lowerFirst);

  /// The message digest as a Base-85 string.
  ///
  /// Parameters:
  /// - [codec] is the [Base85Codec] to use. Default: [Base85Codec.standard],
  ///   Ascii85.
  ///
  /// Throws:
  /// - [FormatException] if the [codec] limits the input length, and the
  ///   digest does not fit: [Base85Codec.z85] takes a multiple of 4 bytes,
  ///   and [Base85Codec.ipv6] exactly 16.
  String base85({Base85Codec codec = Base85Codec.standard}) =>
      toBase85(bytes, codec: codec);

  /// The message digest as a Bech32 string with the human-readable part
  /// [hrp].
  ///
  /// Parameters:
  /// - [hrp] is the human-readable part, such as `npub`.
  /// - If [m] is true, the checksum is Bech32m ([Bech32Codec.bech32m]) instead
  ///   of Bech32 ([Bech32Codec.bech32]).
  /// - [codec] overrides [m] when given.
  ///
  /// Throws:
  /// - [ArgumentError] if [hrp] is empty or has a character outside `!` to `~`,
  ///   or the result would be longer than the limit of the codec. The limit of
  ///   90 characters fits a digest of up to 51 bytes with a one-letter [hrp];
  ///   use [Bech32Codec.lightning] for longer ones.
  String bech32(String hrp, {bool m = false, Bech32Codec? codec}) =>
      toBech32(hrp, bytes, m: m, codec: codec);

  /// The message digest as [multibase][spec] text: the prefix character of
  /// [base], then the digest in that encoding.
  ///
  /// Parameters:
  /// - [base] is the encoding. Default: [Multibase.base58Btc] (prefix `z`),
  ///   as IPFS writes a CID.
  ///
  /// [spec]: https://github.com/multiformats/multibase
  String multibase([Multibase base = Multibase.base58Btc]) =>
      toMultibase(bytes, base);

  /// The message digest as a BigInt.
  ///
  /// If [endian] is [Endian.little], it will treat the digest bytes as a little
  /// endian number; Otherwise, if [endian] is [Endian.big], it will treat the
  /// digest bytes as a big endian number. The default is [Endian.big], the
  /// same as [number] and the usual reading of a digest as an integer.
  ///
  /// Note that the top-level `toBigInt` defaults to little endian
  /// (`msbFirst: false`) instead.
  BigInt bigInt({Endian endian = Endian.big}) =>
      toBigInt(bytes, msbFirst: endian == Endian.big);

  /// Gets an unsigned integer of [bitLength]-bit from the message digest.
  ///
  /// If [endian] is [Endian.little], it will treat the digest bytes as a little
  /// endian number; Otherwise, if [endian] is [Endian.big], it will treat the
  /// digest bytes as a big endian number. The default is [Endian.big].
  ///
  /// On the web, an `int` is a 64-bit floating point number, so results above
  /// `2^53` cannot be represented exactly. Keep [bitLength] at 53 or below for
  /// exact values on that platform.
  int number([int bitLength = 64, Endian endian = Endian.big]) {
    if (bitLength < 8 || bitLength > 64 || (bitLength & 7) > 0) {
      throw ArgumentError(
        'Invalid bit length. '
        'It must be a number between 8 to 64 and a multiple of 8.',
      );
    } else {
      bitLength >>>= 3;
    }
    // Accumulate with `* 256 +` rather than `<< 8 |` to support the web
    int result = 0;
    int n = bytes.length;
    if (endian == Endian.little) {
      for (int i = (n > bitLength ? bitLength : n) - 1; i >= 0; i--) {
        result = result * 256 + bytes[i];
      }
    } else {
      for (int i = n > bitLength ? n - bitLength : 0; i < n; i++) {
        result = result * 256 + bytes[i];
      }
    }
    return result;
  }

  /// The message digest as a string of ASCII alphabets.
  String ascii() => cvt.ascii.decode(bytes);

  /// The message digest as a string of UTF-8 alphabets.
  ///
  /// Parameters:
  /// - If [allowMalformed] is true, each ill-formed sequence decodes to
  ///   `U+FFFD` instead of throwing, as in `fromUtf8`.
  ///
  /// Throws:
  /// - [FormatException] if the bytes are not valid UTF-8, unless
  ///   [allowMalformed] is true.
  String utf8({bool allowMalformed = false}) =>
      fromUtf8(bytes, allowMalformed: allowMalformed);

  /// The message digest decoded as UTF-16 octets, as `fromUtf16` does.
  ///
  /// Parameters:
  /// - If [littleEndian] is true, the octets are read as UTF-16LE instead of
  ///   UTF-16BE, unless a byte order mark says otherwise.
  /// - If [bom] is true, a byte order mark at the start chooses the byte order
  ///   and is removed. Otherwise, it is decoded as U+FEFF.
  /// - If [allowMalformed] is true, each surrogate that is not part of a
  ///   pair, and an odd last byte, decode to `U+FFFD` instead of throwing.
  /// - [codec] overrides [littleEndian], [bom] and [allowMalformed] when
  ///   given.
  ///
  /// Throws:
  /// - [FormatException] if the digest has an odd length or a surrogate that
  ///   is not part of a pair, unless [allowMalformed] is true.
  String utf16({
    bool littleEndian = false,
    bool bom = false,
    bool allowMalformed = false,
    UTF16Codec? codec,
  }) =>
      fromUtf16(
        bytes,
        littleEndian: littleEndian,
        bom: bom,
        allowMalformed: allowMalformed,
        codec: codec,
      );

  /// The message digest decoded as UTF-32 octets, as `fromUtf32` does.
  ///
  /// Parameters:
  /// - If [littleEndian] is true, the octets are read as UTF-32LE instead of
  ///   UTF-32BE, unless a byte order mark says otherwise.
  /// - If [bom] is true, a byte order mark at the start chooses the byte order
  ///   and is removed. Otherwise, it is decoded as U+FEFF.
  /// - If [allowMalformed] is true, each code unit that is a surrogate or
  ///   above U+10FFFF, and 1 to 3 bytes left at the end, decode to `U+FFFD`
  ///   instead of throwing.
  /// - [codec] overrides [littleEndian], [bom] and [allowMalformed] when
  ///   given.
  ///
  /// Throws:
  /// - [FormatException] if the digest has a length that is not a multiple
  ///   of 4, or a code unit that is a surrogate or above U+10FFFF, unless
  ///   [allowMalformed] is true.
  String utf32({
    bool littleEndian = false,
    bool bom = false,
    bool allowMalformed = false,
    UTF32Codec? codec,
  }) =>
      fromUtf32(
        bytes,
        littleEndian: littleEndian,
        bom: bom,
        allowMalformed: allowMalformed,
        codec: codec,
      );

  /// Returns the digest in the given [encoding]
  String to(cvt.Encoding encoding) => encoding.decode(bytes);

  @override
  int get hashCode => Object.hashAll(bytes);

  /// Two [ByteCollector] instances are equal if their [bytes] are equal.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ByteCollector && isEqual(other.bytes));

  /// Checks if the message digest equals to [other].
  ///
  /// Here, the [other] can be a one of the following:
  /// - An [Iterable] containing an array of bytes
  /// - Any [ByteBuffer] or [TypedData] that will be converted to [Uint8List]
  /// - A [String], which will be treated as a hexadecimal encoded byte array
  ///
  /// A [String] is decoded as `fromHex` does: both cases match, and an odd
  /// number of digits reads as if a `0` came first, so `abcde`, `0abcde` and
  /// `0ABCDE` all equal the bytes `[0x0a, 0xbc, 0xde]`. Where the text of a
  /// MAC or digest is also kept, as in a cache of messages already seen, keep
  /// the bytes or the [hex] of the digest, not the text as given.
  ///
  /// This function will return True if all bytes in the [other] matches with
  /// the [bytes] of this object. If the length does not match, the type of
  /// [other] is not supported, or a [String] is not valid hexadecimal, it
  /// returns False immediately.
  ///
  /// For distinct byte arrays, [constantTimeEquals] checks every byte
  /// when lengths match. Identity, type and length checks may return early.
  /// Hex decoding and collecting an iterable can take data-dependent time.
  /// For MACs and digests, pass already decoded bytes. Dart runtimes do
  /// not guarantee constant execution time.
  bool isEqual(Object? other) {
    if (identical(this, other)) {
      return true;
    } else if (other is ByteCollector) {
      return isEqual(other.bytes);
    } else if (other is ByteBuffer) {
      return isEqual(Uint8List.view(other));
    } else if (other is TypedData && other is! Uint8List) {
      return isEqual(
        Uint8List.view(other.buffer, other.offsetInBytes, other.lengthInBytes),
      );
    } else if (other is String) {
      // A string that is not valid hexadecimal cannot match these bytes.
      final decoded = tryFromHex(other);
      return decoded != null && isEqual(decoded);
    } else if (other is List<int>) {
      return constantTimeEquals(bytes, other);
    } else if (other is Iterable<int>) {
      return isEqual(List<int>.of(other));
    }
    return false;
  }
}
