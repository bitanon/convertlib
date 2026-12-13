<h1 align="center">convertlib</h1>

<p align="center">
  <b>Fast, error-resilient, zero-dependency codecs for Dart.</b>
</p>

<p align="center">
  Binary &middot; Octal &middot; Hex &middot; Base-32 &middot; Base-36 &middot; Base-45 &middot; Base-58 &middot; Base-62 &middot; Base-64 &middot; Base-85 &middot; Bech32 &middot; Punycode &middot; IMAP UTF-7 &middot; Multibase &middot; Percent / URL &middot; Quoted-Printable &middot; BigInt &middot; UTF-8/16/32 &middot; ISO-8859-1 &middot; ASCII &middot; PHC / Modular Crypt
</p>

<p align="center">
  <a href="https://pub.dev/packages/convertlib"><img src="https://img.shields.io/pub/v/convertlib?label=pub" alt="package version"></a>
  <a href="https://dart.dev/resources/whats-new#dart-3-0"><img src="https://img.shields.io/badge/dart-%3e%3d%203.0.0-39f?logo=dart" alt="dart support"></a>
  <a href="https://pub.dev/packages/convertlib/score"><img src="https://img.shields.io/pub/likes/convertlib?logo=dart" alt="likes"></a>
  <a href="https://pub.dev/packages/convertlib/score"><img src="https://img.shields.io/pub/points/convertlib?logo=dart&amp;color=teal" alt="pub points"></a>
  <a href="https://codecov.io/gh/bitanon/convertlib"><img src="https://codecov.io/gh/bitanon/convertlib/graph/badge.svg?token=ISIYJ8MNI0" alt="codecov"></a>
  <a href="https://github.com/bitanon/convertlib/actions/workflows/test.yml"><img src="https://github.com/bitanon/convertlib/actions/workflows/test.yml/badge.svg?branch=main" alt="test"></a>
</p>

<p align="center">
  Docs, guides, benchmarks and API reference: <a href="https://bitanon.dev/convertlib/"><b>bitanon.dev/convertlib</b></a>
</p>

A pure-Dart library of fast, error-resilient codecs: binary, octal, hex,
Base-32, Base-36, Base-45, Base-58, Base-62, Base-64, Base-85, Bech32, Punycode,
IMAP UTF-7, multibase, percent (URL) encoding, quoted-printable, BigInt,
UTF-8, UTF-16, UTF-32, ISO-8859-1 (Latin-1), ASCII, and the PHC / Modular
Crypt Format — with a rich set of alphabet variants, optional padding, and zero dependencies.

`convertlib` is the foundation layer of a three-package family:

<p align="center">
  <a href="https://pub.dev/packages/convertlib"><img src="https://img.shields.io/badge/convertlib-success?style=for-the-badge&amp;logo=dart" alt="convertlib"></a>
  &rarr;
  <a href="https://pub.dev/packages/hashlib"><img src="https://img.shields.io/badge/hashlib-blue?style=for-the-badge&amp;logo=dart" alt="hashlib"></a>
  &rarr;
  <a href="https://pub.dev/packages/cipherlib"><img src="https://img.shields.io/badge/cipherlib-informational?style=for-the-badge&amp;logo=dart" alt="cipherlib"></a>
</p>

Both `hashlib` (hashes, MACs, KDFs) and `cipherlib` (ciphers, AEAD, ML-KEM)
build on it, reusing its codecs to render digests, keys, and ciphertext as
text. It carries no runtime dependencies of its own.

## ✨ Highlights

|     | Feature                               | What you get                                                                                                                                                                                                                                                                                               |
| :-: | ------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 🌍  | **Runs on every platform**            | Pure Dart with no native code or FFI — the same library works on the VM, Flutter (Android, iOS, Windows, macOS, Linux), and the web (dart2js and dart2wasm).                                                                                                                                               |
| 📦  | **Zero dependencies**                 | Nothing is pulled into your dependency tree.                                                                                                                                                                                                                                                               |
| 🔡  | **Broad coverage**                    | Base-2, Base-8, Base-16, Base-32, Base-36, Base-45, Base-58, Base-62, Base-64, Base-85, Bech32, Punycode, IMAP UTF-7, multibase, percent (URL) encoding, quoted-printable, BigInt, UTF-8, UTF-16, UTF-32, ISO-8859-1, ASCII, and the PHC / Modular Crypt Format, each with a symmetrical `to`/`from` pair. |
| 🎛️  | **Many alphabet variants**            | RFC 4648 standard, base32hex, Crockford, z-base-32, geohash, word-safe, URL/filename-safe Base-64, bcrypt, IMAP, and line-wrapped MIME and PEM.                                                                                                                                                            |
| ✳️  | **Optional padding**                  | Encode and decode with or without `=` padding.                                                                                                                                                                                                                                                             |
| 🛡️  | **Error resilient**                   | Decoders accept case and alphabet variations where the encoding allows it, and raise typed errors on genuinely invalid input.                                                                                                                                                                              |
| 🧩  | **Convenient output**                 | Results integrate with `ByteCollector`, the digest container shared with `hashlib`, for one-call re-encoding.                                                                                                                                                                                              |
| ⚙️  | **Bytes or strings, throwing or not** | Every encoder has a `to<Name>Bytes` twin returning a `Uint8List`, every decoder a non-throwing `tryFrom<Name>` returning `null`, plus top-level `constantTimeEquals` and typed-data helpers (`toUint8List`, `asUint8List`, words, numbers).                                                                |

## 📦 Install

```sh
dart pub add convertlib
```

A single import allows access to every codec:

```dart
import 'package:convertlib/convertlib.dart';
```

