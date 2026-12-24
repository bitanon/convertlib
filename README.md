<h1 align="center">
  <img src="https://raw.githubusercontent.com/bitanon/convertlib/main/brand/icon.png" width="128" alt="The convertlib logo: a 1 and a 0 in gold, the 0 around an amber dot"><br>
  convertlib
</h1>

<p align="center">
  <b>Fast, lenient, zero-dependency codecs for Dart.</b>
</p>

<p align="center">
  Binary &middot; Octal &middot; Hex &middot; Base-32 &middot; Base-36 &middot; Base-45 &middot; Base-58 &middot; Base-62 &middot; Base-64 &middot; Base-85 &middot; Bech32 &middot; Punycode &middot; IMAP UTF-7 &middot; Multibase &middot; Percent / URL &middot; Quoted-Printable &middot; BigInt &middot; UTF-8/16/32 &middot; ISO-8859-1 &middot; ASCII &middot; PHC / Modular Crypt &middot; PEM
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
  <b>
    <a href="https://bitanon.dev/convertlib/">Website</a> &nbsp;|&nbsp;
    <a href="https://bitanon.dev/convertlib/guides/">Guides</a> &nbsp;|&nbsp;
    <a href="https://bitanon.dev/convertlib/benchmarks/">Benchmarks</a> &nbsp;|&nbsp;
    <a href="https://bitanon.dev/convertlib/api/">API</a> &nbsp;|&nbsp;
    <a href="https://bitanon.dev/convertlib/changelog/">Changelog</a>
  </b>
</p>

<p align="center">
  <img src="https://raw.githubusercontent.com/bitanon/convertlib/main/screenshots/showcase.png" alt="The output of example/showcase_example.dart in a terminal: the same bytes as hex, Crockford Base-32, Base-58, URL-safe Base-64, Ascii85 and multibase; a Punycode domain, percent and quoted-printable text, UTF-16; a SegWit address and an Argon2id PHC string; codecs found by name; and lenient decoding with an error that names only the position" width="732">
  <br>
  <sub>The output of <a href="https://github.com/bitanon/convertlib/blob/main/example/showcase_example.dart"><code>example/showcase_example.dart</code></a>, as printed.</sub>
</p>

A pure-Dart library of fast, lenient codecs: binary, octal, hex, Base-32,
Base-36, Base-45, Base-58, Base-62, Base-64, Base-85, Bech32, Punycode, IMAP
UTF-7, multibase, percent (URL) encoding, quoted-printable, BigInt, UTF-8,
UTF-16, UTF-32, ISO-8859-1 (Latin-1), ASCII, the PHC / Modular Crypt
Format, and PEM, with many alphabet variants and optional padding.

`convertlib` is the foundation layer of a three-package family:

<p align="center">
  <a href="https://pub.dev/packages/convertlib"><img src="https://img.shields.io/badge/convertlib-b45309?style=for-the-badge&amp;logo=dart" alt="convertlib"></a>
  &rarr;
  <a href="https://pub.dev/packages/hashlib"><img src="https://img.shields.io/badge/hashlib-15803d?style=for-the-badge&amp;logo=dart" alt="hashlib"></a>
  &rarr;
  <a href="https://pub.dev/packages/cipherlib"><img src="https://img.shields.io/badge/cipherlib-6d5ce7?style=for-the-badge&amp;logo=dart" alt="cipherlib"></a>
</p>

Both `hashlib` (hashes, MACs, KDFs) and `cipherlib` (ciphers, AEAD, ML-KEM)
build on it, reusing its codecs to render digests, keys, and ciphertext as
text. It carries no runtime dependencies of its own.

## ✨ Highlights

