// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' show Codec;

import 'codecs/ascii.dart';
import 'codecs/base16.dart';
import 'codecs/base2.dart';
import 'codecs/base32.dart';
import 'codecs/base36.dart';
import 'codecs/base45.dart';
import 'codecs/base58.dart';
import 'codecs/base62.dart';
import 'codecs/base64/base64.dart';
import 'codecs/base8.dart';
import 'codecs/base85/base85.dart';
import 'codecs/bech32.dart';
import 'codecs/bigint.dart';
import 'codecs/crypt/crypt_codec.dart';
import 'codecs/crypt/crypt_data.dart';
import 'codecs/imap_utf7.dart';
import 'codecs/latin1.dart';
import 'codecs/pem.dart';
import 'codecs/percent.dart';
import 'codecs/punycode.dart';
import 'codecs/quoted_printable.dart';
import 'codecs/utf16.dart';
import 'codecs/utf32.dart';
import 'codecs/utf8/utf8.dart';

/// The codecs of this library by name: every variant of the Base-N family,
/// Bech32 and SegWit addresses, Punycode, IMAP UTF-7, percent and
/// quoted-printable encoding, `BigInt`, the UTF-8, UTF-16, UTF-32,
/// ISO-8859-1 and ASCII character encodings, the crypt format, and PEM.
///
/// Each value converts in the direction of its [codec], as its `to<Name>`
/// and `from<Name>` functions do, and the type arguments say which: [encode]
/// takes an `I` and returns an `O`, and [decode] converts back.
///
/// - The Base-N family, percent and quoted-printable encoding take bytes and
///   return text, as `toHex` does: `Codecs<List<int>, String>`, which
///   [ByteEncoding] names.
/// - The character encodings take text and return bytes, as `toUtf8` does:
///   `Codecs<String, List<int>>`, which [Charset] names.
/// - Punycode and IMAP UTF-7 take text and return text:
///   `Codecs<String, String>`, which [Transcoder] names.
/// - The `BigInt` values take bytes and return a number, as `toBigInt`
///   does: `Codecs<List<int>, BigInt>`.
/// - The Bech32 values take a [Bech32Data], the SegWit value a
///   [SegwitAddress], the crypt value a [CryptData], and the PEM value a
///   [PemData], and return text.
///
/// Every byte output is a `Uint8List`.
///
/// [getByName] finds a value by its `name`, or a character encoding by any
/// of its names in the [IANA charset registry][iana], such as `UTF-16LE` or
/// `latin1`, ignoring case.
///
/// The character encodings and IMAP UTF-7 throw a [FormatException] on
/// malformed input. Their `Lenient` values, such as [utf8Lenient], decode it
/// with `U+FFFD` in place of each malformed sequence instead, and encode as
/// the others do.
///
/// [iana]: https://www.iana.org/assignments/character-sets/character-sets.xhtml
///
/// {@category Codecs by name}
enum Codecs<I, O> {
  /// Binary, with [Base2Codec.standard]: bytes to text.
  binary<List<int>, String>(Base2Codec.standard),

  /// Octal, with [Base8Codec.standard]: bytes to text.
  octal<List<int>, String>(Base8Codec.standard),

  /// Lowercase hexadecimal, with [Base16Codec.lower]: bytes to text.
  hex<List<int>, String>(Base16Codec.lower),

  /// Uppercase hexadecimal, with [Base16Codec.upper]: bytes to text.
  hexUpper<List<int>, String>(Base16Codec.upper),

  /// Base-32 of RFC 4648 with padding, with [Base32Codec.standard]: bytes to
  /// text.
  base32<List<int>, String>(Base32Codec.standard),

  /// Base-32 of RFC 4648 without padding, with
  /// [Base32Codec.standardNoPadding]: bytes to text.
  base32NoPadding<List<int>, String>(Base32Codec.standardNoPadding),

  /// Lowercase Base-32 with padding, with [Base32Codec.lowercase]: bytes to
  /// text.
  base32Lower<List<int>, String>(Base32Codec.lowercase),

  /// Lowercase Base-32 without padding, with
  /// [Base32Codec.lowercaseNoPadding]: bytes to text.
  base32LowerNoPadding<List<int>, String>(Base32Codec.lowercaseNoPadding),