Full API reference:
[convertlib library](https://pub.dev/documentation/convertlib/latest/convertlib/convertlib-library.html).

## ⚡ Quickstart

Every codec exposes a `to<Name>` encoder and a `from<Name>` decoder that are
exact inverses of each other:

<!-- file: example/quickstart_example.dart -->

```dart
import 'package:convertlib/convertlib.dart';

void main() {
  final data = toUtf8('convertlib');

  // Encode the same bytes in a few common ways
  final hex = toHex(data);
  final b64 = toBase64(data);
  final b32 = toBase32(data);

  print('bytes  : $data');
  print('hex    : $hex');
  print('base64 : $b64');
  print('base32 : $b32');

  // Every encoder has an exact inverse
  print('decoded: ${fromUtf8(fromHex(hex))}');
  print('match  : ${fromUtf8(fromBase64(b64)) == 'convertlib'}');
}
```

Every snippet in this README is also a runnable program in the
[example](https://github.com/bitanon/convertlib/tree/main/example) folder.

## 🧬 Supported codecs

| Encoding              | Class                  | Encode                                        | Decode                                          |                  Source                  |
| --------------------- | ---------------------- | --------------------------------------------- | ----------------------------------------------- | :--------------------------------------: |
| Binary (Base-2)       | `Base2Codec`           | `toBinary`, `toBinaryBytes`                   | `fromBinary`, `tryFromBinary`                   |                    —                     |
| Octal (Base-8)        | `Base8Codec`           | `toOctal`, `toOctalBytes`                     | `fromOctal`, `tryFromOctal`                     |                    —                     |
| Hexadecimal (Base-16) | `Base16Codec`          | `toHex`, `toHexBytes`                         | `fromHex`, `tryFromHex`                         |           [RFC-4648][rfc4648]            |
| Base-32               | `Base32Codec`          | `toBase32`, `toBase32Bytes`                   | `fromBase32`, `tryFromBase32`                   |           [RFC-4648][rfc4648]            |
| Base-36               | `Base36Codec`          | `toBase36`, `toBase36Bytes`                   | `fromBase36`, `tryFromBase36`                   |                    —                     |
| Base-45               | `Base45Codec`          | `toBase45`, `toBase45Bytes`                   | `fromBase45`, `tryFromBase45`                   |           [RFC-9285][rfc9285]            |
| Base-58               | `Base58Codec`          | `toBase58`, `toBase58Bytes`                   | `fromBase58`, `tryFromBase58`                   |             [Draft][base58]              |
| Base-62               | `Base62Codec`          | `toBase62`, `toBase62Bytes`                   | `fromBase62`, `tryFromBase62`                   |                    —                     |
| Base-64               | `Base64Codec`          | `toBase64`, `toBase64Bytes`                   | `fromBase64`, `tryFromBase64`                   |           [RFC-4648][rfc4648]            |
| Base-85               | `Base85Codec`          | `toBase85`, `toBase85Bytes`                   | `fromBase85`, `tryFromBase85`                   |      [Ascii85][ascii85], [Z85][z85]      |
| Bech32                | `Bech32Codec`          | `toBech32`                                    | `fromBech32`, `tryFromBech32`                   |   [BIP-173][bip173], [BIP-350][bip350]   |
| SegWit address        | `SegwitCodec`          | `toSegwitAddress`                             | `fromSegwitAddress`, `tryFromSegwitAddress`     |   [BIP-173][bip173], [BIP-350][bip350]   |
| Punycode              | `PunycodeCodec`        | `toPunycode`                                  | `fromPunycode`, `tryFromPunycode`               | [RFC-3492][rfc3492], [RFC-3490][rfc3490] |
| IMAP UTF-7            | `ImapUtf7Codec`        | `toImapUtf7`                                  | `fromImapUtf7`, `tryFromImapUtf7`               |           [RFC-3501][rfc3501]            |
| Multibase             | `Multibase`            | `toMultibase`                                 | `fromMultibase`, `tryFromMultibase`             |          [Multibase][multibase]          |
| Percent (URL)         | `PercentCodec`         | `toPercent`, `toPercentBytes`                 | `fromPercent`, `tryFromPercent`                 |           [RFC-3986][rfc3986]            |
| Quoted-Printable      | `QuotedPrintableCodec` | `toQuotedPrintable`, `toQuotedPrintableBytes` | `fromQuotedPrintable`, `tryFromQuotedPrintable` | [RFC-2045][rfc2045], [RFC-2047][rfc2047] |
| BigInt                | `BigIntCodec`          | `toBigInt`                                    | `fromBigInt`, `tryFromBigInt`                   |                    —                     |
| UTF-8                 | `UTF8Codec`            | `toUtf8`                                      | `fromUtf8`, `tryFromUtf8`                       |           [RFC-3629][rfc3629]            |
| UTF-16                | `UTF16Codec`           | `toUtf16`                                     | `fromUtf16`, `tryFromUtf16`                     |           [RFC-2781][rfc2781]            |
| UTF-32                | `UTF32Codec`           | `toUtf32`                                     | `fromUtf32`, `tryFromUtf32`                     |           [Unicode §3.9][u39]            |
| ISO-8859-1 (Latin-1)  | `ISO8859Codec`         | `toLatin1`                                    | `fromLatin1`, `tryFromLatin1`                   |        [ISO/IEC 8859-1][iso8859]         |
| ASCII                 | `ASCIICodec`           | `toAscii`                                     | `fromAscii`, `tryFromAscii`                     |             [RFC-20][rfc20]              |
| Modular Crypt Format  | `CryptFormat`          | `toCrypt`                                     | `fromCrypt`                                     |         [PHC string format][phc]         |

[rfc4648]: https://datatracker.ietf.org/doc/html/rfc4648
[rfc3629]: https://datatracker.ietf.org/doc/html/rfc3629
[rfc2781]: https://datatracker.ietf.org/doc/html/rfc2781
[u39]: https://www.unicode.org/versions/Unicode15.0.0/ch03.pdf
[iso8859]: https://en.wikipedia.org/wiki/ISO/IEC_8859-1
[rfc20]: https://datatracker.ietf.org/doc/html/rfc20
[rfc9285]: https://www.rfc-editor.org/rfc/rfc9285
[base58]: https://datatracker.ietf.org/doc/html/draft-msporny-base58-03
[ascii85]: https://en.wikipedia.org/wiki/Ascii85
[z85]: https://rfc.zeromq.org/spec/32/
[bip173]: https://github.com/bitcoin/bips/blob/master/bip-0173.mediawiki
[bip350]: https://github.com/bitcoin/bips/blob/master/bip-0350.mediawiki
[rfc3492]: https://www.rfc-editor.org/rfc/rfc3492
[rfc3501]: https://datatracker.ietf.org/doc/html/rfc3501#section-5.1.3
[multibase]: https://github.com/multiformats/multibase
[rfc3490]: https://www.rfc-editor.org/rfc/rfc3490
[rfc3986]: https://www.rfc-editor.org/rfc/rfc3986#section-2.1
[rfc2045]: https://datatracker.ietf.org/doc/html/rfc2045#section-6.7
[rfc2047]: https://datatracker.ietf.org/doc/html/rfc2047#section-4.2
[phc]: https://github.com/C2SP/C2SP/blob/main/phc-strings.md

### 🔤 Variants

Each codec ships its variants as `static const` instances. Pick one with the
flags of `to<Name>`/`from<Name>`, or pass any instance as `codec:`. The
[API reference](https://pub.dev/documentation/convertlib/latest/convertlib/convertlib-library.html)
documents the exact behavior of each.

**Alphabets** (the default is listed first):

| Variant                  | Flag               | Alphabet                                                                                   |
| ------------------------ | ------------------ | ------------------------------------------------------------------------------------------ |
| `Base16Codec.lower`      |                    | `0123456789abcdef`                                                                         |
| `Base16Codec.upper`      | `upper: true`      | `0123456789ABCDEF`                                                                         |
| `Base32Codec.standard`   |                    | `ABCDEFGHIJKLMNOPQRSTUVWXYZ234567`                                                         |
| `Base32Codec.lowercase`  | `lower: true`      | `abcdefghijklmnopqrstuvwxyz234567`                                                         |
| `Base32Codec.hex`        |                    | `0123456789ABCDEFGHIJKLMNOPQRSTUV`                                                         |
| `Base32Codec.hexLower`   |                    | `0123456789abcdefghijklmnopqrstuv`                                                         |
| `Base32Codec.crockford`  |                    | `0123456789ABCDEFGHJKMNPQRSTVWXYZ`                                                         |
| `Base32Codec.geohash`    |                    | `0123456789bcdefghjkmnpqrstuvwxyz`                                                         |
| `Base32Codec.z`          |                    | `ybndrfg8ejkmcpqxot1uwisza345h769`                                                         |
| `Base32Codec.wordSafe`   |                    | `23456789CFGHJMPQRVWXcfghjmpqrvwx`                                                         |
| `Base36Codec.standard`   |                    | `0123456789abcdefghijklmnopqrstuvwxyz`                                                     |
| `Base36Codec.upper`      | `upper: true`      | `0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ`                                                     |
| `Base45Codec.standard`   |                    | `0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:` (with a space)                             |
| `Base58Codec.standard`   |                    | `123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz` (Bitcoin)                     |
| `Base58Codec.flickr`     |                    | `123456789abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ`                               |
| `Base58Codec.ripple`     |                    | `rpshnaf39wBUDNEGHJKLM4PQRST7VWXYZ2bcdeCg65jkm8oFqi1tuvAxyz`                               |
| `Base62Codec.standard`   |                    | `0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz`                           |
| `Base62Codec.lowerFirst` | `lowerFirst: true` | `0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ`                           |
| `Base64Codec.standard`   |                    | `A-Za-z0-9+/`                                                                              |
| `Base64Codec.urlSafe`    | `url: true`        | `A-Za-z0-9-_`                                                                              |
| `Base64Codec.bcrypt`     |                    | `./A-Za-z0-9`                                                                              |
| `Base64Codec.imap`       |                    | `A-Za-z0-9+,`                                                                              |
| `Base85Codec.standard`   |                    | `!` to `u` (Ascii85; `z` for a zero group)                                                 |
| `Base85Codec.z85`        |                    | `0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ.-:+=^!/*?&<>()[]{}@%$#`    |
| `Base85Codec.git`        |                    | ``0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz!#$%&()*+-;<=>?@^_`{\|}~`` |

Base-32 and Base-64 take `padding:` to add or drop `=`. Base-36, Base-58 and
Base-62 read the input as one number, writing each leading zero byte as the
first character of the alphabet. Crockford decodes `I`/`L` as `1` and `O` as
`0`.

**Formats** (the default is listed first):

| Codec                        | Variants                                                                                                     | Flags                                      |
| ---------------------------- | ------------------------------------------------------------------------------------------------------------ | ------------------------------------------ |
| `Base64Codec`                | `mime` (76 columns, CRLF), `pem` (64 columns, LF), `wrapped(lineLength, lineSeparator: ...)`                 |                                            |
| `Base85Codec`                | `ipv6` (RFC 1924: 16 bytes as one 20-character number)                                                       |                                            |
| `Bech32Codec`                | `bech32` (BIP-173), `bech32m` (BIP-350, for a new format), `lightning` (no length limit)                     | `m: true`                                  |
| `PunycodeCodec`              | `standard` (`bücher` ⇄ `bcher-kva`), `domain` (`münchen.de` ⇄ `xn--mnchen-3ya.de`)                           | `domain: true`                             |
| `ImapUtf7Codec`              | `standard` (strict decoding), `lenient`                                                                      | `lenient: true`                            |
| `PercentCodec`               | `standard` (RFC 3986), `component` (`encodeURIComponent`), `form` (space as `+`), `custom(...)`              | `component: true`, `form: true`            |
| `QuotedPrintableCodec`       | `standard` (text), `binary` (escapes CRLF too), `header` (RFC 2047 "Q")                                      | `binary: true`, `header: true`             |
| `BigIntCodec`                | `lsbFirst`, `msbFirst`                                                                                       | `msbFirst: true`                           |
| `UTF8Codec`                  | `standard` (throws), `lenient` (`U+FFFD`)                                                                    | `allowMalformed: true`                     |
| `ISO8859Codec`, `ASCIICodec` | `standard` (throws), `lenient` (`U+FFFD` when decoding)                                                      | `allowMalformed: true`                     |
| `UTF16Codec`, `UTF32Codec`   | `bigEndian`, `littleEndian`, `standard` (byte order mark), or any combination as a `const` constructor       | `littleEndian:`, `bom:`, `allowMalformed:` |
| `Multibase`                  | every encoding of the [multibase table][multibase] except `proquint` and `base256emoji`; the prefix names it | `bases:` (accept only these)               |

### 🗂️ Codecs by name

The `Codecs` enum names a codec instance of each variant above, 52 in all,
like `hex`, `base32Crockford`, `z85`, `percentForm`, `punycodeDomain` and
`utf16le`. Left out are Bech32, multibase and BigInt, the `lenient`
instances, and the codecs a constructor makes (`Base64Codec.wrapped`,
`PercentCodec.custom`, other UTF-16 and UTF-32 combinations). `encode` and
`decode` keep the direction of the codec, and the type arguments say which:

| Values                                   | `encode`      | Type                        |
| ---------------------------------------- | ------------- | --------------------------- |
| Base-N, percent, quoted-printable        | bytes to text | `Codecs<List<int>, String>` |
| UTF-8, UTF-16, UTF-32, ISO-8859-1, ASCII | text to bytes | `Codecs<String, List<int>>` |
| Punycode, IMAP UTF-7                     | text to text  | `Codecs<String, String>`    |

`Codecs.getByName` finds a value by its name, or a character encoding by any
of its [IANA charset names][iana-charsets], ignoring case, and returns `null`
for any other name. It gives the convertlib codec: `UTF-8` gives
`Codecs.utf8`, whose encoder throws on an unpaired surrogate where the one of
`dart:convert` writes `U+FFFD`.

```dart
Codecs.hex.encode([0xde, 0xad]); // 'dead'
Codecs.utf16le.encode('A€'); // [0x41, 0x00, 0xAC, 0x20]
Codecs.punycodeDomain.encode('münchen.de'); // 'xn--mnchen-3ya.de'

// The charset of a Content-Type header
final charset = Codecs.getByName('UTF-16LE'); // Codecs.utf16le
if (charset is Codecs<String, List<int>>) {
  print(charset.decode(body));
}
```

[iana-charsets]: https://www.iana.org/assignments/character-sets/character-sets.xhtml

### 🧰 Bytes, non-throwing decode, constant-time compare, and typed data

- **Byte output** — the `to<Name>Bytes` encoders in the table above return the
  encoded ASCII as a `Uint8List`, skipping the intermediate `String`.
- **Non-throwing decoders** — the `tryFrom<Name>` decoders return `null` instead
  of throwing a `FormatException` on invalid input.
- **Constant-time compare** — `constantTimeEquals(a, b)` compares two byte lists
  without exiting early on the first mismatch, for verifying MACs and digests.
  It and `ByteCollector.isEqual` are the only constant-time code: the
  encoders and decoders look up tables and branch on the data, so their
  timing depends on it.
- **Typed data** — `toUint8List` copies any list of bytes into a new
  `Uint8List`, faster than `Uint8List.fromList`, and `asUint8List` returns
  one without copying when its memory already holds the bytes (with
  `clip: false`, an element outside `0..255` throws instead of being
  clipped);
  `toUint64List`/`asUint64List`/`fromUint64Words`,
  `toUint32List`/`asUint32List`/`fromUint32Words` and
  `toUint16List`/`asUint16List`/`fromUint16Words` convert between bytes and
  words in either byte order (the `as` forms without a copy where they can;
  the 64-bit ones are VM-only, as dart2js has no `Uint64List`);
  `fromNumber`/`toNumber` convert an integer to and from 1 to 8 bytes;
  `readUint16/32/64` and `writeUint16/32/64` read and write a word at any
  offset of a byte list.
- **Streaming** — encoders and decoders support chunked conversion, so
  `encoder.bind(stream)` converts a stream as it arrives, with the same output
  as converting it whole. See [Streaming](#streaming) for the exceptions.
- **Low-level building blocks** — the generic converters `BitEncoder`/
  `BitDecoder`, `ByteEncoder`/`ByteDecoder`, and `AlphabetEncoder`/
  `AlphabetDecoder` are exported for building custom codecs.

### 📥 ByteCollector

`ByteCollector` is the byte container shared with `hashlib`, holding the output
of a hash or encoding function and re-encoding it on demand:

| Method / getter                     | Description                                              |
| ----------------------------------- | -------------------------------------------------------- |
| `bytes`                             | Raw bytes as `Uint8List`                                 |
| `length`                            | Number of bytes                                          |
| `buffer`                            | The backing `ByteBuffer`                                 |
| `hex([upper])`                      | Hexadecimal string (optionally uppercase)                |
| `binary()` / `octal()`              | Binary / octal string representation                     |
| `base32({upper, padding, codec})`   | Base-32 encoding, in any `Base32Codec` alphabet          |
| `base64({urlSafe, padding, codec})` | Base-64 encoding, in any `Base64Codec` alphabet          |
| `base36({upper})`                   | Base-36 encoding                                         |
| `base45()`                          | Base-45 encoding (RFC 9285)                              |
| `base58({codec})`                   | Base-58 encoding (Bitcoin alphabet default)              |
| `base62({lowerFirst})`              | Base-62 encoding                                         |
| `base85({codec})`                   | Base-85 encoding (Ascii85 default)                       |
| `bech32(hrp, {m, codec})`           | Bech32 / Bech32m string with the human-readable `hrp`    |
| `multibase([base])`                 | Multibase text (`base58btc` default, as an IPFS CID)     |
| `bigInt({endian})`                  | Interprets the bytes as a `BigInt` (big endian default)  |
| `number([bitLength, endian])`       | Reads an unsigned integer of the given bit-length        |
| `ascii()` / `utf8()`                | Decodes bytes as ASCII / UTF-8 (`allowMalformed`)        |
| `utf16()` / `utf32()`               | Decodes bytes as UTF-16 / UTF-32 (endian, BOM)           |
| `to(encoding)`                      | Decodes bytes with a given `dart:convert` `Encoding`     |
| `isEqual(other)`                    | Constant-time compare against bytes, buffer, or hex text |

## 🍳 Recipes

### Base-32 alphabet variants

The same bytes, rendered in each supported Base-32 alphabet — useful for
human-friendly identifiers (Crockford), URLs (z-base-32), or geospatial codes
(geohash):

<!-- file: example/base32_variants_example.dart -->

```dart
import 'package:convertlib/convertlib.dart';

void main() {
  final data = toUtf8('Hello, convertlib!');

  print('standard   : ${toBase32(data)}');
  print('lowercase  : ${toBase32(data, lower: true)}');
  print('no padding : ${toBase32(data, padding: false)}');
  print('base32hex  : ${toBase32(data, codec: Base32Codec.hex)}');
  print('crockford  : ${toBase32(data, codec: Base32Codec.crockford)}');
  print('z-base-32  : ${toBase32(data, codec: Base32Codec.z)}');
  print('geohash    : ${toBase32(data, codec: Base32Codec.geohash)}');
  print('word-safe  : ${toBase32(data, codec: Base32Codec.wordSafe)}');

  // Decoding is the exact inverse of encoding
  final back = fromBase32(toBase32(data));
  print('roundtrip  : ${fromUtf8(back)}');
}
```

### URL-safe and unpadded Base-64

For tokens embedded in URLs or JSON, drop the padding and switch to the
URL/filename-safe alphabet:

<!-- file: example/base64_example.dart -->

```dart
import 'package:convertlib/convertlib.dart';

void main() {
  final data = toUtf8('a >> b, c/d');

  print('standard    : ${toBase64(data)}');
  print('url-safe    : ${toBase64(data, url: true)}');
  print('no padding  : ${toBase64(data, url: true, padding: false)}');
  print('bcrypt      : ${toBase64(data, codec: Base64Codec.bcrypt)}');
  print('imap        : ${toBase64(data, codec: Base64Codec.imap)}');

  // MIME wraps lines at 76 columns with CRLF, PEM at 64 with LF, and both
  // skip line breaks and other characters outside the alphabet when decoding.
  final pem = toBase64(List.filled(60, 0xff), codec: Base64Codec.pem);
  print('pem         :\n$pem');
  final mime = fromBase64('YSA+PiBi\r\nLCBjL2Q=', codec: Base64Codec.mime);
  print('mime decode : ${fromUtf8(mime)}');

  // Decode back to the original bytes
  final back = fromBase64(toBase64(data, url: true));
  print('roundtrip   : ${fromUtf8(back)}');
}
```

### BigInt ↔ bytes

Read a byte sequence as an arbitrary-precision integer and back. Combine with
`BigInt.toRadixString` for a decimal (or any-base) string representation:

<!-- file: example/decimal_example.dart -->

```dart
import 'package:convertlib/convertlib.dart';

void main() {
  var input = [0x3, 0xF1];
  print("input => $input");
  var encoded = toBigInt(input).toRadixString(10);
  print("to decimal => $encoded");
  var decoded = fromBigInt(BigInt.parse(encoded, radix: 10));
  print("from decimal => $decoded");
}
```

### Streaming

Every encoder and decoder is a `Converter`, so `bind` converts a stream chunk
by chunk:

```dart
import 'dart:io';

import 'package:convertlib/convertlib.dart';

Future<void> main() async {
  // Encode a file to Base-64 without reading it into memory at once.
  final out = File('photo.b64').openWrite();
  await out.addStream(
    Base64Codec.standard.encoder
        .bind(File('photo.jpg').openRead())
        .cast<List<int>>(),
  );
  await out.close();

  // Decode UTF-8 as it arrives; a character split between chunks is kept
  // until the rest of it arrives.
  final text = await UTF8Codec.standard.decoder
      .bind(Stream.fromIterable([
        [0x68, 0xE2, 0x82],
        [0xAC]
      ]))
      .map(String.fromCharCodes)
      .join();
  print(text); // h€
}
```

The output is the same as converting the whole input at once, with three
exceptions:

- Base-36, Base-58, Base-62, and the IPv6 form of Base-85 read the whole input
  as one number, so their `startChunkedConversion` throws an
  `UnsupportedError`.
- Hex and binary put a partial group first (`fromHex('abc')` is
  `[0x0a, 0xbc]`), so a stream throws a `FormatException` if it ends with an
  odd number of hex digits, or a number of binary digits that is not a
  multiple of 8.
- Octal also groups from the end, so it converts the whole stream when it
  closes.

### PHC / Modular Crypt Format

Build and parse password-hash strings such as
`$argon2id$v=19$m=65536,t=3,p=4$...$...`. The builder Base-64 encodes salt and
hash bytes for you, and `fromCrypt` gives the fields back as typed accessors:

<!-- file: example/crypt_example.dart -->

```dart
import 'package:convertlib/convertlib.dart';

void main() {
  // Build a PHC / Modular Crypt Format string from its parts.
  // `saltBytes` and `hashBytes` are Base-64 encoded (no padding) for you.
  final data = CryptData.builder('argon2id')
      .version('19')
      .param('m', 65536)
      .param('t', 3)
      .param('p', 4)
      .saltBytes(toUtf8('a-16-byte-salt!!'))
      .hashBytes(List.generate(32, (i) => i))
      .build();

  final encoded = toCrypt(data);
  print('encoded : $encoded');

  // Parse the string back into its structured fields.
  final parsed = fromCrypt(encoded);
  print('id      : ${parsed.id}');
  print('version : ${parsed.versionInt()}');
  print('m,t,p   : ${parsed.getIntParam('m')}, '
      '${parsed.getIntParam('t')}, ${parsed.getIntParam('p')}');
  print('salt    : ${fromUtf8(parsed.saltBytes()!)}');
  print('hash    : ${toHex(parsed.hashBytes()!)}');
}
```

## 🧪 Testing and reliability

Codecs are trivial to get subtly wrong. It is not enough to check just the
`decode(encode(x)) == x` round-trips alone. For example: a dropped bit mask
can produce output that still passes round-trips cleanly. This package is
tested against that failure mode directly:

- **Expectations come from outside the code.** Every codec is checked against
  official vectors (RFC 4648 "foobar", RFC 3629 UTF-8 boundaries, PHC / bcrypt
  strings) **and** differentially against independent reference implementations:
  `dart:convert`, [`base_codecs`][base_codecs], and [`base32`][base32], so a
  consistently-wrong codec cannot hide behind a passing round-trip.
- **Wide input coverage.**
  - Randomized round-trips at every length from 0 to 99 for each alphabet variant
  - Full-range Unicode code points and surrogate-pair handling for UTF-8
  - Per-instance assertions of the exact alphabet string each codec emits,
    which catch miscopied lookup tables.
- **Failure paths are asserted, not assumed.** Malformed UTF-8, invalid
  characters, and exhaustive invalid-length sweeps all verify that a typed
  error is raised (with the exact message and offset), never a silent wrong
  result.
- **Every platform.** The suite runs on the Dart VM, Node.js (JavaScript), and
  Chrome (WASM) in CI across Dart SDK 3.0 and stable on Linux, macOS, and Windows.
  Special care has been given for the web, where integers behave differently.
- **Regressions stay fixed.** Real bugs found in the past (a word-safe Base-32
  table accidentally copied from z-base-32, a dropped `& 0x3F` mask in the
  UTF-8 decoder, a `ByteCollector.isEqual` self-comparison) each have a
  permanent, externally-anchored regression test, and a differential fuzz
  harness re-checks the codecs against the reference implementations.

Because correctness is anchored to independent references rather than the
package's own agreement with itself, `convertlib` is safe to rely on in
production. If you do hit a discrepancy, please [open an issue] and include
your input and the expected output.

[base32]: https://pub.dev/packages/base32
[base_codecs]: https://pub.dev/packages/base_codecs
[open an issue]: https://github.com/bitanon/convertlib/issues

<!-- file: BENCHMARK.md -->
## 🚀 Benchmarks

### Libraries

- **Convertlib** : https://pub.dev/packages/convertlib
- **Base Codecs** : https://pub.dev/packages/base_codecs
- **Base32** : https://pub.dev/packages/base32
- **Base X** : https://pub.dev/packages/base_x
- **Charset** : https://pub.dev/packages/charset
- **Convert** : https://pub.dev/packages/convert
- **Hex** : https://pub.dev/packages/hex
- **PointyCastle** : https://pub.dev/packages/pointycastle
- **Dart Convert** : https://api.dart.dev/stable/dart-convert/dart-convert-library.html

> UTF-8 throughput is measured per source code point, not per byte.
> Crypt throughput is measured per character of the hash string.
> Base-36, Base-58 and Base-62 are quadratic in the input size, so they are measured only up to 1KB; larger cells are left empty.

### Encoding

<table>
<thead>
  <tr>
    <th>Codec</th>
    <th>Library</th>
    <th>1MB message</th>
    <th>1KB message</th>
    <th>32B message</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td>Base-2</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.37 Gbps</b> ±9.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.48 Gbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.93 Gbps</b> ±2.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.38 Gbps</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.55 Gbps</b> ±3.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.88 Gbps</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.61 Gbps</b> ±3.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.58 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.84 Gbps</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.3 Gbps ±0.8% &#128315;3.54x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>4.05 Gbps ±1.4% &#128315;1.63x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>3.25 Gbps ±0.9% &#128315;1.49x</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>177 Mbps ±0.7% &#128315;26.03x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>166 Mbps ±0.8% &#128315;39.68x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>161 Mbps ±0.8% &#128315;30.12x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>146 Mbps ±0.4% &#128315;31.67x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>137 Mbps ±1% &#128315;48.06x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>134 Mbps ±0.9% &#128315;36.27x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.97 Gbps</b> ±2.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.83 Gbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.55 Gbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>339 Mbps ±0.7% &#128315;14.67x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>274 Mbps ±0.4% &#128315;24.97x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>243 Mbps ±0.5% &#128315;18.75x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>206 Kbps ±8% &#128315;24118.66x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>66.15 Mbps ±0.4% &#128315;103.24x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>68.46 Mbps ±0.5% &#128315;66.43x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>236 Mbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.35 Gbps</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt + pointycastle</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.29 Mbps ±2.9% &#128315;44.54x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>20.2 Mbps ±1% &#128315;66.84x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.1 Gbps</b> ±3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.09 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.11 Gbps</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>187 Mbps</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.72 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.38 Mbps ±0.3% &#128315;78.72x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>57.91 Mbps ±0.4% &#128315;29.77x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>250 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.52 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.08 Mbps ±0.1% &#128315;61.44x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>52.82 Mbps ±0.7% &#128315;28.71x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.57 Gbps</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.69 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.29 Gbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████░░░░░░</code> <br> <small>3.44 Gbps ±2.2% &#128315;1.62x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>4.34 Gbps ±0.4% &#128315;1.77x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>3.11 Gbps ±0.5% &#128315;1.7x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.63 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.06 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.45 Gbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>1.98 Gbps ±1.1% &#128315;2.34x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>2.67 Gbps ±0.3% &#128315;2.27x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.39 Gbps ±1% &#128315;3.2x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.72 Gbps</b> ±2.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.28 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.57 Gbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.39 Gbps ±1.3% &#128315;1.97x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>2.87 Gbps ±1.1% &#128315;2.19x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.18 Gbps ±0.3% &#128315;2.09x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.3 Gbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.47 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.08 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>908 Mbps</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>998 Mbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>975 Mbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.18 Gbps</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.41 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.32 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.85 Gbps</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.27 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.73 Gbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>507 Mbps ±5.2% &#128315;3.65x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>534 Mbps ±5.4% &#128315;4.25x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>369 Mbps ±6.9% &#128315;4.7x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.56 Gbps</b> ±3.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.93 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.55 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.89 Gbps</b> ±5.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.69 Gbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.05 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████░░░░░</code> <br> <small>1.94 Gbps ±2% &#128315;1.49x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>2.22 Gbps ±0.8% &#128315;1.66x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>1.84 Gbps ±0.7% &#128315;1.66x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>7.41 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.68 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.77 Gbps</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████░░░░░░░░</code> <br> <small>3.62 Gbps ±3.2% &#128315;2.04x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>4.24 Gbps ±0.3% &#128315;2.05x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>3.2 Gbps ±1% &#128315;2.43x</small></td>
  </tr>
  <tr>
    <td>UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.36 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.86 Gbps</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.42 Gbps</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.56 Gbps</b> ±5.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.48 Gbps</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.81 Gbps</b> ±6% &#127775;</small></td>
  </tr>
  <tr>
    <td>charset</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>395 Mbps ±5.4% &#128315;6.48x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>610 Mbps ±1% &#128315;5.71x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>631 Mbps ±1.5% &#128315;4.45x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ISO-8859-1</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>9.8 Gbps</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.82 Gbps</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>9.34 Gbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████████</code> <br> <small>9.75 Gbps ±2.4% &#128315;1.01x</small></td>
    <td><code>████████████████</code> <br> <small>11.67 Gbps ±1.8% &#128315;1.01x</small></td>
    <td><code>███████████████░</code> <br> <small>9.03 Gbps ±1.5% &#128315;1.03x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ASCII</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>9.64 Gbps</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.76 Gbps</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>9.29 Gbps</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████████</code> <br> <small>9.63 Gbps ±1.1% &#128315;1x</small></td>
    <td><code>████████████████</code> <br> <small>11.71 Gbps ±1.9% &#128315;1x</small></td>
    <td><code>███████████████░</code> <br> <small>8.91 Gbps ±1.8% &#128315;1.04x</small></td>
  </tr>
</tbody>
</table>

### Decoding

<table>
<thead>
  <tr>
    <th>Codec</th>
    <th>Library</th>
    <th>1MB message</th>
    <th>1KB message</th>
    <th>32B message</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td>Base-2</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>333 Mbps</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.12 Gbps</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.4 Gbps</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.59 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.13 Gbps</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.49 Gbps</b> ±1.9% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.03 Gbps</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.4 Gbps</b> ±3.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.37 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>788 Mbps ±1.4% &#128315;3.85x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>1.51 Gbps ±1.8% &#128315;2.25x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>1.43 Gbps ±1.8% &#128315;2.36x</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>279 Mbps ±2.6% &#128315;10.84x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>370 Mbps ±3.8% &#128315;9.19x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>424 Mbps ±1.9% &#128315;7.95x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>280 Mbps ±3.1% &#128315;10.82x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>347 Mbps ±2.9% &#128315;9.81x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>414 Mbps ±0.8% &#128315;8.15x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.81 Gbps</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.07 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.24 Gbps</b> ±1.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>240 Mbps ±2.7% &#128315;15.87x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>276 Mbps ±2.3% &#128315;14.73x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>314 Mbps ±1.7% &#128315;10.3x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>102 Mbps ±2% &#128315;37.51x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>161 Mbps ±0.6% &#128315;25.21x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>134 Mbps ±1.2% &#128315;24.19x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>525 Mbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.97 Gbps</b> ±1.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt + pointycastle</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>27.37 Mbps ±1.3% &#128315;19.18x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>64.76 Mbps ±1.7% &#128315;30.41x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.39 Gbps</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.83 Gbps</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.17 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>511 Mbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.14 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.49 Mbps ±0.9% &#128315;205.1x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>68.75 Mbps ±0.8% &#128315;31.16x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>525 Mbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.15 Gbps</b> ±1.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.65 Mbps ±0.8% &#128315;93.01x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>180 Mbps ±0.5% &#128315;11.98x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.54 Gbps</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.95 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.18 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.29 Gbps ±1.3% &#128315;1.98x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.4 Gbps ±0.2% &#128315;2.06x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>1.99 Gbps ±1.1% &#128315;2.1x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.38 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.02 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.24 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>43.95 Mbps ±1% &#128315;122.52x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>50.48 Mbps ±0.7% &#128315;119.18x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>44.3 Mbps ±0.7% &#128315;95.73x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.38 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.03 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.6 Gbps</b> ±0.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>57.28 Mbps ±1.3% &#128315;93.87x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>56.68 Mbps ±1.9% &#128315;106.44x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>54.73 Mbps ±1.2% &#128315;84.1x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>810 Mbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.03 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>858 Mbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>668 Mbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>695 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>723 Mbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>610 Mbps</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>610 Mbps</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>508 Mbps</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.64 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.75 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.43 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>229 Mbps ±0.7% &#128315;7.15x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>500 Mbps ±0.9% &#128315;3.49x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>443 Mbps ±0.5% &#128315;3.22x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.41 Gbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.68 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.07 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.36 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.5 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>██████████████░░</code> <br> <small>1.16 Gbps ±0.4%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████████░</code> <br> <small>1.3 Gbps ±1% &#128315;1.05x</small></td>
    <td><code>███████████████░</code> <br> <small>1.43 Gbps ±0.3% &#128315;1.05x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.29 Gbps</b> ±0.5% &#128314;1.11x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>26.65 Gbps</b> ±5.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>95.28 Gbps</b> ±10.8% &#127775;</small></td>
    <td><code>████████████░░░░</code> <br> <small>9.25 Gbps ±0.4%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████████░</code> <br> <small>24.81 Gbps ±4.6% &#128315;1.07x</small></td>
    <td><code>████████████████</code> <br> <small>94.52 Gbps ±1.5% &#128315;1.01x</small></td>
    <td><code>████████████████</code> <br> <small><b>12.01 Gbps</b> ±2% &#128314;1.3x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (Latin-1)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.2 Gbps</b> ±4.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.89 Gbps</b> ±6.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small>3 Gbps ±0.2%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████░░░░░░</code> <br> <small>3.35 Gbps ±0.5% &#128315;1.55x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>3.68 Gbps ±0.7% &#128315;1.87x</small></td>
    <td><code>████████████████</code> <br> <small><b>3.08 Gbps</b> ±7% &#128314;1.03x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (Cyrillic)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small>1.79 Gbps ±1.3%</small></td>
    <td><code>████████████████</code> <br> <small><b>2.03 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small>1.63 Gbps ±0.9%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████████</code> <br> <small><b>1.81 Gbps</b> ±1.7% &#128314;1.01x</small></td>
    <td><code>███████████████░</code> <br> <small>1.96 Gbps ±0.8% &#128315;1.04x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.68 Gbps</b> ±0.3% &#128314;1.03x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (CJK)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.63 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.79 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>███████████████░</code> <br> <small>1.07 Gbps ±0.3%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>█████████████░░░</code> <br> <small>1.29 Gbps ±0.8% &#128315;1.26x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.34 Gbps ±0.5% &#128315;1.34x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.16 Gbps</b> ±0.2% &#128314;1.08x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.48 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.66 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.1 Gbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>charset</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>109 Mbps ±3.6% &#128315;13.6x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>204 Mbps ±1.1% &#128315;8.14x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>176 Mbps ±0.7% &#128315;6.22x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.33 Gbps</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.49 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.01 Gbps</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>charset</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>265 Mbps ±1.8% &#128315;5.01x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>325 Mbps ±0.5% &#128315;4.6x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>281 Mbps ±0.7% &#128315;3.58x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ISO-8859-1</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>28.72 Gbps</b> ±6.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>192 Gbps</b> ±8.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>19.44 Gbps</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.79 Gbps ±1.6% &#128315;10.3x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.32 Gbps ±0.7% &#128315;57.96x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.71 Gbps ±0.8% &#128315;7.19x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ASCII</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>20.75 Gbps</b> ±3.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>51.28 Gbps</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>10.47 Gbps</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.81 Gbps ±0.9% &#128315;7.39x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.31 Gbps ±0.2% &#128315;15.49x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>2.71 Gbps ±0.5% &#128315;3.87x</small></td>
  </tr>
</tbody>
</table>

### BigInt

<table>
<thead>
  <tr>
    <th>Codec</th>
    <th>Library</th>
    <th>4KB message</th>
    <th>256B message</th>
    <th>32B message</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td rowspan="3">bytes → BigInt</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>530 Mbps</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>620 Mbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>728 Mbps</b> ±2% &#127775;</small></td>
  </tr>
  <tr>
    <td>hex + BigInt.parse</td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>202 Mbps ±10.5% &#128315;2.62x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>197 Mbps ±1.4% &#128315;3.15x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>104 Mbps ±1.2% &#128315;7.02x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.16 Mbps ±2% &#128315;40.26x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>111 Mbps ±0.5% &#128315;5.57x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>200 Mbps ±0.5% &#128315;3.64x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BigInt → bytes</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>998 Mbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.14 Gbps</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.21 Gbps</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>toRadixString + fromHex</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>150 Mbps ±1% &#128315;6.64x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>148 Mbps ±1.4% &#128315;7.68x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>136 Mbps ±2.1% &#128315;8.83x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>40.97 Mbps ±2% &#128315;24.35x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>232 Mbps ±0.9% &#128315;4.91x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>323 Mbps ±0.7% &#128315;3.73x</small></td>
  </tr>
</tbody>
</table>

### Crypt

<table>
<thead>
  <tr>
    <th>Codec</th>
    <th>Library</th>
    <th>argon2id (96 chars)</th>
    <th>bcrypt (60 chars)</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td>fromCrypt</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.06 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.48 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>toCrypt</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>716 Mbps</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.28 Gbps</b> ±1% &#127775;</small></td>
  </tr>
</tbody>
</table>

> Measured on 16 logical processors; windows "Windows 10 Pro for Workstations" 10.0 (Build 19045); Dart 3.14.3 (stable) (Tue Dec 8 00:01:08 2026 -0800) on "windows_x64", AOT
<!-- end BENCHMARK.md -->

## 📄 License

BSD 3-Clause License. See the [LICENSE](LICENSE) file for details. Issues and
contributions are welcome at
[github.com/bitanon/convertlib](https://github.com/bitanon/convertlib).