|     | Feature                         | What you get                                                                                                                                               |
| :-: | ------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 🔡  | **Broad coverage**              | Base-2/8/16/32/36/45/58/62/64/85, Bech32, multibase, Punycode, percent, quoted-printable, UTF-8/16/32, IMAP UTF-7, ASCII, Latin-1, BigInt, and PHC / MCF.  |
| ⚡  | **Fast**                        | Fastest in all 157 benchmarks against `dart:convert`, `convert`, `base_codecs` and others, though some UTF-8 decoding only ties `dart:convert`.            |
| 🧪  | **Tested against references**   | Codecs are checked against official test vectors and other libraries' output, with fuzzing, on the VM, Node.js and Wasm, on Linux, macOS and Windows.      |
| 🌍  | **Runs on every Dart platform** | Pure Dart with zero dependencies and no FFI: runs on the VM, Flutter (Android, iOS, Windows, macOS, Linux), and the web (dart2js and dart2wasm).           |
| 🍃  | **Tiny memory footprint**       | Importing costs nothing: your app holds only the codecs it calls, and a call keeps nothing but its output. See [memory](#-memory-footprint).               |
| 🎛️  | **Many alphabet variants**      | RFC 4648, base32hex, Crockford, z-base-32, geohash, word-safe, URL-safe Base-64, bcrypt, IMAP, and line-wrapped MIME and PEM, with or without `=` padding. |
| 🗂️  | **Pick a codec at run time**    | The `Codecs` enum holds 70 variants, to pick from a list or by name, IANA charsets such as `UTF-16LE` included, typed by direction as `Charset` and more.  |
| 🛡️  | **Lenient**                     | Decoders accept case and alphabet variations where the encoding allows. Errors identify fields or positions without quoting the supplied text.             |
| 🧩  | **Convenient output**           | `ByteCollector`, the container shared with `hashlib`, holds hash output and re-encodes it to hex, Base-64, Base-58, Bech32, BigInt and more in one call.   |

## 📦 Install

```sh
dart pub add convertlib
```

One import brings in every codec:

```dart
import 'package:convertlib/convertlib.dart';
```

The full API reference is on [pub.dev][api].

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
to choose a codec at run time, by name or from a list; the Codecs by name
section below lists them all.

This quickstart and most recipes below are also programs you can run, in
the [example][example-folder] folder.
[`showcase_example.dart`][showcase-example] tours the whole library in one
page, and [`convertlib_example.dart`][convertlib-example] prints every
codec and variant.

## 📚 Guides

Start with the first three, then pick the task at hand. The
[guide index][guide-index] says what each one covers, and the
[API reference][api] groups every symbol under the same topics.

| Section     | Guides                                                                                                                                                                                                                                                                                       |
| ----------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Get started | [Getting started][getting-started] · [Text and character encodings][text-and-charsets] · [Choosing a codec][choosing-a-codec]                                                                                                                                                                |
| How-to      | [Errors and untrusted input][errors-and-untrusted-input] · [Streaming and large inputs][streaming] · [Codecs at run time][codecs-at-run-time] · [Addresses and identifiers][addresses-and-identifiers] · [Password hash strings][password-hash-strings] · [Bytes and words][bytes-and-words] |
| Advanced    | [Building a codec][custom-codecs] · [Performance and memory][performance-and-memory]                                                                                                                                                                                                         |
| Contributor | [Architecture][architecture] · [Contributing][contributing] · [Testing][testing] · [Benchmarking][benchmarking]                                                                                                                                                                              |
| Reference   | [Vocabulary][vocabulary]                                                                                                                                                                                                                                                                     |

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
| Multibase ([spec][multibase])                               | `toMultibase`, `fromMultibase`             | `Multibase`            |                   |
| Percent, URL ([RFC-3986][rfc3986])                          | `toPercent`, `fromPercent`                 | `PercentCodec`         | `percent`         |
| Quoted-Printable ([RFC-2045][rfc2045], [RFC-2047][rfc2047]) | `toQuotedPrintable`, `fromQuotedPrintable` | `QuotedPrintableCodec` | `quotedPrintable` |
| BigInt                                                      | `toBigInt`, `fromBigInt`                   | `BigIntCodec`          | `bigInt`          |
| UTF-8 ([RFC-3629][rfc3629])                                 | `toUtf8`, `fromUtf8`                       | `UTF8Codec`            | `utf8`            |
| UTF-16 ([RFC-2781][rfc2781])                                | `toUtf16`, `fromUtf16`                     | `UTF16Codec`           | `utf16be`         |
| UTF-32 ([Unicode §3.9][u39])                                | `toUtf32`, `fromUtf32`                     | `UTF32Codec`           | `utf32be`         |
| ISO-8859-1, Latin-1 ([ISO/IEC 8859-1][iso8859])             | `toLatin1`, `fromLatin1`                   | `ISO8859Codec`         | `latin1`          |
| ASCII ([RFC-20][rfc20])                                     | `toAscii`, `fromAscii`                     | `ASCIICodec`           | `ascii`           |
| Modular Crypt Format ([PHC string format][phc])             | `toCrypt`, `fromCrypt`                     | `CryptFormat`          | `crypt`           |
| PEM ([RFC-7468][rfc7468])                                   | `toPem`, `fromPem`                         | `PemCodec`             | `pem`             |

### 🔤 Variants

Each codec ships its variants as `static const` instances. Pick one with the
flags of `to<Name>`/`from<Name>`, pass any instance as `codec:`, or use its
`Codecs` value. The [API reference][api-library] documents the exact
behavior of each.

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
| `QuotedPrintableCodec`       | `standard` (text), `binary` (escapes CRLF too), `header` (RFC 2047 "Q"), `withWhitespaceLimit(maxRunLength)` | `quotedPrintable`, `quotedPrintableBinary`, `quotedPrintableHeader`                    |
| `BigIntCodec`                | `lsbFirst`, `msbFirst`                                                                                       | `bigInt`, `bigIntMsbFirst`                                                             |
| `UTF8Codec`                  | `standard` (throws), `lenient` (`U+FFFD`)                                                                    | `utf8`, `utf8Lenient`                                                                  |
| `ISO8859Codec`, `ASCIICodec` | `standard` (throws), `lenient` (`U+FFFD` when decoding)                                                      | `latin1`, `latin1Lenient`, `ascii`, `asciiLenient`                                     |
| `UTF16Codec`, `UTF32Codec`   | `bigEndian`, `littleEndian`, `standard` (byte order mark), or any combination as a `const` constructor       | `utf16be`, `utf16le`, `utf16`, `utf32be`, `utf32le`, `utf32`, each also with `Lenient` |
| `Multibase`                  | every encoding of the [multibase table][multibase] except `proquint` and `base256emoji`; the prefix names it |                                                                                        |

In the functions, `m: true` picks Bech32m, `domain: true` the Punycode of a
domain, `component: true` or `form: true` a percent variant, `binary: true`
or `header: true` a quoted-printable one, and `msbFirst: true` the
big-endian `BigInt` order. `lenient: true` for IMAP UTF-7, and
`allowMalformed: true` for a character encoding, decode malformed text as
`U+FFFD`. `littleEndian:` and `bom:` set the byte order and the byte order
mark of UTF-16 and UTF-32, and `bases:` limits what `fromMultibase` accepts.

### 🗂️ Codecs by name

The `Codecs` enum holds every variant above as a value, 70 in all, named in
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
| PEM                                      | a `PemData` to text       | `Codecs<PemData, String>`       |                |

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
`PercentCodec.custom`, `QuotedPrintableCodec.withWhitespaceLimit`, and
UTF-16 or UTF-32 little-endian with a byte order mark). Use their classes
or functions.