  /// Base-32 with the extended hex alphabet, with [Base32Codec.hex]: bytes
  /// to text.
  base32Hex<List<int>, String>(Base32Codec.hex),

  /// Lowercase Base-32 with the extended hex alphabet, with
  /// [Base32Codec.hexLower]: bytes to text.
  base32HexLower<List<int>, String>(Base32Codec.hexLower),

  /// Crockford's Base-32, with [Base32Codec.crockford]: bytes to text.
  base32Crockford<List<int>, String>(Base32Codec.crockford),

  /// The Base-32 of Geohash, with [Base32Codec.geohash]: bytes to text.
  base32Geohash<List<int>, String>(Base32Codec.geohash),

  /// z-base-32, with [Base32Codec.z]: bytes to text.
  base32Z<List<int>, String>(Base32Codec.z),

  /// The word-safe Base-32, with [Base32Codec.wordSafe]: bytes to text.
  base32WordSafe<List<int>, String>(Base32Codec.wordSafe),

  /// Lowercase Base-36, with [Base36Codec.standard]: bytes to text.
  base36<List<int>, String>(Base36Codec.standard),

  /// Uppercase Base-36, with [Base36Codec.upper]: bytes to text.
  base36Upper<List<int>, String>(Base36Codec.upper),

  /// Base-45, with [Base45Codec.standard]: bytes to text.
  base45<List<int>, String>(Base45Codec.standard),

  /// Base-58 with the Bitcoin alphabet, with [Base58Codec.standard]: bytes to
  /// text.
  base58<List<int>, String>(Base58Codec.standard),

  /// Base-58 with the Flickr alphabet, with [Base58Codec.flickr]: bytes to
  /// text.
  base58Flickr<List<int>, String>(Base58Codec.flickr),

  /// Base-58 with the Ripple alphabet, with [Base58Codec.ripple]: bytes to
  /// text.
  base58Ripple<List<int>, String>(Base58Codec.ripple),

  /// Base-62 with uppercase letters first, with [Base62Codec.standard]: bytes
  /// to text.
  base62<List<int>, String>(Base62Codec.standard),

  /// Base-62 with lowercase letters first, with [Base62Codec.lowerFirst]:
  /// bytes to text.
  base62LowerFirst<List<int>, String>(Base62Codec.lowerFirst),

  /// Base-64 with padding, with [Base64Codec.standard]: bytes to text.
  base64<List<int>, String>(Base64Codec.standard),

  /// Base-64 without padding, with [Base64Codec.standardNoPadding]: bytes to
  /// text.
  base64NoPadding<List<int>, String>(Base64Codec.standardNoPadding),

  /// URL-safe Base-64 with padding, with [Base64Codec.urlSafe]: bytes to
  /// text.
  base64UrlSafe<List<int>, String>(Base64Codec.urlSafe),

  /// URL-safe Base-64 without padding, with [Base64Codec.urlSafeNoPadding]:
  /// bytes to text.
  base64UrlSafeNoPadding<List<int>, String>(Base64Codec.urlSafeNoPadding),

  /// MIME Base-64 in lines of 76 characters, with [Base64Codec.mime]: bytes
  /// to text.
  base64Mime<List<int>, String>(Base64Codec.mime),

  /// PEM Base-64 in lines of 64 characters, with [Base64Codec.pem]: bytes to
  /// text.
  base64Pem<List<int>, String>(Base64Codec.pem),

  /// The Base-64 of IMAP mailbox names, with [Base64Codec.imap]: bytes to
  /// text.
  base64Imap<List<int>, String>(Base64Codec.imap),

  /// The Base-64 of bcrypt, with [Base64Codec.bcrypt]: bytes to text.
  base64Bcrypt<List<int>, String>(Base64Codec.bcrypt),

  /// Ascii85, with [Base85Codec.standard]: bytes to text.
  base85<List<int>, String>(Base85Codec.standard),

  /// The Base-85 of Git, with [Base85Codec.git]: bytes to text.
  base85Git<List<int>, String>(Base85Codec.git),

  /// The Base-85 of an IPv6 address, with [Base85Codec.ipv6]: exactly 16
  /// bytes to text.
  base85Ipv6<List<int>, String>(Base85Codec.ipv6),

