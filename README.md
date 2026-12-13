<h1 align="center">convertlib</h1>

<p align="center">
  <b>Fast, lenient, zero-dependency codecs for Dart.</b>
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

A pure-Dart library of fast, lenient codecs: binary, octal, hex, Base-32,
Base-36, Base-45, Base-58, Base-62, Base-64, Base-85, Bech32, Punycode, IMAP
UTF-7, multibase, percent (URL) encoding, quoted-printable, BigInt, UTF-8,
UTF-16, UTF-32, ISO-8859-1 (Latin-1), ASCII, and the PHC / Modular Crypt
Format, with many alphabet variants and optional padding.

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

|     | Feature                       | What you get                                                                                                                                                  |
| :-: | ----------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 🔡  | **Broad coverage**            | Base-2/8/16/32/36/45/58/62/64/85, Bech32, multibase, Punycode, percent, quoted-printable, UTF-8/16/32, IMAP UTF-7, ASCII, Latin-1, BigInt, and PHC / MCF.     |
| ⚡  | **Fast**                      | Fastest in 140 of the 145 benchmarks against `dart:convert`, `convert`, `base_codecs` and others; only UTF-8 decoding of 32-byte input trails `dart:convert`. |
| 🧪  | **Tested against references** | Codecs are checked against official test vectors and other libraries' output, with fuzzing, on the VM, Node.js and Wasm, on Linux, macOS and Windows.         |
| 🌍  | **Runs on every platform**    | Pure Dart with zero dependencies and no FFI — runs on the VM, Flutter (Android, iOS, Windows, macOS, Linux), and the web (dart2js and dart2wasm).             |
| 🍃  | **Tiny memory footprint**     | Importing costs nothing: your app holds only the codecs it calls, and a call keeps nothing but its output. See [memory](#-memory-footprint).                  |
| 🎛️  | **Many alphabet variants**    | RFC 4648, base32hex, Crockford, z-base-32, geohash, word-safe, URL-safe Base-64, bcrypt, IMAP, and line-wrapped MIME and PEM, with or without `=` padding.    |
| 🗂️  | **Pick a codec at run time**  | The `Codecs` enum holds 69 variants, to pick from a list or by name, IANA charsets such as `UTF-16LE` included, typed by direction as `Charset` and more.     |
| 🛡️  | **Lenient**                   | Decoders accept case and alphabet variations where the encoding allows, and raise typed errors that name the position of bad input, never its content.        |
| 🧩  | **Convenient output**         | `ByteCollector`, the container shared with `hashlib`, holds hash output and re-encodes it to hex, Base-64, Base-58, Bech32, BigInt and more in one call.      |

## 📦 Install

```sh
dart pub add convertlib
```

One import brings in every codec:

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

  // The Codecs enum names every codec, to pick one at run time
  final codec = Codecs.getByName('base58');
  if (codec is Codecs<List<int>, String>) {
    print('base58 : ${codec.encode(data)}');
  }
}
```

Every codec is also a value of the `Codecs` enum, as the last lines show:
`Codecs.base58.encode(data)` gives what `toBase58(data)` does. Use a value
to choose a codec at run time, by name or from a list; Codecs by name below
lists them all.

This quickstart and most recipes below are also runnable programs in the
[example](https://github.com/bitanon/convertlib/tree/main/example) folder.

## 📚 Guides

For using convertlib:

- [Getting started](doc/guide/getting-started.md): encode and decode, and the
  three ways to reach a codec
- [Choosing a codec](doc/guide/choosing-a-codec.md): the format and variant for
  a URL, an email, a QR code or a person
- [Errors and untrusted input](doc/guide/errors-and-untrusted-input.md): what
  decoders accept and reject, input limits and secrets

For working on convertlib:

- [Architecture](doc/develop/architecture.md): the layers, the converter
  classes, and how a call reaches a converter
- [Contributing](doc/develop/contributing.md): setup, the checks every change
  passes, and adding a codec end to end

For both, the [Vocabulary](doc/vocabulary.md) explains the words the guides and
the API use.

## 🧬 Supported codecs

Each codec has a `to<Name>` and a `from<Name>` function, a class with a
`static const` instance per variant, and a `Codecs` value for the default
variant of its functions. Every `from<Name>` but `fromCrypt` has a
`tryFrom<Name>` twin that returns `null` for invalid input, and the Base-N,
percent and quoted-printable encoders have a `to<Name>Bytes` twin that
returns the ASCII codes of the text. Multibase, an enum of its own, has no
`Codecs` value.

| Encoding                                                    | Functions                                  | Class                  | `Codecs`          |
| ----------------------------------------------------------- | ------------------------------------------ | ---------------------- | ----------------- |
| Binary, Base-2                                              | `toBinary`, `fromBinary`                   | `Base2Codec`           | `binary`          |
| Octal, Base-8                                               | `toOctal`, `fromOctal`                     | `Base8Codec`           | `octal`           |
| Hexadecimal, Base-16 ([RFC-4648][rfc4648])                  | `toHex`, `fromHex`                         | `Base16Codec`          | `hex`             |
| Base-32 ([RFC-4648][rfc4648])                               | `toBase32`, `fromBase32`                   | `Base32Codec`          | `base32`          |
| Base-36                                                     | `toBase36`, `fromBase36`                   | `Base36Codec`          | `base36`          |
| Base-45 ([RFC-9285][rfc9285])                               | `toBase45`, `fromBase45`                   | `Base45Codec`          | `base45`          |
| Base-58 ([draft][base58])                                   | `toBase58`, `fromBase58`                   | `Base58Codec`          | `base58`          |
| Base-62                                                     | `toBase62`, `fromBase62`                   | `Base62Codec`          | `base62`          |
| Base-64 ([RFC-4648][rfc4648])                               | `toBase64`, `fromBase64`                   | `Base64Codec`          | `base64`          |
| Base-85 ([Ascii85][ascii85], [Z85][z85])                    | `toBase85`, `fromBase85`                   | `Base85Codec`          | `base85`          |
| Bech32 ([BIP-173][bip173], [BIP-350][bip350])               | `toBech32`, `fromBech32`                   | `Bech32Codec`          | `bech32`          |
| SegWit address ([BIP-173][bip173], [BIP-350][bip350])       | `toSegwitAddress`, `fromSegwitAddress`     | `SegwitCodec`          | `segwit`          |
| Punycode ([RFC-3492][rfc3492], [RFC-3490][rfc3490])         | `toPunycode`, `fromPunycode`               | `PunycodeCodec`        | `punycode`        |
| IMAP UTF-7 ([RFC-3501][rfc3501])                            | `toImapUtf7`, `fromImapUtf7`               | `ImapUtf7Codec`        | `imapUtf7`        |
| Multibase ([spec][multibase])                               | `toMultibase`, `fromMultibase`             | `Multibase`            | —                 |
| Percent, URL ([RFC-3986][rfc3986])                          | `toPercent`, `fromPercent`                 | `PercentCodec`         | `percent`         |
| Quoted-Printable ([RFC-2045][rfc2045], [RFC-2047][rfc2047]) | `toQuotedPrintable`, `fromQuotedPrintable` | `QuotedPrintableCodec` | `quotedPrintable` |
| BigInt                                                      | `toBigInt`, `fromBigInt`                   | `BigIntCodec`          | `bigInt`          |
| UTF-8 ([RFC-3629][rfc3629])                                 | `toUtf8`, `fromUtf8`                       | `UTF8Codec`            | `utf8`            |
| UTF-16 ([RFC-2781][rfc2781])                                | `toUtf16`, `fromUtf16`                     | `UTF16Codec`           | `utf16be`         |
| UTF-32 ([Unicode §3.9][u39])                                | `toUtf32`, `fromUtf32`                     | `UTF32Codec`           | `utf32be`         |
| ISO-8859-1, Latin-1 ([ISO/IEC 8859-1][iso8859])             | `toLatin1`, `fromLatin1`                   | `ISO8859Codec`         | `latin1`          |
| ASCII ([RFC-20][rfc20])                                     | `toAscii`, `fromAscii`                     | `ASCIICodec`           | `ascii`           |
| Modular Crypt Format ([PHC string format][phc])             | `toCrypt`, `fromCrypt`                     | `CryptFormat`          | `crypt`           |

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
flags of `to<Name>`/`from<Name>`, pass any instance as `codec:`, or use its
`Codecs` value. The
[API reference](https://pub.dev/documentation/convertlib/latest/convertlib/convertlib-library.html)
documents the exact behavior of each.

**Alphabets** (the default is listed first):

| Variant                  | `Codecs`           | Alphabet                                                              |
| ------------------------ | ------------------ | --------------------------------------------------------------------- |
| `Base16Codec.lower`      | `hex`              | `0-9a-f`                                                              |
| `Base16Codec.upper`      | `hexUpper`         | `0-9A-F`                                                              |
| `Base32Codec.standard`   | `base32`           | `A-Z2-7`                                                              |
| `Base32Codec.lowercase`  | `base32Lower`      | `a-z2-7`                                                              |
| `Base32Codec.hex`        | `base32Hex`        | `0-9A-V`                                                              |
| `Base32Codec.hexLower`   | `base32HexLower`   | `0-9a-v`                                                              |
| `Base32Codec.crockford`  | `base32Crockford`  | `0-9A-Z` without `ILOU`                                               |
| `Base32Codec.geohash`    | `base32Geohash`    | `0-9b-z` without `ilo`                                                |
| `Base32Codec.z`          | `base32Z`          | `ybndrfg8ejkmcpqxot1uwisza345h769`                                    |
| `Base32Codec.wordSafe`   | `base32WordSafe`   | `2-9`, then `CFGHJMPQRVWX` and `cfghjmpqrvwx`                         |
| `Base36Codec.standard`   | `base36`           | `0-9a-z`                                                              |
| `Base36Codec.upper`      | `base36Upper`      | `0-9A-Z`                                                              |
| `Base45Codec.standard`   | `base45`           | `0-9A-Z`, a space, and `$%*+-./:`                                     |
| `Base58Codec.standard`   | `base58`           | `1-9A-Za-z` without `IOl` (Bitcoin)                                   |
| `Base58Codec.flickr`     | `base58Flickr`     | `1-9a-zA-Z` without `lIO`                                             |
| `Base58Codec.ripple`     | `base58Ripple`     | `rpshnaf39wBUDNEGHJKLM4PQRST7`, then `VWXYZ2bcdeCg65jkm8oFqi1tuvAxyz` |
| `Base62Codec.standard`   | `base62`           | `0-9A-Za-z`                                                           |
| `Base62Codec.lowerFirst` | `base62LowerFirst` | `0-9a-zA-Z`                                                           |
| `Base64Codec.standard`   | `base64`           | `A-Za-z0-9+/`                                                         |
| `Base64Codec.urlSafe`    | `base64UrlSafe`    | `A-Za-z0-9-_`                                                         |
| `Base64Codec.bcrypt`     | `base64Bcrypt`     | `./A-Za-z0-9`                                                         |
| `Base64Codec.imap`       | `base64Imap`       | `A-Za-z0-9+,`                                                         |
| `Base85Codec.standard`   | `base85`           | `!` to `u` (Ascii85; `z` for a zero group)                            |
| `Base85Codec.z85`        | `z85`              | `0-9a-zA-Z`, then `.-:+=^!/*?&<>()[]{}@%$#`                           |
| `Base85Codec.git`        | `base85Git`        | `0-9A-Za-z`, then ``!#$%&()*+-;<=>?@^_`{\|}~``                        |

In the functions, `upper: true` picks the upper-case hex and Base-36,
`lower: true` the lower-case Base-32, `lowerFirst: true` the other Base-62
order, and `url: true` the URL-safe Base-64. Base-32 and Base-64 take
`padding:` to add or drop `=`, and their `NoPadding` instances drop it, as
do `Codecs.base32NoPadding`, `base32LowerNoPadding`, `base64NoPadding` and
`base64UrlSafeNoPadding`. Crockford decodes `I`/`L` as `1` and `O` as `0`.
Base-36, Base-58 and Base-62 read the input as one number, writing each
leading zero byte as the first character of the alphabet. Their time grows
with the square of the input length, so limit the length of untrusted input.

**Formats** (the default is listed first):

| Codec                        | Variants                                                                                                     | `Codecs`                                                                               |
| ---------------------------- | ------------------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------- |
| `Base64Codec`                | `mime` (76 columns, CRLF), `pem` (64 columns, LF), `wrapped(lineLength, lineSeparator: ...)`                 | `base64Mime`, `base64Pem`                                                              |
| `Base85Codec`                | `ipv6` (RFC 1924: 16 bytes as one 20-character number)                                                       | `base85Ipv6`                                                                           |
| `Bech32Codec`                | `bech32` (BIP-173), `bech32m` (BIP-350, for a new format), `lightning` (no length limit)                     | `bech32`, `bech32m`, `bech32Lightning`                                                 |
| `PunycodeCodec`              | `standard` (`bücher` ⇄ `bcher-kva`), `domain` (`münchen.de` ⇄ `xn--mnchen-3ya.de`)                           | `punycode`, `punycodeDomain`                                                           |
| `ImapUtf7Codec`              | `standard` (strict decoding), `lenient`                                                                      | `imapUtf7`, `imapUtf7Lenient`                                                          |
| `PercentCodec`               | `standard` (RFC 3986), `component` (`encodeURIComponent`), `form` (space as `+`), `custom(...)`              | `percent`, `percentComponent`, `percentForm`                                           |
| `QuotedPrintableCodec`       | `standard` (text), `binary` (escapes CRLF too), `header` (RFC 2047 "Q")                                      | `quotedPrintable`, `quotedPrintableBinary`, `quotedPrintableHeader`                    |
| `BigIntCodec`                | `lsbFirst`, `msbFirst`                                                                                       | `bigInt`, `bigIntMsbFirst`                                                             |
| `UTF8Codec`                  | `standard` (throws), `lenient` (`U+FFFD`)                                                                    | `utf8`, `utf8Lenient`                                                                  |
| `ISO8859Codec`, `ASCIICodec` | `standard` (throws), `lenient` (`U+FFFD` when decoding)                                                      | `latin1`, `latin1Lenient`, `ascii`, `asciiLenient`                                     |
| `UTF16Codec`, `UTF32Codec`   | `bigEndian`, `littleEndian`, `standard` (byte order mark), or any combination as a `const` constructor       | `utf16be`, `utf16le`, `utf16`, `utf32be`, `utf32le`, `utf32`, each also with `Lenient` |
| `Multibase`                  | every encoding of the [multibase table][multibase] except `proquint` and `base256emoji`; the prefix names it | —                                                                                      |

In the functions, `m: true` picks Bech32m, `domain: true` the Punycode of a
domain, `component: true` or `form: true` a percent variant, `binary: true`
or `header: true` a quoted-printable one, and `msbFirst: true` the
big-endian `BigInt` order. `lenient: true` for IMAP UTF-7, and
`allowMalformed: true` for a character encoding, decode malformed text as
`U+FFFD`. `littleEndian:` and `bom:` set the byte order and the byte order
mark of UTF-16 and UTF-32, and `bases:` limits what `fromMultibase` accepts.

### 🗂️ Codecs by name

The `Codecs` enum holds every variant above as a value, 69 in all, named in
the `Codecs` columns of the tables: `hex`, `base32Crockford`, `z85`,
`utf16le`, `utf8Lenient` and the rest. A value does what the functions do, so
`Codecs.base32Crockford.encode(bytes)` gives what
`toBase32(bytes, codec: Base32Codec.crockford)` does. Use one to choose a
codec at run time, by name or from a list. `encode` and `decode` keep the
direction of the codec, and the type arguments say which:

| Values                                   | `encode`                  | Type                            | Alias          |
| ---------------------------------------- | ------------------------- | ------------------------------- | -------------- |
| Base-N, percent, quoted-printable        | bytes to text             | `Codecs<List<int>, String>`     | `ByteEncoding` |
| UTF-8, UTF-16, UTF-32, ISO-8859-1, ASCII | text to bytes             | `Codecs<String, List<int>>`     | `Charset`      |
| Punycode, IMAP UTF-7                     | text to text              | `Codecs<String, String>`        | `Transcoder`   |
| BigInt                                   | bytes to a number         | `Codecs<List<int>, BigInt>`     |                |
| Bech32                                   | a `Bech32Data` to text    | `Codecs<Bech32Data, String>`    |                |
| SegWit address                           | a `SegwitAddress` to text | `Codecs<SegwitAddress, String>` |                |
| Modular Crypt Format                     | a `CryptData` to text     | `Codecs<CryptData, String>`     |                |

The aliases name the three types that hold many values, for a parameter or a
variable that takes one of them, as in `Charset charset = Codecs.utf8`.

The `Lenient` values, such as `Codecs.utf8Lenient`, decode malformed text as
`U+FFFD` instead of throwing, and encode as the others do.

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
if (charset is Charset) {
  print(charset.decode(body));
}
```

Left out are multibase, an enum of its own (`Multibase`), and the codecs a
constructor makes from your parameters (`Base64Codec.wrapped`,
`PercentCodec.custom`, and UTF-16 or UTF-32 little-endian with a byte order
mark). Use their classes or functions.

[iana-charsets]: https://www.iana.org/assignments/character-sets/character-sets.xhtml

### 🧰 More tools

- **Byte output** — the `to<Name>Bytes` encoders in the table above return the
  encoded ASCII as a `Uint8List`, skipping the intermediate `String`.
- **Non-throwing decoders** — the `tryFrom<Name>` decoders return `null` instead
  of throwing a `FormatException` on invalid input.
- **Constant-time compare** — `constantTimeEquals(a, b)` compares two byte lists
  without exiting early on the first mismatch, for verifying MACs and digests.
  It and `ByteCollector.isEqual` are the only constant-time code: the
  encoders and decoders look up tables and branch on the data, so their
  timing depends on it.
- **Typed data**:
  - `toUint8List` copies any list of bytes into a new `Uint8List`, faster
    than `Uint8List.fromList`. `asUint8List` returns one without copying
    when its memory already holds the bytes; with `clip: false`, an element
    outside `0..255` throws instead of being clipped.
  - `toUint64List`/`asUint64List`/`fromUint64Words`,
    `toUint32List`/`asUint32List`/`fromUint32Words` and
    `toUint16List`/`asUint16List`/`fromUint16Words` convert between bytes
    and words in either byte order. The 64-bit ones are VM-only, as dart2js
    has no `Uint64List`.
  - The `as` forms return a view of their input where they can, so writing
    to the result, or zeroing it, changes the input too.
  - `fromNumber`/`toNumber` convert an integer to and from 1 to 8 bytes.
  - `readUint16/32/64` and `writeUint16/32/64` read and write a word at any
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

## 🍃 Memory footprint

**convertlib** costs only what your app calls. The figures below come from native
AOT builds (`dart compile exe`, 64-bit), each compared with the same program
without the call, and measured before the first call. They shift by a few KiB
between runs, platforms and Dart versions.

**Importing costs nothing.** The compiler keeps only the code your app can
call and the constants that code reads. Importing convertlib without calling
it adds no bytes to the executable or to memory.

**Each codec you call adds its code and constant tables.** Its alphabets and
lookup tables are small, and they load when your app starts:

| Your app calls                                              | Executable size | Memory at startup |
| ----------------------------------------------------------- | --------------: | ----------------: |
| `toHex`, `toBase32`, `toBase64`, `toBase85`, `toPercent`    |   +0.5 to 1 KiB |       +0 to 8 KiB |
| `toBase58`, `toLatin1`, `toAscii`, `toImapUtf7`, `toBech32` |   +1 to 2.5 KiB |       +0 to 8 KiB |
| `toUtf8`, `toUtf16`, `toUtf32`, `toBigInt`                  | +2.5 to 4.5 KiB |       +4 to 8 KiB |
| `toPunycode`                                                |         +19 KiB |           +20 KiB |
| `toCrypt`                                                   |         +38 KiB |           +28 KiB |
| `toMultibase`, `fromMultibase`                              |         +38 KiB |          +104 KiB |
| `Codecs.getByName`, or any `Codecs` value                   |         +55 KiB |          +132 KiB |
| every codec in convertlib                                   |        +214 KiB |          +324 KiB |

Each row includes the matching `from` function, such as `fromHex`. `Multibase`
and `Codecs` reach every codec they name, so they cost more than one codec.

**A call keeps nothing but its output.** convertlib has no caches and no
state outside the objects you create. Besides its output, a call allocates
scratch space of at most 4 bytes per input element, freed when it returns:
UTF-8, for one, writes into a buffer of the worst-case size and returns a
trimmed copy. Base-36, Base-58, Base-62 and `BigInt` also hold an array about
the size of the input while they run.

**A stream holds only an incomplete group.** A chunked conversion
([Streaming](#streaming)) keeps the end of a chunk that does not make a whole
group until the next chunk arrives. Base-8 keeps the whole input until
`close`, and Base-36, Base-58, Base-62 and the IPv6 form of Base-85 do not
stream.

## 🍳 Recipes

### Base-32 alphabet variants

The same bytes in each Base-32 alphabet: Crockford and z-base-32 for
identifiers people read and type, word-safe for codes that must not spell
words, and geohash for locations:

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

Codecs are easy to get subtly wrong, and a round-trip
(`decode(encode(x)) == x`) alone cannot tell: a codec with a dropped bit mask
can still round-trip cleanly. So this package is tested against that failure
mode directly:

- **Expectations come from outside the code.** Every codec is checked against
  official vectors (RFC 4648 "foobar", RFC 3629 UTF-8 boundaries, PHC / bcrypt
  strings) **and** differentially against independent reference implementations:
  `dart:convert`, [`base_codecs`][base_codecs], and [`base32`][base32], so a
  consistently-wrong codec cannot hide behind a passing round-trip.
- **Wide input coverage.**
  - Randomized round-trips at every length from 0 to 99 for each alphabet
    variant.
  - Full-range Unicode code points and surrogate-pair handling for UTF-8.
  - Per-instance assertions of the exact alphabet string each codec emits,
    which catch miscopied lookup tables.
- **Failure paths are asserted, not assumed.** Malformed UTF-8, invalid
  characters, and exhaustive invalid-length sweeps all verify that a typed
  error is raised (with the exact message and position), never a silent wrong
  result.
- **Every platform.** The suite runs on the Dart VM, Node.js (JavaScript), and
  Chrome (WASM) in CI, with Dart SDK 3.0 and stable, on Linux, macOS, and
  Windows. The web gets special care, as its integers behave differently.
- **Regressions stay fixed.** Real bugs found in the past (a word-safe Base-32
  table accidentally copied from z-base-32, a dropped `& 0x3F` mask in the
  UTF-8 decoder, a `ByteCollector.isEqual` self-comparison) each have a
  permanent, externally-anchored regression test, and a differential fuzz
  harness re-checks the codecs against the reference implementations.

Because correctness is anchored to independent references rather than the
package's own agreement with itself, `convertlib` is safe to rely on in
production. If you do hit a discrepancy, please [open an issue] and include
your input and the expected output.

[SECURITY.md] says what the package does not protect against, such as timing
of the codecs and secrets left in memory, and how to report a vulnerability.

[base32]: https://pub.dev/packages/base32
[base_codecs]: https://pub.dev/packages/base_codecs
[open an issue]: https://github.com/bitanon/convertlib/issues
[SECURITY.md]: https://github.com/bitanon/convertlib/blob/main/SECURITY.md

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
    <td><code>████████████████</code> <br> <small><b>1.55 Gbps</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.48 Gbps</b> ±2.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.93 Gbps</b> ±2.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.57 Gbps</b> ±3.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.52 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.95 Gbps</b> ±2.1% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.91 Gbps</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.59 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.81 Gbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>1.32 Gbps ±1.4% &#128315;3.72x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>4.05 Gbps ±0.3% &#128315;1.63x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>3.14 Gbps ±0.5% &#128315;1.53x</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>180 Mbps ±1.1% &#128315;27.32x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>167 Mbps ±0.5% &#128315;39.34x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>161 Mbps ±1.1% &#128315;29.89x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>146 Mbps ±0.5% &#128315;33.55x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>138 Mbps ±1.2% &#128315;47.81x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>134 Mbps ±1% &#128315;35.82x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.18 Gbps</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.83 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.57 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>340 Mbps ±0.9% &#128315;15.22x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>273 Mbps ±0.4% &#128315;25.04x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>242 Mbps ±0.4% &#128315;18.89x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>227 Kbps ±6.6% &#128315;22841.74x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>64.27 Mbps ±0.3% &#128315;106.19x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>66.74 Mbps ±0.3% &#128315;68.53x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>237 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.39 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt + pointycastle</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.24 Mbps ±0.5% &#128315;45.28x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>20.02 Mbps ±1% &#128315;69.33x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.35 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.98 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.07 Gbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>182 Mbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.7 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.37 Mbps ±0.4% &#128315;76.74x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>57.94 Mbps ±0.4% &#128315;29.29x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>251 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.54 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.05 Mbps ±0.3% &#128315;61.95x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>52.32 Mbps ±0.8% &#128315;29.51x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.77 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.73 Gbps</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.23 Gbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████░░░░░░</code> <br> <small>3.51 Gbps ±0.9% &#128315;1.64x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>4.28 Gbps ±1.2% &#128315;1.81x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>3.09 Gbps ±0.5% &#128315;1.69x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.69 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.45 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>1.96 Gbps ±0.9% &#128315;2.39x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>2.64 Gbps ±0.5% &#128315;2.28x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.39 Gbps ±0.7% &#128315;3.21x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.79 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.21 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.58 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.41 Gbps ±0.6% &#128315;1.99x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>2.86 Gbps ±0.3% &#128315;2.17x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.15 Gbps ±0.4% &#128315;2.13x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.3 Gbps</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.45 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.1 Gbps</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>900 Mbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>976 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>933 Mbps</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.21 Gbps</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.38 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.29 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.89 Gbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.23 Gbps</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.71 Gbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>530 Mbps ±0.8% &#128315;3.57x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>557 Mbps ±0.4% &#128315;4x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>370 Mbps ±3.8% &#128315;4.62x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.61 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.89 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.51 Gbps</b> ±1.9% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.59 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.54 Gbps</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.84 Gbps</b> ±1.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████░░░░</code> <br> <small>1.9 Gbps ±0.6% &#128315;1.36x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>2.21 Gbps ±0.5% &#128315;1.6x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>1.82 Gbps ±0.8% &#128315;1.57x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>7.14 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.56 Gbps</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.68 Gbps</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████░░░░░░░░</code> <br> <small>3.63 Gbps ±0.9% &#128315;1.97x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>4.04 Gbps ±9.5% &#128315;2.12x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>3.17 Gbps ±1.3% &#128315;2.43x</small></td>
  </tr>
  <tr>
    <td>UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.48 Gbps</b> ±5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.59 Gbps</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.04 Gbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.63 Gbps</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.37 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.71 Gbps</b> ±1.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>charset</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>405 Mbps ±0.9% &#128315;6.49x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>604 Mbps ±0.8% &#128315;5.58x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>629 Mbps ±0.6% &#128315;4.3x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ISO-8859-1</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>10.4 Gbps</b> ±7.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.17 Gbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.59 Gbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████████░░</code> <br> <small>9.12 Gbps ±3.9% &#128315;1.14x</small></td>
    <td><code>████████████░░░░</code> <br> <small>11.73 Gbps ±0.8% &#128315;1.29x</small></td>
    <td><code>████████████░░░░</code> <br> <small>9.05 Gbps ±0.9% &#128315;1.28x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ASCII</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>10.65 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.14 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.59 Gbps</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████████░░</code> <br> <small>9.28 Gbps ±0.9% &#128315;1.15x</small></td>
    <td><code>████████████░░░░</code> <br> <small>11.75 Gbps ±0.6% &#128315;1.29x</small></td>
    <td><code>█████████████░░░</code> <br> <small>9.08 Gbps ±0.7% &#128315;1.28x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>1.94 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.06 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.97 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.54 Gbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.41 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.59 Gbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.09 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.47 Gbps</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.3 Gbps</b> ±2.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>802 Mbps ±0.2% &#128315;3.85x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>1.55 Gbps ±1.7% &#128315;2.24x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>1.43 Gbps ±1.5% &#128315;2.31x</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>265 Mbps ±0.6% &#128315;11.64x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>352 Mbps ±5.8% &#128315;9.85x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>381 Mbps ±6.5% &#128315;8.66x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>266 Mbps ±1.6% &#128315;11.63x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>329 Mbps ±3.2% &#128315;10.53x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>355 Mbps ±2.4% &#128315;9.29x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.81 Gbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.32 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.17 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>222 Mbps ±1.9% &#128315;21.64x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>247 Mbps ±2.6% &#128315;21.54x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>287 Mbps ±1.3% &#128315;14.56x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>107 Mbps ±0.4% &#128315;45x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>161 Mbps ±0.9% &#128315;33.01x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>134 Mbps ±0.3% &#128315;31.09x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>528 Mbps</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.02 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt + pointycastle</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>27 Mbps ±0.4% &#128315;19.57x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>64.71 Mbps ±1.5% &#128315;31.2x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.39 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.03 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.3 Gbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>515 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.17 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.5 Mbps ±0.3% &#128315;206.25x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>69.46 Mbps ±0.2% &#128315;31.24x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>529 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.18 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.64 Mbps ±0.2% &#128315;93.74x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>179 Mbps ±2% &#128315;12.21x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.37 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.04 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.14 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>2.26 Gbps ±0.5% &#128315;2.38x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>2.4 Gbps ±0.2% &#128315;2.52x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>1.98 Gbps ±1.2% &#128315;2.6x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.94 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.51 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.42 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>43.26 Mbps ±1.7% &#128315;137.4x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>50.44 Mbps ±1.2% &#128315;129.15x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>44.08 Mbps ±0.9% &#128315;100.36x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.9 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.53 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.8 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>56.41 Mbps ±1.3% &#128315;104.55x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>55.89 Mbps ±2.3% &#128315;116.86x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>53.4 Mbps ±1.6% &#128315;89.96x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>811 Mbps</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.09 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>828 Mbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>670 Mbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>704 Mbps</b> ±3.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>721 Mbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>632 Mbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>652 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>544 Mbps</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.89 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.96 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.67 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>227 Mbps ±0.5% &#128315;8.32x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>487 Mbps ±6.7% &#128315;4.03x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>445 Mbps ±1.3% &#128315;3.75x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.37 Gbps</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.78 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.3 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.4 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.53 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small>1.29 Gbps ±0.4%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████████░</code> <br> <small>1.31 Gbps ±0.8% &#128315;1.07x</small></td>
    <td><code>███████████████░</code> <br> <small>1.45 Gbps ±0.3% &#128315;1.05x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.3 Gbps</b> ±1.3% &#128314;1.01x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>28.31 Gbps</b> ±4.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>96.21 Gbps</b> ±4.2% &#127775;</small></td>
    <td><code>███████████████░</code> <br> <small>10.86 Gbps ±1.4%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████████░</code> <br> <small>26.41 Gbps ±4.5% &#128315;1.07x</small></td>
    <td><code>███████████████░</code> <br> <small>89.91 Gbps ±4.9% &#128315;1.07x</small></td>
    <td><code>████████████████</code> <br> <small><b>11.73 Gbps</b> ±1.6% &#128314;1.08x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (Latin-1)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.19 Gbps</b> ±4.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.75 Gbps</b> ±4.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small>3.32 Gbps ±0.2%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████░░░░░</code> <br> <small>3.41 Gbps ±1.3% &#128315;1.52x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>3.65 Gbps ±1.4% &#128315;1.85x</small></td>
    <td><code>████████████████</code> <br> <small><b>3.33 Gbps</b> ±0.2% &#128314;1x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (Cyrillic)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.97 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.13 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small>1.64 Gbps ±0.2%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████████░░</code> <br> <small>1.76 Gbps ±0.2% &#128315;1.11x</small></td>
    <td><code>███████████████░</code> <br> <small>1.94 Gbps ±0.4% &#128315;1.1x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.67 Gbps</b> ±0.2% &#128314;1.01x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (CJK)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.74 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.84 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small>1.17 Gbps ±0.6%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████░░░░</code> <br> <small>1.29 Gbps ±0.6% &#128315;1.35x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.37 Gbps ±0.3% &#128315;1.34x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.18 Gbps</b> ±0.3% &#128314;1.01x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.55 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.73 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.13 Gbps</b> ±1.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>charset</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>109 Mbps ±1.3% &#128315;14.31x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>201 Mbps ±1.4% &#128315;8.6x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>174 Mbps ±1.1% &#128315;6.52x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.4 Gbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.55 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.03 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>charset</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>278 Mbps ±0.5% &#128315;5.03x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>344 Mbps ±0.7% &#128315;4.51x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>295 Mbps ±0.5% &#128315;3.5x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ISO-8859-1</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>30.73 Gbps</b> ±6.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>195 Gbps</b> ±3.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>19.74 Gbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.86 Gbps ±1% &#128315;10.75x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.29 Gbps ±0.3% &#128315;59.21x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.69 Gbps ±0.4% &#128315;7.34x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ASCII</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>21.7 Gbps</b> ±5.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>50.16 Gbps</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>10.4 Gbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.85 Gbps ±1.1% &#128315;7.6x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.3 Gbps ±0.6% &#128315;15.22x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>2.69 Gbps ±0.6% &#128315;3.86x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>518 Mbps</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>589 Mbps</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>691 Mbps</b> ±1.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>hex + BigInt.parse</td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>190 Mbps ±3% &#128315;2.72x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>193 Mbps ±1.8% &#128315;3.05x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>102 Mbps ±1% &#128315;6.78x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.06 Mbps ±1.2% &#128315;39.64x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>112 Mbps ±0.9% &#128315;5.26x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>200 Mbps ±1.3% &#128315;3.45x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BigInt → bytes</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>961 Mbps</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.09 Gbps</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.18 Gbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>toRadixString + fromHex</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>142 Mbps ±5.1% &#128315;6.77x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>150 Mbps ±3.2% &#128315;7.32x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>139 Mbps ±1.3% &#128315;8.46x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>40.36 Mbps ±1.1% &#128315;23.82x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>224 Mbps ±1% &#128315;4.88x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>314 Mbps ±0.5% &#128315;3.75x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>1.03 Gbps</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.4 Gbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>toCrypt</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>717 Mbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.23 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
</tbody>
</table>

> Measured on 16 logical processors; windows "Windows 10 Pro for Workstations" 10.0 (Build 19045); Dart 3.14.3 (stable) (Tue Dec 8 00:01:08 2026 -0800) on "windows_x64", AOT

<!-- end BENCHMARK.md -->

## 📄 License

BSD 3-Clause License. See the [LICENSE](LICENSE) file for details. Issues and
contributions are welcome at
[github.com/bitanon/convertlib](https://github.com/bitanon/convertlib).
