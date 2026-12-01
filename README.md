<h1 align="center">convertlib</h1>

<p align="center">
  <b>Fast, error-resilient, zero-dependency codecs for Dart.</b>
</p>

<p align="center">
  Binary&nbsp;&middot;&nbsp;Octal&nbsp;&middot;&nbsp;Hex&nbsp;&middot;&nbsp;Base-32&nbsp;&middot;&nbsp;Base-36&nbsp;&middot;&nbsp;Base-45&nbsp;&middot;&nbsp;Base-58&nbsp;&middot;&nbsp;Base-62&nbsp;&middot;&nbsp;Base-64&nbsp;&middot;&nbsp;Base-85&nbsp;&middot;&nbsp;Bech32&nbsp;&middot;&nbsp;Punycode&nbsp;&middot;&nbsp;IMAP&nbsp;UTF&#8209;7&nbsp;&middot;&nbsp;Multibase&nbsp;&middot;&nbsp;Percent&nbsp;/&nbsp;URL&nbsp;&middot;&nbsp;Quoted&#8209;Printable&nbsp;&middot;&nbsp;BigInt&nbsp;&middot;&nbsp;UTF-8&nbsp;/&nbsp;16&nbsp;/&nbsp;32&nbsp;&middot;&nbsp;PHC&nbsp;/&nbsp;Modular&nbsp;Crypt
</p>

<p align="center">
  <a href="https://pub.dev/packages/convertlib"><img src="https://img.shields.io/pub/v/convertlib?label=pub" alt="package version"></a>
  <a href="https://dart.dev/guides/whats-new#september-8-2021-214-release"><img src="https://img.shields.io/badge/dart-%3e%3d%202.19.0-39f?logo=dart" alt="dart support"></a>
  <a href="https://pub.dev/packages/convertlib/score"><img src="https://img.shields.io/pub/likes/convertlib?logo=dart" alt="likes"></a>
  <a href="https://pub.dev/packages/convertlib/score"><img src="https://img.shields.io/pub/points/convertlib?logo=dart&amp;color=teal" alt="pub points"></a>
  <a href="https://codecov.io/gh/bitanon/convertlib"><img src="https://codecov.io/gh/bitanon/convertlib/graph/badge.svg?token=ISIYJ8MNI0" alt="codecov"></a>
  <a href="https://github.com/bitanon/convertlib/actions/workflows/test.yml"><img src="https://github.com/bitanon/convertlib/actions/workflows/test.yml/badge.svg?branch=master" alt="test"></a>
</p>

A pure-Dart library of fast, error-resilient codecs: binary, octal, hex,
Base-32, Base-36, Base-45, Base-58, Base-62, Base-64, Base-85, Bech32, Punycode,
IMAP UTF-7, multibase, percent (URL) encoding, quoted-printable, BigInt,
UTF-8, UTF-16, UTF-32, and the PHC / Modular Crypt Format — with a rich set of
alphabet variants, optional padding, and zero dependencies.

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

|     | Feature                               | What you get                                                                                                                                                            |
| :-: | ------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 🌍  | **Runs on every platform**            | Pure Dart with no native code or FFI — the same library works on the VM, Flutter (Android, iOS, Windows, macOS, Linux), and the web (dart2js and dart2wasm).            |
| 📦  | **Zero dependencies**                 | Nothing is pulled into your dependency tree.                                                                                                                            |
| 🔡  | **Broad coverage**                    | Base-2, Base-8, Base-16, Base-32, Base-36, Base-45, Base-58, Base-62, Base-64, Base-85, Bech32, Punycode, IMAP UTF-7, multibase, percent (URL) encoding, quoted-printable, BigInt, UTF-8, UTF-16, UTF-32, and the PHC / Modular Crypt Format, each with a symmetrical `to`/`from` pair. |
| 🎛️  | **Many alphabet variants**            | RFC 4648 standard, base32hex, Crockford, z-base-32, geohash, word-safe, URL/filename-safe Base-64, bcrypt, IMAP, and line-wrapped MIME and PEM.                                                    |
| ✳️  | **Optional padding**                  | Encode and decode with or without `=` padding.                                                                                                                          |
| 🛡️  | **Error resilient**                   | Decoders accept case and alphabet variations where the encoding allows it, and raise typed errors on genuinely invalid input.                                           |
| 🧩  | **Convenient output**                 | Results integrate with `ByteCollector`, the digest container shared with `hashlib`, for one-call re-encoding.                                                           |
| ⚙️  | **Bytes or strings, throwing or not** | Every encoder has a `to<Name>Bytes` twin returning a `Uint8List`, every decoder a non-throwing `tryFrom<Name>` returning `null`, plus a top-level `constantTimeEquals`. |