  /// Z85, with [Base85Codec.z85]: bytes in whole groups of 4 to text.
  z85<List<int>, String>(Base85Codec.z85),

  /// Bech32 of BIP-173, with [Bech32Codec.bech32]: a [Bech32Data] to text.
  bech32<Bech32Data, String>(Bech32Codec.bech32),

  /// Bech32m of BIP-350, with [Bech32Codec.bech32m]: a [Bech32Data] to text.
  bech32m<Bech32Data, String>(Bech32Codec.bech32m),

  /// Bech32 with no length limit, as Lightning invoices use, with
  /// [Bech32Codec.lightning]: a [Bech32Data] to text.
  bech32Lightning<Bech32Data, String>(Bech32Codec.lightning),

  /// A SegWit address of BIP-173 and BIP-350, with [SegwitCodec.standard]:
  /// a [SegwitAddress] to text.
  segwit<SegwitAddress, String>(SegwitCodec.standard),

  /// Punycode, with [PunycodeCodec.standard]: text to text.
  punycode<String, String>(PunycodeCodec.standard),

  /// Punycode of each label of a domain name, with [PunycodeCodec.domain]:
  /// text to text.
  punycodeDomain<String, String>(PunycodeCodec.domain),

  /// The modified UTF-7 of IMAP mailbox names, with [ImapUtf7Codec.standard]:
  /// text to text.
  imapUtf7<String, String>(ImapUtf7Codec.standard),

  /// The modified UTF-7 of IMAP mailbox names, decoding malformed input
  /// as `U+FFFD`, with [ImapUtf7Codec.lenient]: text to text.
  imapUtf7Lenient<String, String>(ImapUtf7Codec.lenient),

  /// Percent encoding of RFC 3986, with [PercentCodec.standard]: bytes to
  /// text.
  percent<List<int>, String>(PercentCodec.standard),

  /// Percent encoding of a URI component, with [PercentCodec.component]:
  /// bytes to text.
  percentComponent<List<int>, String>(PercentCodec.component),

  /// Percent encoding of form data, with a space as `+`, with
  /// [PercentCodec.form]: bytes to text.
  percentForm<List<int>, String>(PercentCodec.form),

  /// Quoted-printable for text, with [QuotedPrintableCodec.standard]: bytes
  /// to text.
  quotedPrintable<List<int>, String>(QuotedPrintableCodec.standard),

  /// Quoted-printable for binary data, with [QuotedPrintableCodec.binary]:
  /// bytes to text.
  quotedPrintableBinary<List<int>, String>(QuotedPrintableCodec.binary),

  /// The "Q" encoding of RFC 2047 headers, with
  /// [QuotedPrintableCodec.header]: bytes to text.
  quotedPrintableHeader<List<int>, String>(QuotedPrintableCodec.header),

  /// The bytes as one number, least significant byte first, with
  /// [BigIntCodec.lsbFirst]: bytes to a [BigInt].
  bigInt<List<int>, BigInt>(BigIntCodec.lsbFirst),

  /// The bytes as one number, most significant byte first, with
  /// [BigIntCodec.msbFirst]: bytes to a [BigInt].
  bigIntMsbFirst<List<int>, BigInt>(BigIntCodec.msbFirst),

  /// UTF-8, with [UTF8Codec.standard]: text to bytes.
  utf8<String, List<int>>(UTF8Codec.standard, ['utf-8', 'csutf8']),

  /// UTF-8, decoding malformed input as `U+FFFD`, with [UTF8Codec.lenient]:
  /// text to bytes.
  utf8Lenient<String, List<int>>(UTF8Codec.lenient),

  /// UTF-16 with a byte order mark, with [UTF16Codec.standard]: text to
  /// bytes.
  utf16<String, List<int>>(UTF16Codec.standard, ['utf-16', 'csutf16']),

  /// UTF-16 with a byte order mark, decoding malformed input as `U+FFFD`,
  /// with `UTF16Codec(bom: true, allowMalformed: true)`: text to bytes.
  utf16Lenient<String, List<int>>(
    UTF16Codec(bom: true, allowMalformed: true),
  ),

  /// UTF-16BE, with [UTF16Codec.bigEndian]: text to bytes.
  utf16be<String, List<int>>(
    UTF16Codec.bigEndian,
    ['utf-16be', 'csutf16be'],
  ),