### 🧰 More tools

- **Byte output:** the `to<Name>Bytes` encoders in the table above return
  the encoded ASCII as a `Uint8List`, skipping the intermediate `String`.
- **Non-throwing decoders:** the `tryFrom<Name>` decoders return `null`
  instead of throwing a `FormatException` on invalid input.
- **Unicode normalization:** `toNfc` brings text that can be written in
  several ways into one form (NFC, [UAX #15][uax15], Unicode 18.0), so that
  the same text has the same bytes.
- **Comparing MACs and digests:** `constantTimeEquals(a, b)` checks every
  element of equal-length lists; lengths are public. Pass decoded bytes to
  it or to `ByteCollector.isEqual`. Parsing hex and collecting iterables can
  take variable time, and Dart runtimes do not guarantee constant execution
  time.
- **Typed data:**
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
- **Streaming:** encoders and decoders support chunked conversion, so
  `encoder.bind(stream)` converts a stream as it arrives, with the same
  output as converting it whole. See [Streaming](#streaming) for the
  exceptions.
- **Low-level building blocks:** the generic converters
  `BitEncoder`/`BitDecoder`, `ByteEncoder`/`ByteDecoder`, and
  `AlphabetEncoder`/`AlphabetDecoder` are exported for building custom
  codecs.

### 📥 ByteCollector

`ByteCollector` is the byte container shared with `hashlib`, holding the output
of a hash or encoding function and re-encoding it on demand:

| Method / getter                     | Description                                                         |
| ----------------------------------- | ------------------------------------------------------------------- |
| `bytes`                             | Raw bytes as `Uint8List`                                            |
| `length`                            | Number of bytes                                                     |
| `buffer`                            | The backing `ByteBuffer`                                            |
| `hex([upper])`                      | Hexadecimal string (optionally uppercase)                           |
| `binary()` / `octal()`              | Binary / octal string representation                                |
| `base32({upper, padding, codec})`   | Base-32 encoding, in any `Base32Codec` alphabet                     |
| `base64({urlSafe, padding, codec})` | Base-64 encoding, in any `Base64Codec` alphabet                     |
| `base36({upper})`                   | Base-36 encoding                                                    |
| `base45()`                          | Base-45 encoding (RFC 9285)                                         |
| `base58({codec})`                   | Base-58 encoding (Bitcoin alphabet default)                         |
| `base62({lowerFirst})`              | Base-62 encoding                                                    |
| `base85({codec})`                   | Base-85 encoding (Ascii85 default)                                  |
| `bech32(hrp, {m, codec})`           | Bech32 / Bech32m string with the human-readable `hrp`               |
| `multibase([base])`                 | Multibase text (`base58btc` default, as an IPFS CID)                |
| `bigInt({endian})`                  | Interprets the bytes as a `BigInt` (big endian default)             |
| `number([bitLength, endian])`       | Reads an unsigned integer of the given bit-length                   |
| `ascii()` / `utf8()`                | Decodes bytes as ASCII / UTF-8 (`allowMalformed`)                   |
| `utf16()` / `utf32()`               | Decodes bytes as UTF-16 / UTF-32 (endian, BOM)                      |
| `to(encoding)`                      | Decodes bytes with a given `dart:convert` `Encoding`                |
| `isEqual(other)`                    | Compares with bytes, a buffer or hex text, via `constantTimeEquals` |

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
| `toNfc`                                                     |         +67 KiB |           +60 KiB |
| every codec in convertlib                                   |        +214 KiB |          +324 KiB |

Each row includes the matching `from` function, such as `fromHex`. `Multibase`
and `Codecs` reach every codec they name, so they cost more than one codec.

**A call keeps nothing but its output.** convertlib has no caches and no
state outside the objects you create. Besides its output, a call allocates
scratch space of at most 4 bytes per input element, freed when it returns:
UTF-8, for one, writes into a buffer of the worst-case size and returns a
trimmed copy. Base-36, Base-58, Base-62 and `BigInt` also hold an array about
the size of the input while they run. `toNfc` takes more only for a long run
of accents on one letter.

**Streaming memory depends on the codec.** Wrapped Base-64 buffers at most
two pending bytes. Ascii85 keeps a small tail even across long whitespace
runs. Quoted-printable body decoders may retain a whole run of spaces and
tabs. Use `QuotedPrintableCodec.withWhitespaceLimit(76)` to cap each run
at 76 characters. Base-8 holds the entire input until `close`. Base-36,
Base-58, Base-62 and the IPv6 form of Base-85 do not stream.
See [Streaming and large inputs][streaming] for limits on untrusted input.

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

### Bech32 and Bitcoin addresses

`toSegwitAddress` builds a Bitcoin SegWit address from its witness program,
choosing Bech32 for version 0 and Bech32m for later versions, and
`fromSegwitAddress` checks the checksum, the version and the program length.
`toBech32` puts any bytes under a prefix, as Nostr keys do:

```dart
final program = fromHex('751e76e8199196d454941c45d1b3a323f1433bd6');
final address = toSegwitAddress('bc', 0, program);
// 'bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3t4'

final parsed = fromSegwitAddress(address, hrp: 'bc');
print(parsed.version); // 0
print(toHex(parsed.program)); // '751e76e8...f1433bd6'

final key = fromHex(
    '7e7e9c42a91bfef19fa929e5fda1b72e0ebc1a4c1141673e2794234d86addf4e');
final npub = toBech32('npub', key);
// 'npub10elfcs4fr0l0r8af98jlmgdh9c8tcxjvz9qkw038js35mp4dma8qzvjptg'
print(toHex(fromBech32(npub).bytes) == toHex(key)); // true
```

### Domains, URLs and forms

Punycode turns an internationalized domain into the ASCII form DNS uses,
label by label, and percent encoding has the variants of a URL path, a
`encodeURIComponent` call and an HTML form:

```dart
toPunycode('bücher.example', domain: true); // 'xn--bcher-kva.example'
fromPunycode('xn--bcher-kva.example', domain: true); // 'bücher.example'

toPercent(toUtf8('café & crème'), component: true);
// 'caf%C3%A9%20%26%20cr%C3%A8me'
toPercent(toUtf8('q=a b'), form: true); // 'q%3Da+b'
fromUtf8(fromPercent('caf%C3%A9%20%26%20cr%C3%A8me')); // 'café & crème'
```

### Text typed in two forms

`é` can be one character, or an `e` and an accent that joins it. Normalize
text that a person typed before you compare or hash it, a password above
all:

<!-- file: example/nfc_example.dart -->

```dart
import 'package:convertlib/convertlib.dart';

void main() {
  // Two keyboards can write the same word in two ways
  const one = 'caf\u00E9'; // one character for the last letter
  const two = 'cafe\u0301'; // an "e", then an accent that joins it

  print('they look alike : $one $two');
  print('but are equal   : ${one == two}');
  print('bytes of one    : ${toHex(toUtf8(one))}');
  print('bytes of two    : ${toHex(toUtf8(two))}');

  // In Normalization Form C, both are the same text
  print('after toNfc     : ${toNfc(one) == toNfc(two)}');
  print('bytes of both   : ${toHex(toUtf8(toNfc(two)))}');
}
```

### Untrusted input

Decoders accept what the format allows, such as either case of Crockford
Base-32 and its look-alike letters. Bad input either gives `null` from a
`tryFrom<Name>` function or throws a `FormatException`. Diagnostics can
include positions and lengths. Keep secrets out of application logs.

```dart
fromBase32('d1jprv3f', codec: Base32Codec.crockford); // [104, 101, 108, 108, 111]
fromBase32('DIJPRV3F', codec: Base32Codec.crockford); // the same: I reads as 1

tryFromHex('xyz'); // null

try {
  fromBase64('c2VjcmV0!');
} on FormatException catch (e) {
  print(e.message); // Invalid character at 8
}

fromUtf8([0x68, 0xFF, 0x69], allowMalformed: true); // 'h�i'
```

[Errors and untrusted input][errors-and-untrusted-input] covers input
limits, the quadratic Base-N codecs, and handling secrets.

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
### PEM

Keys and certificates travel as PEM text: a label, and the bytes in Base-64
between a `BEGIN` and an `END` line. `toPem` writes one block from a
`PemData`, and `fromPem` reads exactly one block back, checking that the
two labels match:

<!-- file: example/pem_example.dart -->

```dart
import 'package:convertlib/convertlib.dart';

void main() {
  // The bytes of a key or a certificate, as another library gives them.
  // These are an Ed25519 public key in DER.
  final der = fromHex('302a300506032b6570032100'
      '19bf44096984cdfe8541bac167dc3b96c85086aa30b6b6cb0c5c38ad703166e1');

  // One block of PEM text: the label names what the bytes are.
  final text = toPem(PemData('PUBLIC KEY', der));
  print(text);

  // Back to the label and the bytes. Exactly one block is taken.
  final block = fromPem(text);
  print('label : ${block.label}');
  print('bytes : ${block.bytes.length}');

  // Anything else is refused, with a position and not the text.
  print('other : ${tryFromPem('not a block')}');
}
```

## 🧪 Testing and reliability

A round trip (`decode(encode(x)) == x`) alone cannot prove a codec right: a
codec with a dropped bit mask can still round-trip cleanly. The tests check
the output itself:

- **Expectations come from outside the code.** Every codec is checked
  against official vectors (RFC 4648 "foobar", RFC 3629 UTF-8 boundaries,
  PHC and bcrypt strings) **and** differentially against independent
  implementations: `dart:convert`, [`base_codecs`][base_codecs], and
  [`base32`][base32], so a codec that is wrong in both directions cannot
  hide behind a passing round trip.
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
- **Every platform.** The suite runs on the Dart VM, Node.js (JavaScript),
  and Chrome (WASM) in CI, with Dart SDK 3.0 and stable, on Linux, macOS,
  and Windows. Web integers are doubles, so a codec that is right on the VM
  can still be wrong on the web.
- **Regressions stay fixed.** Bugs found in the past (a word-safe Base-32
  table copied from z-base-32, a dropped `& 0x3F` mask in the UTF-8 decoder,
  a `ByteCollector.isEqual` self-comparison) each have a regression test
  with an expected value from outside the code, and a differential fuzz
  harness re-checks the codecs against the reference implementations.

If you find output that differs from a spec or another implementation,
please [open an issue] with your input and the expected output.

[SECURITY.md] says what the package does not protect against, such as timing
of the codecs and secrets left in memory, and how to report a vulnerability.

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
- **Unorm Dart** : https://pub.dev/packages/unorm_dart
- **Dart Convert** : https://api.dart.dev/stable/dart-convert/dart-convert-library.html

> UTF-8 throughput is measured per source code point, not per byte.
> Normalization throughput is measured per UTF-16 unit.
> Crypt throughput is measured per character of the hash string.
> Base-36, Base-58 and Base-62 are quadratic in the input size, so they are measured only up to 1 KiB; larger cells are left empty.

### Encoding

<table>
<thead>
  <tr>
    <th>Codec</th>
    <th>Library</th>
    <th>1 MiB message</th>
    <th>1 KiB message</th>
    <th>32 B message</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td>Base-2</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>183 MB/s</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>176 MB/s</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>226 MB/s</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>427 MB/s</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>686 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>499 MB/s</b> ±2% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>535 MB/s</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>815 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>597 MB/s</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>159 MB/s ±1.1% &#128315;3.37x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>470 MB/s ±1.7% &#128315;1.73x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>405 MB/s ±0.2% &#128315;1.47x</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>21.7 MB/s ±0.3% &#128315;24.67x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.8 MB/s ±3% &#128315;41.08x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.4 MB/s ±1.6% &#128315;30.75x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>17.6 MB/s ±0.9% &#128315;30.4x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>16.7 MB/s ±1.1% &#128315;48.93x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>16.3 MB/s ±0.5% &#128315;36.58x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>633 MB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>833 MB/s</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>560 MB/s</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>41.1 MB/s ±2.3% &#128315;15.4x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>33.5 MB/s ±1.1% &#128315;24.88x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>29.6 MB/s ±1.7% &#128315;18.93x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>26.8 kB/s ±6.4% &#128315;23602.7x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>8.07 MB/s ±1.9% &#128315;103.26x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>8.31 MB/s ±2.3% &#128315;67.38x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>28.9 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>163 MB/s</b> ±1.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt + pointycastle</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>647 kB/s ±0.7% &#128315;44.71x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.57 MB/s ±1.3% &#128315;63.3x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>623 MB/s</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>818 MB/s</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>609 MB/s</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>23 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>210 MB/s</b> ±1.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>290 kB/s ±2.1% &#128315;79.3x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>7.01 MB/s ±1.7% &#128315;30.02x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>30.7 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>184 MB/s</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>495 kB/s ±1.8% &#128315;61.97x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>6.37 MB/s ±1.7% &#128315;28.83x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>725 MB/s</b> ±3.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>976 MB/s</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>660 MB/s</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████░░░░░░</code> <br> <small>432 MB/s ±2.4% &#128315;1.68x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>526 MB/s ±1.4% &#128315;1.85x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>382 MB/s ±1.1% &#128315;1.73x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>583 MB/s</b> ±3.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>730 MB/s</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>546 MB/s</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>235 MB/s ±2% &#128315;2.48x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>299 MB/s ±0.9% &#128315;2.44x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>159 MB/s ±1.5% &#128315;3.42x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>592 MB/s</b> ±3.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>755 MB/s</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>555 MB/s</b> ±1.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>████████░░░░░░░░</code> <br> <small>279 MB/s ±1.3% &#128315;2.12x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>326 MB/s ±2% &#128315;2.32x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>251 MB/s ±1.5% &#128315;2.21x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>155 MB/s</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>171 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>127 MB/s</b> ±6.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>108 MB/s</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>117 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>111 MB/s</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>154 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>174 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>162 MB/s</b> ±1.4% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>245 MB/s</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>292 MB/s</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>220 MB/s</b> ±3.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>59.8 MB/s ±1.1% &#128315;4.09x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>62.9 MB/s ±1.6% &#128315;4.64x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>42.9 MB/s ±1.5% &#128315;5.13x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>196 MB/s</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>237 MB/s</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>181 MB/s</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>374 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>456 MB/s</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>355 MB/s</b> ±4.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████░░░░░░</code> <br> <small>235 MB/s ±1% &#128315;1.59x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>260 MB/s ±1.4% &#128315;1.76x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>218 MB/s ±1% &#128315;1.63x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>920 MB/s</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.06 GB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>937 MB/s</b> ±1.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████░░░░░░░░</code> <br> <small>453 MB/s ±2.2% &#128315;2.03x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>519 MB/s ±0.4% &#128315;2.04x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>387 MB/s ±1% &#128315;2.42x</small></td>
  </tr>
  <tr>
    <td>UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>467 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>523 MB/s</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>458 MB/s</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>334 MB/s</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>407 MB/s</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>330 MB/s</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>charset</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>50.1 MB/s ±3.3% &#128315;6.67x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>72.4 MB/s ±2% &#128315;5.62x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>77.2 MB/s ±0.8% &#128315;4.28x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Latin-1 / ISO-8859-1</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.41 GB/s</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.8 GB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.42 GB/s</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████░░░░░</code> <br> <small>961 MB/s ±1.7% &#128315;1.46x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>1.1 GB/s ±1.5% &#128315;1.63x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>865 MB/s ±2.5% &#128315;1.64x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ASCII</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.39 GB/s</b> ±4.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.78 GB/s</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.4 GB/s</b> ±3.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████░░░░░</code> <br> <small>956 MB/s ±2.2% &#128315;1.45x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>1.1 GB/s ±1.7% &#128315;1.62x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>866 MB/s ±1.8% &#128315;1.61x</small></td>
  </tr>
  <tr>
    <td rowspan="2">PEM</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>367 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>430 MB/s</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>180 MB/s</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████░░░░░</code> <br> <small>250 MB/s ±3.3% &#128315;1.47x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>304 MB/s ±1.3% &#128315;1.42x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>129 MB/s ±0.4% &#128315;1.39x</small></td>
  </tr>
</tbody>
</table>

> **Geomean vs baseline:** base_codecs 10.14x slower (14 cells) · dart:convert 1.67x slower (18 cells)

### Decoding

<table>
<thead>
  <tr>
    <th>Codec</th>
    <th>Library</th>
    <th>1 MiB message</th>
    <th>1 KiB message</th>
    <th>32 B message</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td>Base-2</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>237 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>251 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>242 MB/s</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>545 MB/s</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>665 MB/s</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>561 MB/s</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>376 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>444 MB/s</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>415 MB/s</b> ±1.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>95.9 MB/s ±0.9% &#128315;3.93x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>185 MB/s ±1.3% &#128315;2.4x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>172 MB/s ±1.5% &#128315;2.41x</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>33 MB/s ±1.1% &#128315;11.41x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>46 MB/s ±7.3% &#128315;9.64x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>46.1 MB/s ±1.4% &#128315;9.01x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>32.7 MB/s ±0.9% &#128315;11.5x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>39.8 MB/s ±4.1% &#128315;11.16x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>43.3 MB/s ±2.1% &#128315;9.58x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>571 MB/s</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>636 MB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>504 MB/s</b> ±1.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>27.5 MB/s ±1.5% &#128315;20.75x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>30.9 MB/s ±3.2% &#128315;20.62x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>34.1 MB/s ±4.9% &#128315;14.8x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.6 MB/s ±1.2% &#128315;45.15x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.4 MB/s ±1.6% &#128315;32.77x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>16.3 MB/s ±1.9% &#128315;30.99x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>65.1 MB/s</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>265 MB/s</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt + pointycastle</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.37 MB/s ±2% &#128315;19.32x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>8.21 MB/s ±1.1% &#128315;32.25x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>630 MB/s</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>683 MB/s</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>604 MB/s</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>62.9 MB/s</b> ±2.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>283 MB/s</b> ±5.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>314 kB/s ±2% &#128315;200.36x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>8.54 MB/s ±2.7% &#128315;33.21x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>64.2 MB/s</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>288 MB/s</b> ±3% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>688 kB/s ±2.3% &#128315;93.28x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.3 MB/s ±2.3% &#128315;12.93x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>659 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>738 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>631 MB/s</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>276 MB/s ±3% &#128315;2.39x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>293 MB/s ±3.6% &#128315;2.52x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>239 MB/s ±1.4% &#128315;2.64x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>773 MB/s</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>826 MB/s</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>545 MB/s</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.27 MB/s ±0.6% &#128315;146.69x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.99 MB/s ±1.6% &#128315;137.98x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.27 MB/s ±0.8% &#128315;103.42x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>772 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>830 MB/s</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>597 MB/s</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>6.91 MB/s ±1.8% &#128315;111.59x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>6.75 MB/s ±2.7% &#128315;122.97x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>6.44 MB/s ±1.7% &#128315;92.71x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>99.5 MB/s</b> ±3.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>132 MB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>102 MB/s</b> ±6.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>81 MB/s</b> ±3.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>85.7 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>88.3 MB/s</b> ±1.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>74.8 MB/s</b> ±5.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>78.9 MB/s</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>63.2 MB/s</b> ±3.7% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>218 MB/s</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>232 MB/s</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>194 MB/s</b> ±1.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>28.3 MB/s ±2.1% &#128315;7.7x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>58.8 MB/s ±1.1% &#128315;3.95x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>53 MB/s ±0.6% &#128315;3.67x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>290 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>323 MB/s</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>261 MB/s</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>159 MB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>176 MB/s</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>162 MB/s</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████████</code> <br> <small>155 MB/s ±2.1% &#128315;1.03x</small></td>
    <td><code>████████████████</code> <br> <small>176 MB/s ±0.8% &#128315;1x</small></td>
    <td><code>████████████████</code> <br> <small>161 MB/s ±2.1% &#128315;1x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.21 GB/s</b> ±4.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>12.1 GB/s</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.5 GB/s</b> ±1.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████████░</code> <br> <small>3.09 GB/s ±5% &#128315;1.04x</small></td>
    <td><code>█████████████░░░</code> <br> <small>9.92 GB/s ±2.1% &#128315;1.22x</small></td>
    <td><code>████████████████</code> <br> <small>1.46 GB/s ±1.7% &#128315;1.03x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (Latin-1)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>623 MB/s</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>881 MB/s</b> ±6.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>417 MB/s</b> ±1.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████░░░░░</code> <br> <small>414 MB/s ±3.4% &#128315;1.51x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>454 MB/s ±2.7% &#128315;1.94x</small></td>
    <td><code>████████████████</code> <br> <small>412 MB/s ±1.7% &#128315;1.01x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (Cyrillic)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>227 MB/s</b> ±6.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>250 MB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>208 MB/s</b> ±1.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████████░</code> <br> <small>216 MB/s ±4% &#128315;1.05x</small></td>
    <td><code>███████████████░</code> <br> <small>239 MB/s ±1.7% &#128315;1.05x</small></td>
    <td><code>████████████████</code> <br> <small>206 MB/s ±1.8% &#128315;1.01x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (CJK)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>203 MB/s</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>217 MB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>147 MB/s</b> ±2% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>█████████████░░░</code> <br> <small>159 MB/s ±1.3% &#128315;1.28x</small></td>
    <td><code>████████████░░░░</code> <br> <small>168 MB/s ±1.9% &#128315;1.29x</small></td>
    <td><code>████████████████</code> <br> <small>147 MB/s ±2% &#128315;1x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>192 MB/s</b> ±3.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>212 MB/s</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>139 MB/s</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>charset</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.7 MB/s ±3.2% &#128315;13.96x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>25.1 MB/s ±1.4% &#128315;8.41x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>21.9 MB/s ±1% &#128315;6.34x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>164 MB/s</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>179 MB/s</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>119 MB/s</b> ±1.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>charset</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>33.8 MB/s ±0.5% &#128315;4.86x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>40.8 MB/s ±0.6% &#128315;4.38x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>35.1 MB/s ±1% &#128315;3.38x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Latin-1 / ISO-8859-1</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.72 GB/s</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>22.7 GB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.36 GB/s</b> ±1.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>405 MB/s ±2.7% &#128315;9.18x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>445 MB/s ±0.9% &#128315;51.02x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>343 MB/s ±1.4% &#128315;6.89x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ASCII</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.82 GB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.19 GB/s</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.27 GB/s</b> ±1.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>406 MB/s ±2% &#128315;6.96x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>448 MB/s ±0.3% &#128315;13.84x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>344 MB/s ±0.8% &#128315;3.7x</small></td>
  </tr>
  <tr>
    <td rowspan="2">PEM</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>371 MB/s</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>422 MB/s</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>145 MB/s</b> ±5.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>150 MB/s ±0.8% &#128315;2.48x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>167 MB/s ±0.4% &#128315;2.53x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>98.2 MB/s ±1.9% &#128315;1.48x</small></td>
  </tr>
</tbody>
</table>

> **Geomean vs baseline:** base_codecs 44.27x slower (14 cells) · dart:convert 2.17x slower (27 cells) · charset 6.14x slower (6 cells)

### Normalization

<table>
<thead>
  <tr>
    <th>Text</th>
    <th>Library</th>
    <th>1 MiB message</th>
    <th>1 KiB message</th>
    <th>32 B message</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td rowspan="2">Vietnamese, in NFC</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>798 MB/s</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>801 MB/s</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>716 MB/s</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>unorm_dart</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.59 MB/s ±0.3% &#128315;173.93x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.68 MB/s ±0.6% &#128315;171.1x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.53 MB/s ±0.4% &#128315;158.05x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Vietnamese, marks apart</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>97.6 MB/s</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>103 MB/s</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>77.2 MB/s</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>unorm_dart</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>6.25 MB/s ±0.8% &#128315;15.62x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>6.38 MB/s ±0.4% &#128315;16.11x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>6.14 MB/s ±0.3% &#128315;12.56x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Korean, in NFC</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>409 MB/s</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>408 MB/s</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>356 MB/s</b> ±2.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>unorm_dart</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.25 MB/s ±0.7% &#128315;181.62x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.28 MB/s ±0.7% &#128315;179.14x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.14 MB/s ±2.3% &#128315;165.89x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Korean, in parts</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>59.5 MB/s</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>60.9 MB/s</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>52.1 MB/s</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>unorm_dart</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>6.22 MB/s ±0.8% &#128315;9.56x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>6.3 MB/s ±1% &#128315;9.67x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>6.08 MB/s ±1% &#128315;8.57x</small></td>
  </tr>
</tbody>
</table>

> **Geomean vs baseline:** unorm_dart 44.7x slower (12 cells)

### BigInt

<table>
<thead>
  <tr>
    <th>Codec</th>
    <th>Library</th>
    <th>4 KiB message</th>
    <th>256 B message</th>
    <th>32 B message</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td rowspan="3">bytes → BigInt</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>63 MB/s</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>72.4 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>85.1 MB/s</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>hex + BigInt.parse</td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>24.5 MB/s ±4.8% &#128315;2.57x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>24.4 MB/s ±1.5% &#128315;2.96x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>12.7 MB/s ±1% &#128315;6.67x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.6 MB/s ±0.7% &#128315;39.36x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>13.6 MB/s ±0.5% &#128315;5.33x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>24 MB/s ±0.5% &#128315;3.55x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BigInt → bytes</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>117 MB/s</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>131 MB/s</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>140 MB/s</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>toRadixString + fromHex</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>18.2 MB/s ±1.4% &#128315;6.42x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>18.2 MB/s ±0.6% &#128315;7.23x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>16.9 MB/s ±1% &#128315;8.27x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.92 MB/s ±0.6% &#128315;23.77x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>27.2 MB/s ±0.4% &#128315;4.84x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>37.5 MB/s ±0.4% &#128315;3.74x</small></td>
  </tr>
</tbody>
</table>

> **Geomean vs baseline:** pointycastle 8.27x slower (6 cells)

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
    <td><code>████████████████</code> <br> <small><b>131 MB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>176 MB/s</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>toCrypt</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>85.9 MB/s</b> ±3.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>150 MB/s</b> ±1.1% &#127775;</small></td>
  </tr>
</tbody>
</table>

> Measured on 16 logical processors; windows "Windows 10 Pro for Workstations" 10.0 (Build 19045); Dart 3.14.3 (stable) (Tue Dec 8 00:01:08 2026 -0800) on "windows_x64", AOT; peak memory 84.3 MiB
<!-- end BENCHMARK.md -->

## 📄 License

BSD 3-Clause License. See the [LICENSE](LICENSE) file for details. Issues and
contributions are welcome at
[github.com/bitanon/convertlib](https://github.com/bitanon/convertlib).

[api]: https://pub.dev/documentation/convertlib/latest/
[example-folder]: https://github.com/bitanon/convertlib/tree/main/example
[showcase-example]: https://github.com/bitanon/convertlib/blob/main/example/showcase_example.dart
[convertlib-example]: https://github.com/bitanon/convertlib/blob/main/example/convertlib_example.dart
[guide-index]: https://github.com/bitanon/convertlib/blob/main/guides/README.md
[getting-started]: https://github.com/bitanon/convertlib/blob/main/guides/getting-started.md
[text-and-charsets]: https://github.com/bitanon/convertlib/blob/main/guides/text-and-charsets.md
[choosing-a-codec]: https://github.com/bitanon/convertlib/blob/main/guides/choosing-a-codec.md
[errors-and-untrusted-input]: https://github.com/bitanon/convertlib/blob/main/guides/errors-and-untrusted-input.md
[streaming]: https://github.com/bitanon/convertlib/blob/main/guides/streaming.md
[codecs-at-run-time]: https://github.com/bitanon/convertlib/blob/main/guides/codecs-at-run-time.md
[addresses-and-identifiers]: https://github.com/bitanon/convertlib/blob/main/guides/addresses-and-identifiers.md
[password-hash-strings]: https://github.com/bitanon/convertlib/blob/main/guides/password-hash-strings.md
[bytes-and-words]: https://github.com/bitanon/convertlib/blob/main/guides/bytes-and-words.md
[custom-codecs]: https://github.com/bitanon/convertlib/blob/main/guides/custom-codecs.md
[performance-and-memory]: https://github.com/bitanon/convertlib/blob/main/guides/performance-and-memory.md
[architecture]: https://github.com/bitanon/convertlib/blob/main/guides/architecture.md
[contributing]: https://github.com/bitanon/convertlib/blob/main/guides/contributing.md
[testing]: https://github.com/bitanon/convertlib/blob/main/guides/testing.md
[benchmarking]: https://github.com/bitanon/convertlib/blob/main/guides/benchmarking.md
[vocabulary]: https://github.com/bitanon/convertlib/blob/main/guides/vocabulary.md
[rfc4648]: https://datatracker.ietf.org/doc/html/rfc4648
[rfc9285]: https://www.rfc-editor.org/rfc/rfc9285
[base58]: https://datatracker.ietf.org/doc/html/draft-msporny-base58-03
[ascii85]: https://en.wikipedia.org/wiki/Ascii85
[z85]: https://rfc.zeromq.org/spec/32/
[bip173]: https://github.com/bitcoin/bips/blob/master/bip-0173.mediawiki
[bip350]: https://github.com/bitcoin/bips/blob/master/bip-0350.mediawiki
[rfc3492]: https://www.rfc-editor.org/rfc/rfc3492
[rfc3490]: https://www.rfc-editor.org/rfc/rfc3490
[rfc3501]: https://datatracker.ietf.org/doc/html/rfc3501#section-5.1.3
[multibase]: https://github.com/multiformats/multibase
[rfc3986]: https://www.rfc-editor.org/rfc/rfc3986#section-2.1
[rfc2045]: https://datatracker.ietf.org/doc/html/rfc2045#section-6.7
[rfc2047]: https://datatracker.ietf.org/doc/html/rfc2047#section-4.2
[rfc3629]: https://datatracker.ietf.org/doc/html/rfc3629
[rfc2781]: https://datatracker.ietf.org/doc/html/rfc2781
[uax15]: https://www.unicode.org/reports/tr15/
[u39]: https://www.unicode.org/versions/Unicode15.0.0/ch03.pdf
[iso8859]: https://en.wikipedia.org/wiki/ISO/IEC_8859-1
[rfc20]: https://datatracker.ietf.org/doc/html/rfc20
[phc]: https://github.com/C2SP/C2SP/blob/main/phc-strings.md
[rfc7468]: https://www.rfc-editor.org/rfc/rfc7468
[api-library]: https://pub.dev/documentation/convertlib/latest/convertlib/convertlib-library.html
[iana-charsets]: https://www.iana.org/assignments/character-sets/character-sets.xhtml
[base_codecs]: https://pub.dev/packages/base_codecs
[base32]: https://pub.dev/packages/base32
[open an issue]: https://github.com/bitanon/convertlib/issues
[SECURITY.md]: https://github.com/bitanon/convertlib/blob/main/SECURITY.md