## 📦 Install

```yaml
dependencies:
  convertlib: ^3.7.0
```

or run `dart pub add convertlib`. A single import exposes every codec:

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
[example](https://github.com/bitanon/convertlib/tree/master/example) folder.

## 🧬 Supported codecs

| Encoding              | Class         | Encode                      | Decode                        |          Source          |
| --------------------- | ------------- | --------------------------- | ----------------------------- | :----------------------: |
| Binary (Base-2)       | `Base2Codec`  | `toBinary`, `toBinaryBytes` | `fromBinary`, `tryFromBinary` |            —             |
| Octal (Base-8)        | `Base8Codec`  | `toOctal`, `toOctalBytes`   | `fromOctal`, `tryFromOctal`   |            —             |
| Hexadecimal (Base-16) | `Base16Codec` | `toHex`, `toHexBytes`       | `fromHex`, `tryFromHex`       |   [RFC-4648][rfc4648]    |
| Base-32               | `Base32Codec` | `toBase32`, `toBase32Bytes` | `fromBase32`, `tryFromBase32` |   [RFC-4648][rfc4648]    |
| Base-36               | `Base36Codec` | `toBase36`, `toBase36Bytes` | `fromBase36`, `tryFromBase36` |            —             |
| Base-45               | `Base45Codec` | `toBase45`, `toBase45Bytes` | `fromBase45`, `tryFromBase45` |   [RFC-9285][rfc9285]    |
| Base-58               | `Base58Codec` | `toBase58`, `toBase58Bytes` | `fromBase58`, `tryFromBase58` |     [Draft][base58]      |
| Base-62               | `Base62Codec` | `toBase62`, `toBase62Bytes` | `fromBase62`, `tryFromBase62` |            —             |
| Base-64               | `Base64Codec` | `toBase64`, `toBase64Bytes` | `fromBase64`, `tryFromBase64` |   [RFC-4648][rfc4648]    |
| Base-85               | `Base85Codec` | `toBase85`, `toBase85Bytes` | `fromBase85`, `tryFromBase85` |  [Ascii85][ascii85], [Z85][z85]  |
| Bech32                | `Bech32Codec` | `toBech32`                  | `fromBech32`, `tryFromBech32` |   [BIP-173][bip173], [BIP-350][bip350]   |
| SegWit address        | `SegwitCodec` | `toSegwitAddress`           | `fromSegwitAddress`, `tryFromSegwitAddress` |   [BIP-173][bip173], [BIP-350][bip350]   |
| Punycode              | `PunycodeCodec` | `toPunycode`              | `fromPunycode`, `tryFromPunycode` |   [RFC-3492][rfc3492], [RFC-3490][rfc3490]   |
| IMAP UTF-7            | `ImapUtf7Codec` | `toImapUtf7`              | `fromImapUtf7`, `tryFromImapUtf7` |   [RFC-3501][rfc3501]    |
| Multibase             | `Multibase`   | `toMultibase`               | `fromMultibase`, `tryFromMultibase` |   [Multibase][multibase]   |
| Percent (URL)         | `PercentCodec` | `toPercent`, `toPercentBytes` | `fromPercent`, `tryFromPercent` |   [RFC-3986][rfc3986]    |
| Quoted-Printable      | `QuotedPrintableCodec` | `toQuotedPrintable`, `toQuotedPrintableBytes` | `fromQuotedPrintable`, `tryFromQuotedPrintable` |   [RFC-2045][rfc2045], [RFC-2047][rfc2047]   |
| BigInt                | `BigIntCodec` | `toBigInt`                  | `fromBigInt`, `tryFromBigInt` |            —             |
| UTF-8                 | `UTF8Codec`   | `toUtf8`                    | `fromUtf8`, `tryFromUtf8`     |   [RFC-3629][rfc3629]    |
| UTF-16                | `UTF16Codec`  | `toUtf16`                   | `fromUtf16`, `tryFromUtf16`   |   [RFC-2781][rfc2781]    |
| UTF-32                | `UTF32Codec`  | `toUtf32`                   | `fromUtf32`, `tryFromUtf32`   |   [Unicode §3.9][u39]    |
| Modular Crypt Format  | `CryptFormat` | `toCrypt`                   | `fromCrypt`                   | [PHC string format][phc] |

[rfc4648]: https://datatracker.ietf.org/doc/html/rfc4648
[rfc3629]: https://datatracker.ietf.org/doc/html/rfc3629
[rfc2781]: https://datatracker.ietf.org/doc/html/rfc2781
[u39]: https://www.unicode.org/versions/Unicode15.0.0/ch03.pdf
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

### 🔤 Alphabet variants

**Base-16** — `toHex(..., upper: true)` selects the uppercase alphabet:

- `Base16Codec.upper` — `0123456789ABCDEF`
- `Base16Codec.lower` — `0123456789abcdef` (default)

**Base-32** — pass `codec:` to pick an alphabet, `lower:`/`padding:` to tweak it:

- `Base32Codec.standard` (RFC-4648) — `ABCDEFGHIJKLMNOPQRSTUVWXYZ234567` (default)
- `Base32Codec.lowercase` — `abcdefghijklmnopqrstuvwxyz234567`
- `Base32Codec.hex` / `.hexLower` — base32hex, `0-9A-V` / `0-9a-v`
- `Base32Codec.crockford` — `0123456789ABCDEFGHJKMNPQRSTVWXYZ` (decoding is
  case-insensitive and accepts `I`/`i`/`L`/`l` as `1` and `O`/`o` as `0`)
- `Base32Codec.geohash` — `0123456789bcdefghjkmnpqrstuvwxyz`
- `Base32Codec.z` — z-base-32, `ybndrfg8ejkmcpqxot1uwisza345h769`
- `Base32Codec.wordSafe` — `23456789CFGHJMPQRVWXcfghjmpqrvwx`

**Base-36** — `toBase36(..., upper: true)` selects the uppercase alphabet.
Decoding accepts both cases. Each leading zero byte is written as `0`, and
there is no padding:

- `Base36Codec.standard` — `0123456789abcdefghijklmnopqrstuvwxyz` (default)
- `Base36Codec.upper` — `0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ`

**Base-45** (RFC-9285, the alphanumeric mode of QR codes) — each group of 2
bytes is written as 3 characters, and a final byte as 2. There is no padding,
and decoding accepts only uppercase:

- `Base45Codec.standard` — `` 0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./: ``
  (default; note the space)

**Base-58** — pass a `codec:` to pick an alphabet. Each leading zero byte is
written as the alphabet's first character, and there is no padding:

- `Base58Codec.standard` (Bitcoin) —
  `123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz` (default)
- `Base58Codec.flickr` —
  `123456789abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ`
- `Base58Codec.ripple` —
  `rpshnaf39wBUDNEGHJKLM4PQRST7VWXYZ2bcdeCg65jkm8oFqi1tuvAxyz`

**Base-62** — no standard fixes the letter order, so pass `lowerFirst: true`
(to encode and to decode) or a `codec:` to match the other side. Each leading
zero byte is written as `0`, and there is no padding:

- `Base62Codec.standard` —
  `0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz` (default)
- `Base62Codec.lowerFirst` —
  `0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ`

**Base-64** — pass `url: true` for URL/filename-safe output, `padding: false`
to drop `=`, or a `codec:`:

- `Base64Codec.standard` (RFC-4648) — `A-Za-z0-9+/` (default)
- `Base64Codec.urlSafe` — `A-Za-z0-9-_`
- `Base64Codec.bcrypt` — `./A-Za-z0-9`
- `Base64Codec.imap` (RFC-3501) — `A-Za-z0-9+,`
- `Base64Codec.mime` (RFC-2045) — `A-Za-z0-9+/`, padded, in lines of 76
  characters separated by CRLF. Decoding skips every character outside the
  alphabet, such as line breaks.
- `Base64Codec.pem` (RFC-7468) — like `mime`, in lines of 64 characters
  separated by LF, for the body of a PEM block.
- `Base64Codec.wrapped(lineLength, lineSeparator: ...)` — like `mime`, with
  your own line length (a multiple of 4) and separator.

**Base-85** — pass a `codec:` to pick a variant. Each group of 4 bytes is
written as 5 characters:

- `Base85Codec.standard` (Ascii85, as in PostScript and PDF) — the 85
  characters from `!` to `u` (default). An all-zero group is written as `z`;
  decoding also accepts a `<~ ~>` frame and whitespace.
- `Base85Codec.z85` (ZeroMQ) —
  `` 0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ.-:+=^!/*?&<>()[]{}@%$# ``
  (whole groups only: a multiple of 4 bytes)
- `Base85Codec.git` (git binary patches, Python's `b85encode`) —
  `` 0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz!#$%&()*+-;<=>?@^_`{|}~ ``
- `Base85Codec.ipv6` (RFC 1924) — exactly 16 bytes as one 20-character
  number, with the `git` alphabet

**Bech32** — a human-readable part, the separator `1`, a data part of 5-bit
words, and a 6-character checksum, with the alphabet
`qpzry9x8gf2tvdw0s3jn54khce6mua7l`. `toBech32(hrp, bytes)` regroups bytes into
5-bit words, as Nostr keys do; `fromBech32` returns a `Bech32Data` with the
`hrp`, the `words`, and the `bytes`. Pass `m: true` or a `codec:`:

- `Bech32Codec.bech32` (BIP-173) — checksum constant `1`, at most 90
  characters (default)
- `Bech32Codec.bech32m` (BIP-350) — checksum constant `0x2bc830a3`, at most 90
  characters
- `Bech32Codec.lightning` — Bech32 without the length limit, as BOLT 11
  invoices use it

`toSegwitAddress(hrp, version, program)` and `fromSegwitAddress(address)`
handle Bitcoin SegWit addresses, choosing Bech32 for version 0 and Bech32m for
later versions such as Taproot.

**Punycode** (RFC 3492) — the encoding of internationalized domain names: the
ASCII characters, a `-`, then the other characters as base-36 numbers with the
digits `abcdefghijklmnopqrstuvwxyz0123456789` (decoding accepts both cases).
Pass `domain: true` or a `codec:`:

- `PunycodeCodec.standard` — the whole string, without a prefix:
  `bücher` ⇄ `bcher-kva` (default)
- `PunycodeCodec.domain` — each non-ASCII label of a domain name, with the
  IDNA prefix `xn--`: `münchen.de` ⇄ `xn--mnchen-3ya.de`. It does not
  lowercase or normalize the labels (Nameprep / UTS #46).

**IMAP UTF-7** (RFC 3501) — the modified UTF-7 of IMAP mailbox names: printable
ASCII as it is, `&` as `&-`, and each run of other characters as `&`, the
modified Base-64 (`A-Za-z0-9+,`, as in `Base64Codec.imap`) of
its UTF-16BE, and `-`: `Entwürfe` ⇄ `Entw&APw-rfe`. Pass `lenient: true` or a
`codec:`:

- `ImapUtf7Codec.standard` — decoding accepts only the one form an encoder
  writes, so a name that would encode differently throws (default)
- `ImapUtf7Codec.lenient` — decoding also accepts printable ASCII in Base-64,
  two runs in a row, a run without its `-`, a stray `&`, and raw non-ASCII.
  Both still throw on a run that cannot be decoded.

**Multibase** — self-describing text: a prefix character names the encoding
of the rest (`z` base58btc, `m` Base-64, `f` hex, …), so `fromMultibase` needs
no other argument. `toMultibase(utf8.encode('yes mani !'), Multibase.base58Btc)`
is `z7paNL19xttacUY`, and `Multibase.of(text)` tells which encoding a text
uses. The `Multibase` enum has every encoding of the [multibase table][multibase]
except `proquint` and `base256emoji`, each checked against its official test
vectors: `base2`, `base8`, `base10`, `base16`, `base16Upper`, the base32 family
(`base32`, `base32Upper`, `base32Pad`, `base32PadUpper`, `base32Hex`,
`base32HexUpper`, `base32HexPad`, `base32HexPadUpper`, `base32Z`), `base36`,
`base36Upper`, `base45`, `base58Btc`, `base58Flickr`, and the base64 family
(`base64`, `base64Pad`, `base64Url`, `base64UrlPad`). Leading zero bytes are
kept, and base16, base32 and base36 decode in either case. Multibase `base8`
groups bits from the start, as RFC 4648 does, unlike `toOctal`.

**Percent / URL** (RFC 3986) — each byte outside the unreserved characters is
written as `%` and two uppercase hex digits: the UTF-8 of `a b/é` ⇄
`a%20b%2F%C3%A9`. It encodes any bytes, unlike `Uri.encodeComponent`, which
encodes the UTF-8 of a string. Decoding accepts both cases and keeps any other
ASCII character. Pass `component: true`, `form: true`, or a `codec:`:

- `PercentCodec.standard` — keeps the RFC 3986 unreserved characters
  `` ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~ ``
  (default)
- `PercentCodec.component` — also keeps `!'()*`, matching
  `Uri.encodeComponent` and JavaScript's `encodeURIComponent`:
  `` ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~!'()* ``
- `PercentCodec.form` — HTML form query strings, matching
  `Uri.encodeQueryComponent`: keeps
  `` ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~ ``,
  and writes a space as `+` (decoding reads `+` as a space)
- `PercentCodec.custom(unreserved, spaceAsPlus: false)` — keeps exactly the
  ASCII characters you list

**Quoted-Printable** (RFC 2045, RFC 2047) — the encoding of MIME email bodies
and headers. Each printable ASCII byte is written as it is, and every other
byte as `=` and two uppercase hex digits: the UTF-8 of `café = 1` ⇄
`caf=C3=A9 =3D 1`. Decoding is lenient, as RFC 2045 suggests: it accepts
lowercase hex, keeps a `=` that starts no escape (with the character after
it), and throws only on a character above U+00FF. Pass `binary: true`,
`header: true`, or a `codec:`:

- `QuotedPrintableCodec.standard` — for text (default). It keeps
  `` !"#$%&'()*+,-./0123456789:;<>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\]^_`abcdefghijklmnopqrstuvwxyz{|}~ ``
  and the space and tab, except at the end of a line. Each CRLF is a line
  break, a lone CR or LF is escaped, and longer lines are folded at 76
  characters with a soft line break (`=` and CRLF). A line of a single `.` is
  written as `=2E`, so SMTP does not read it as the end of the message.
  Decoding drops soft line breaks and the spaces at the end of a line.
- `QuotedPrintableCodec.binary` — like `standard`, but a CRLF is escaped too
  (`=0D=0A`), for data that is not text
- `QuotedPrintableCodec.header` — the "Q" encoding of header words
  (RFC 2047): keeps only
  `` ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!*+-/ ``,
  writes a space as `_`, and does not fold lines. It encodes only the text
  inside `=?charset?Q?...?=`.

**BigInt** — endianness is selectable via `msbFirst` or an explicit codec:

- `BigIntCodec.msbFirst` — treats bytes in big-endian order
- `BigIntCodec.lsbFirst` — treats bytes in little-endian order (default)

**UTF-8** — pass `allowMalformed: true` (or a `codec:`) to decode ill-formed
input instead of throwing:

- `UTF8Codec.standard` — rejects ill-formed input with a `FormatException`
  (default)
- `UTF8Codec.lenient` — clips input values outside `0..255` to their low 8 bits
  and replaces each ill-formed sequence with `U+FFFD`, as `dart:convert` does

**UTF-16 and UTF-32** (RFC 2781, Unicode §3.9) — pass `littleEndian: true`,
`bom: true`, `allowMalformed: true`, or a `codec:`. `toUtf16('a😀')` is
`00 61 D8 3D DE 00`, and `toUtf32('a😀')` is `00 00 00 61 00 01 F6 00`:

- `UTF16Codec.bigEndian` / `UTF32Codec.bigEndian` — high byte first, no byte
  order mark; a leading U+FEFF is decoded as it is (default)
- `UTF16Codec.littleEndian` / `UTF32Codec.littleEndian` — low byte first, no
  byte order mark
- `UTF16Codec.standard` / `UTF32Codec.standard` — encodes a byte order mark,
  then big-endian, as Java's `UTF-16` does. Decoding reads the byte order from
  a mark at the start and removes it, and reads big-endian without one, as
  RFC 2781 says.
- `UTF16Codec(littleEndian: ..., bom: ..., allowMalformed: ...)` (and
  `UTF32Codec(...)`) — any other combination, as a `const`. With
  `allowMalformed`, each unpaired surrogate, code unit above U+10FFFF, or
  incomplete last code unit decodes to `U+FFFD`, as Python's
  `errors='replace'` does, instead of throwing.

### 🧰 Bytes, non-throwing decode, and constant-time compare

- **Byte output** — the `to<Name>Bytes` encoders in the table above return the
  encoded ASCII as a `Uint8List`, skipping the intermediate `String`.
- **Non-throwing decoders** — the `tryFrom<Name>` decoders return `null` instead
  of throwing a `FormatException` on invalid input.
- **Constant-time compare** — `constantTimeEquals(a, b)` compares two byte lists
  without exiting early on the first mismatch, for verifying MACs and digests.
- **Streaming** — encoders and decoders support chunked conversion, so
  `encoder.bind(stream)` converts a stream as it arrives, with the same output
  as converting it whole. See [Streaming](#streaming) for the exceptions.
- **Low-level building blocks** — the generic converters `BitEncoder`/
  `BitDecoder`, `ByteEncoder`/`ByteDecoder`, and `AlphabetEncoder`/
  `AlphabetDecoder` are exported for building custom codecs.

### 📥 ByteCollector

`ByteCollector` is the byte container shared with `hashlib`, holding the output
of a hash or encoding function and re-encoding it on demand:

| Method / getter               | Description                                              |
| ----------------------------- | -------------------------------------------------------- |
| `bytes`                       | Raw bytes as `Uint8List`                                 |
| `length`                      | Number of bytes                                          |
| `buffer`                      | The backing `ByteBuffer`                                 |
| `hex([upper])`                | Hexadecimal string (optionally uppercase)                |
| `binary()` / `octal()`        | Binary / octal string representation                     |
| `base32({upper, padding})`    | Base-32 encoding                                         |
| `base64({urlSafe, padding})`  | Base-64 encoding                                         |
| `base36({upper})`             | Base-36 encoding                                         |
| `base45()`                    | Base-45 encoding (RFC 9285)                              |
| `base58({codec})`             | Base-58 encoding (Bitcoin alphabet default)              |
| `base62({lowerFirst})`        | Base-62 encoding                                         |
| `base85({codec})`             | Base-85 encoding (Ascii85 default)                       |
| `bech32(hrp, {m, codec})`     | Bech32 / Bech32m string with the human-readable `hrp`    |
| `bigInt({endian})`            | Interprets the bytes as a `BigInt` (big endian default)  |
| `number([bitLength, endian])` | Reads an unsigned integer of the given bit-length        |
| `ascii()` / `utf8()`          | Decodes bytes as ASCII / UTF-8 (`allowMalformed`)        |
| `to(encoding)`                | Decodes bytes with a given `dart:convert` `Encoding`     |
| `isEqual(other)`              | Constant-time compare against bytes, buffer, or hex text |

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
  Chrome (WASM) in CI across Dart SDK 2.19 and stable on Linux, macOS, and Windows.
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
- **Convert** : https://pub.dev/packages/convert
- **Hex** : https://pub.dev/packages/hex
- **PointyCastle** : https://pub.dev/packages/pointycastle
- **Dart Convert** : https://api.dart.dev/stable/dart-convert/dart-convert-library.html

> UTF-8 throughput is measured per source code point, not per byte.
> Crypt throughput is measured per character of the hash string.
> Base-36, Base-58 and Base-62 are quadratic in the input size, so their payload is capped at 1KB.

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
    <td><code>████████████████</code> <br> <small><b>1.23 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.13 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.42 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.88 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.98 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.14 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.5 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.24 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.39 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>169 Mbps &#128315;20.69x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>156 Mbps &#128315;27.13x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>153 Mbps &#128315;22.16x</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>███████████████░</code> <br> <small>3.35 Gbps &#128315;1.05x</small></td>
    <td><code>███████████████░</code> <br> <small>3.98 Gbps &#128315;1.06x</small></td>
    <td><code>███████████████░</code> <br> <small>3.09 Gbps &#128315;1.09x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>140 Mbps &#128315;25.08x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>130 Mbps &#128315;32.69x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>128 Mbps &#128315;26.54x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.66 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.26 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.22 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>305 Mbps &#128315;11.99x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>250 Mbps &#128315;17.07x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>219 Mbps &#128315;14.67x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>244 Kbps &#128315;14965.61x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>60.23 Mbps &#128315;70.74x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>63.16 Mbps &#128315;50.96x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>201 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>201 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.13 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.62 Mbps &#128315;35.74x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.62 Mbps &#128315;35.7x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>20.59 Mbps &#128315;54.8x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.15 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.83 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.77 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>164 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>164 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.31 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.39 Mbps &#128315;68.7x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.39 Mbps &#128315;68.82x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>54.77 Mbps &#128315;23.86x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>213 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>211 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.23 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.68 Mbps &#128315;57.89x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.68 Mbps &#128315;57.48x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>47.83 Mbps &#128315;25.76x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.33 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.02 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.81 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>█████████████░░░</code> <br> <small>3.5 Gbps &#128315;1.24x</small></td>
    <td><code>█████████████░░░</code> <br> <small>3.98 Gbps &#128315;1.26x</small></td>
    <td><code>████████████░░░░</code> <br> <small>2.87 Gbps &#128315;1.33x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.11 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.68 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.64 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.02 Gbps &#128315;2.03x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.41 Gbps &#128315;1.95x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>1.26 Gbps &#128315;2.9x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.02 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.62 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.62 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█████████░░░░░░░</code> <br> <small>2.35 Gbps &#128315;1.71x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>2.62 Gbps &#128315;1.76x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>2 Gbps &#128315;1.81x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.27 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.35 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>987 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>773 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>818 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>812 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.87 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.16 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.65 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>470 Mbps &#128315;3.98x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>496 Mbps &#128315;4.36x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>339 Mbps &#128315;4.88x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.66 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.91 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.38 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████░░░░░</code> <br> <small>1.86 Gbps &#128315;1.43x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>1.97 Gbps &#128315;1.48x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>1.65 Gbps &#128315;1.44x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>7.36 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.82 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.03 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████░░░░░░░░</code> <br> <small>3.77 Gbps &#128315;1.95x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>3.87 Gbps &#128315;2.02x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>3.01 Gbps &#128315;2.33x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>1.27 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.3 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.24 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.29 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.57 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.06 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.55 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.84 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.53 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>164 Mbps &#128315;9.45x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>165 Mbps &#128315;11.17x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>162 Mbps &#128315;9.46x</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>658 Mbps &#128315;2.35x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>687 Mbps &#128315;2.68x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>622 Mbps &#128315;2.46x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>155 Mbps &#128315;9.98x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>159 Mbps &#128315;11.59x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>148 Mbps &#128315;10.31x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.16 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.21 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.61 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>188 Mbps &#128315;16.82x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>177 Mbps &#128315;18.08x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>183 Mbps &#128315;14.27x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>100 Mbps &#128315;31.52x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>150 Mbps &#128315;21.36x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>118 Mbps &#128315;22.12x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>408 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>408 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.65 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>27.05 Mbps &#128315;15.09x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>27.12 Mbps &#128315;15.05x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>46.99 Mbps &#128315;35.19x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.47 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.52 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.14 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>396 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>396 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.79 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.34 Mbps &#128315;169.21x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.34 Mbps &#128315;169.15x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>63.61 Mbps &#128315;28.22x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>406 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>406 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.64 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.12 Mbps &#128315;79.24x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.12 Mbps &#128315;79.22x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>166 Mbps &#128315;9.92x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.76 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.83 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.13 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>█████████░░░░░░░</code> <br> <small>2.21 Gbps &#128315;1.7x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>2.23 Gbps &#128315;1.72x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.81 Gbps &#128315;1.73x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.2 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.26 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.22 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>41.18 Mbps &#128315;102.1x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>46.58 Mbps &#128315;91.49x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>40.55 Mbps &#128315;79.46x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.2 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.27 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.43 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>50.99 Mbps &#128315;82.43x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>52.13 Mbps &#128315;81.97x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>46.71 Mbps &#128315;73.36x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>906 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>914 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>710 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>623 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>633 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>667 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.55 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.64 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.34 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>218 Mbps &#128315;7.14x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>439 Mbps &#128315;3.74x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>396 Mbps &#128315;3.39x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.34 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.41 Gbps</b> &#127775;</small></td>
    <td><code>████████████░░░░</code> <br> <small>923 Mbps </small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>█████████████░░░</code> <br> <small>1.12 Gbps &#128315;1.2x</small></td>
    <td><code>███████████████░</code> <br> <small>1.32 Gbps &#128315;1.06x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.21 Gbps</b> &#128314;1.31x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small>35.31 Gbps </small></td>
    <td><code>████████████████</code> <br> <small><b>82.4 Gbps</b> &#127775;</small></td>
    <td><code>████████████░░░░</code> <br> <small>8.8 Gbps </small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████████</code> <br> <small><b>35.57 Gbps</b> &#128314;1.01x</small></td>
    <td><code>███████████████░</code> <br> <small>78.09 Gbps &#128315;1.06x</small></td>
    <td><code>████████████████</code> <br> <small><b>11.3 Gbps</b> &#128314;1.28x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>494 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>568 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>660 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>hex + BigInt.parse</td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>200 Mbps &#128315;2.48x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>183 Mbps &#128315;3.1x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>93.96 Mbps &#128315;7.02x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.42 Mbps &#128315;39.82x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>101 Mbps &#128315;5.63x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>193 Mbps &#128315;3.42x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BigInt → bytes</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>139 Mbps</b> &#127775;</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>137 Mbps </small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>126 Mbps </small></td>
  </tr>
  <tr>
    <td>toRadixString + fromHex</td>
    <td><code>████████████████</code> <br> <small>139 Mbps &#128315;1x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>136 Mbps &#128315;1x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>125 Mbps &#128315;1.01x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>38.61 Mbps &#128315;3.61x</small></td>
    <td><code>████████████████</code> <br> <small><b>224 Mbps</b> &#128314;1.64x</small></td>
    <td><code>████████████████</code> <br> <small><b>293 Mbps</b> &#128314;2.33x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>999 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.39 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>toCrypt</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>660 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.12 Gbps</b> &#127775;</small></td>
  </tr>
</tbody>
</table>

> All benchmarks are done on _AMD Ryzen 7 5800X_ CPU + _3200MHz_ RAM using compiled _exe_
>
> Dart SDK version: 3.14.0 (stable) (Wed Nov 4 16:28:39 2026 -0800) on "windows_x64"
<!-- end BENCHMARK.md -->

## 📄 License

BSD 3-Clause License. See the [LICENSE](LICENSE) file for details. Issues and
contributions are welcome at
[github.com/bitanon/convertlib](https://github.com/bitanon/convertlib).