  /// UTF-16BE, decoding malformed input as `U+FFFD`, with
  /// `UTF16Codec(allowMalformed: true)`: text to bytes.
  utf16beLenient<String, List<int>>(UTF16Codec(allowMalformed: true)),

  /// UTF-16LE, with [UTF16Codec.littleEndian]: text to bytes.
  utf16le<String, List<int>>(
    UTF16Codec.littleEndian,
    ['utf-16le', 'csutf16le'],
  ),

  /// UTF-16LE, decoding malformed input as `U+FFFD`, with
  /// `UTF16Codec(littleEndian: true, allowMalformed: true)`: text to bytes.
  utf16leLenient<String, List<int>>(
    UTF16Codec(littleEndian: true, allowMalformed: true),
  ),

  /// UTF-32 with a byte order mark, with [UTF32Codec.standard]: text to
  /// bytes.
  utf32<String, List<int>>(UTF32Codec.standard, ['utf-32', 'csutf32']),

  /// UTF-32 with a byte order mark, decoding malformed input as `U+FFFD`,
  /// with `UTF32Codec(bom: true, allowMalformed: true)`: text to bytes.
  utf32Lenient<String, List<int>>(
    UTF32Codec(bom: true, allowMalformed: true),
  ),

  /// UTF-32BE, with [UTF32Codec.bigEndian]: text to bytes.
  utf32be<String, List<int>>(
    UTF32Codec.bigEndian,
    ['utf-32be', 'csutf32be'],
  ),

  /// UTF-32BE, decoding malformed input as `U+FFFD`, with
  /// `UTF32Codec(allowMalformed: true)`: text to bytes.
  utf32beLenient<String, List<int>>(UTF32Codec(allowMalformed: true)),

  /// UTF-32LE, with [UTF32Codec.littleEndian]: text to bytes.
  utf32le<String, List<int>>(
    UTF32Codec.littleEndian,
    ['utf-32le', 'csutf32le'],
  ),

  /// UTF-32LE, decoding malformed input as `U+FFFD`, with
  /// `UTF32Codec(littleEndian: true, allowMalformed: true)`: text to bytes.
  utf32leLenient<String, List<int>>(
    UTF32Codec(littleEndian: true, allowMalformed: true),
  ),

  /// ISO-8859-1 (Latin-1), with [ISO8859Codec.standard]: text to bytes.
  latin1<String, List<int>>(ISO8859Codec.standard, [
    'iso-8859-1',
    'iso_8859-1:1987',
    'iso-ir-100',
    'iso_8859-1',
    'l1',
    'ibm819',
    'cp819',
    'csisolatin1',
  ]),

  /// ISO-8859-1 (Latin-1), decoding a value above `0xFF` as `U+FFFD`, with
  /// [ISO8859Codec.lenient]: text to bytes.
  latin1Lenient<String, List<int>>(ISO8859Codec.lenient),

  /// US-ASCII, with [ASCIICodec.standard]: text to bytes.
  ascii<String, List<int>>(ASCIICodec.standard, [
    'us-ascii',
    'iso-ir-6',
    'ansi_x3.4-1968',
    'ansi_x3.4-1986',
    'iso_646.irv:1991',
    'iso646-us',
    'us',
    'ibm367',
    'cp367',
    'csascii',
  ]),

  /// US-ASCII, decoding a value above `0x7F` as `U+FFFD`, with
  /// [ASCIICodec.lenient]: text to bytes.
  asciiLenient<String, List<int>>(ASCIICodec.lenient),

  /// The PHC string and Modular Crypt Format, with [CryptFormat], the
  /// `crypt` constant: a [CryptData] to text.
  crypt<CryptData, String>(CryptFormat()),

  /// One block of PEM text, with [PemCodec], the `pem` constant: a
  /// [PemData] to text.
  pem<PemData, String>(PemCodec());

  const Codecs(
    this.codec, [
    this._aliases = const [],
  ]);

  /// The codec instance that [encode] and [decode] use.
  final Codec<Object?, Object?> codec;

  // The IANA names of a character encoding, in lowercase, besides its own.
  final List<String> _aliases;

  /// Returns the value whose `name` is [name], or the character encoding
  /// that the [IANA charset registry][iana] names so, ignoring case. Returns
  /// `null` if [name] is `null` or names none of them.
  ///
  /// A charset name, such as `UTF-8` or `latin1`, always gives a [Charset],
  /// whose [decode] takes bytes.
  ///
  /// [iana]: https://www.iana.org/assignments/character-sets/character-sets.xhtml
  static Codecs<Object?, Object?>? getByName(String? name) {
    if (name == null) return null;
    // A scan of the const names, so that no index stays in memory.
    final key = name.toLowerCase();
    for (final value in values) {
      if (_isLowercaseOf(key, value.name)) {
        return value;
      }
      for (final alias in value._aliases) {
        if (alias == key) return value;
      }
    }
    return null;
  }

  // Whether [key] is [name] in lower case. The names are ASCII, so this
  // folds `A` to `Z` without making a lowercase copy of [name].
  static bool _isLowercaseOf(String key, String name) {
    if (key.length != name.length) return false;
    for (var i = 0; i < name.length; i++) {
      var c = name.codeUnitAt(i);
      if (c >= 0x41 && c <= 0x5A) c |= 0x20;
      if (c != key.codeUnitAt(i)) return false;
    }
    return true;
  }

  /// Encodes [input] with [codec], as its `to<Name>` function does.
  ///
  /// Throws:
  /// - [FormatException] if [codec] cannot encode the [input], such as a
  ///   character above `U+007F` for [ascii], other than 16 bytes for
  ///   [base85Ipv6], or no bytes for [bigInt].
  /// - [ArgumentError] if a [Bech32Data] word is above 5 bits, a
  ///   [SegwitAddress] program has the wrong length for its version, a
  ///   [CryptData] is invalid, or the label of a [PemData] is.
  @pragma('vm:prefer-inline')
  O encode(I input) {
    final Object out = switch (codec) {
      Base2Codec c =>
        String.fromCharCodes(c.encoder.convert(input as List<int>)),
      Base8Codec c =>
        String.fromCharCodes(c.encoder.convert(input as List<int>)),
      Base16Codec c =>
        String.fromCharCodes(c.encoder.convert(input as List<int>)),
      Base32Codec c =>
        String.fromCharCodes(c.encoder.convert(input as List<int>)),
      Base36Codec c =>
        String.fromCharCodes(c.encoder.convert(input as List<int>)),
      Base45Codec c =>
        String.fromCharCodes(c.encoder.convert(input as List<int>)),
      Base58Codec c =>
        String.fromCharCodes(c.encoder.convert(input as List<int>)),
      Base62Codec c =>
        String.fromCharCodes(c.encoder.convert(input as List<int>)),
      Base64Codec c =>
        String.fromCharCodes(c.encoder.convert(input as List<int>)),
      Base85Codec c =>
        String.fromCharCodes(c.encoder.convert(input as List<int>)),
      PunycodeCodec c => c.encoder.convert(input as String),
      ImapUtf7Codec c => c.encoder.convert(input as String),
      PercentCodec c =>
        String.fromCharCodes(c.encoder.convert(input as List<int>)),
      QuotedPrintableCodec c =>
        String.fromCharCodes(c.encoder.convert(input as List<int>)),
      UTF8Codec c => c.encoder.encode(input as String),
      UTF16Codec c => c.encoder.encode(input as String),
      UTF32Codec c => c.encoder.encode(input as String),
      ISO8859Codec c => c.encoder.encode(input as String),
      ASCIICodec c => c.encoder.encode(input as String),
      Bech32Codec c => c.encoder.convert(input as Bech32Data),
      SegwitCodec c => c.encoder.convert(input as SegwitAddress),
      BigIntCodec c => c.encoder.convert(input as List<int>),
      PemCodec c => c.encoder.convert(input as PemData),
      _ => (codec as CryptFormat).encoder.convert(input as CryptData),
    };
    return _encoded(out);
  }

  /// Decodes [encoded] with [codec], as its `from<Name>` function does.
  ///
  /// Throws:
  /// - [FormatException] if the [encoded] input is not valid for [codec],
  ///   such as a negative number for [bigInt]. The `Lenient` values decode
  ///   malformed text as `U+FFFD` instead.
  @pragma('vm:prefer-inline')
  I decode(O encoded) {
    final Object out = switch (codec) {
      Base2Codec c => c.decoder.decode(encoded as String),
      Base8Codec c => c.decoder.decode(encoded as String),
      Base16Codec c => c.decoder.decode(encoded as String),
      Base32Codec c => c.decoder.decode(encoded as String),
      Base36Codec c => c.decoder.decode(encoded as String),
      Base45Codec c => c.decoder.decode(encoded as String),
      Base58Codec c => c.decoder.decode(encoded as String),
      Base62Codec c => c.decoder.decode(encoded as String),
      Base64Codec c => c.decoder.decode(encoded as String),
      Base85Codec c => c.decoder.decode(encoded as String),
      PunycodeCodec c => c.decoder.convert(encoded as String),
      ImapUtf7Codec c => c.decoder.convert(encoded as String),
      PercentCodec c => c.decoder.decode(encoded as String),
      QuotedPrintableCodec c => c.decoder.decode(encoded as String),
      UTF8Codec c => c.decoder.decode(encoded as List<int>),
      UTF16Codec c => c.decoder.decode(encoded as List<int>),
      UTF32Codec c => c.decoder.decode(encoded as List<int>),
      ISO8859Codec c => c.decoder.decode(encoded as List<int>),
      ASCIICodec c => c.decoder.decode(encoded as List<int>),
      Bech32Codec c => c.decoder.convert(encoded as String),
      SegwitCodec c => c.decoder.convert(encoded as String),
      BigIntCodec c => c.decoder.convert(encoded as BigInt),
      PemCodec c => c.decoder.convert(encoded as String),
      _ => (codec as CryptFormat).decoder.convert(encoded as String),
    };
    return _decoded(out);
  }

  // Each value's type arguments are the direction of its codec, so these
  // casts cannot fail; the tests check every value on the VM, which still
  // checks them. dart2js would check a typed list against the generic type
  // on every call, about 15 ns, so it trusts these two casts only: the
  // input casts above still throw a TypeError for a wrong input.
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('dart2js:as:trust')
  O _encoded(Object out) => out as O;

  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('dart2js:as:trust')
  I _decoded(Object out) => out as I;
}

/// A character encoding: a [Codecs] value that takes text and returns
/// bytes, as `toUtf8` does. These are [Codecs.utf8], [Codecs.latin1],
/// [Codecs.ascii], the UTF-16 and UTF-32 values, and the `Lenient` form of
/// each: `Codecs.values.whereType<Charset>()` lists them.
///
/// ```dart
/// List<int> keyBytes(String key, [Charset charset = Codecs.utf8]) =>
///     charset.encode(key);
/// ```
///
/// Name the values through [Codecs]. `Charset.utf8` compiles too, but so
/// does `Charset.hex`, which is not a [Charset]: the alias names the type,
/// and its static members are those of every [Codecs] value.
///
/// {@category Codecs by name}
typedef Charset = Codecs<String, List<int>>;

/// A byte encoding: a [Codecs] value that takes bytes and returns text, as
/// `toHex` does. These are the Base-N, percent and quoted-printable values:
/// `Codecs.values.whereType<ByteEncoding>()` lists them.
///
/// ```dart
/// String show(List<int> digest, [ByteEncoding encoding = Codecs.hex]) =>
///     encoding.encode(digest);
/// ```
///
/// Name the values through [Codecs], as with [Charset]: `ByteEncoding.utf8`
/// compiles, but is not a [ByteEncoding].
///
/// {@category Codecs by name}
typedef ByteEncoding = Codecs<List<int>, String>;

/// A transcoder: a [Codecs] value that takes text and returns text, as
/// `toPunycode` does. These are the Punycode and IMAP UTF-7 values:
/// `Codecs.values.whereType<Transcoder>()` lists them.
///
/// ```dart
/// const Transcoder idna = Codecs.punycodeDomain;
/// idna.encode('münchen.de'); // 'xn--mnchen-3ya.de'
/// ```
///
/// Name the values through [Codecs], as with [Charset]: `Transcoder.hex`
/// compiles, but is not a [Transcoder].
///
/// {@category Codecs by name}
typedef Transcoder = Codecs<String, String>;
