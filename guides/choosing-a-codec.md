# Choosing a codec

Pick the format by where the text has to go: a URL, an email, a QR code, a
person who reads it aloud. Then pick the variant: the alphabet, the
padding, the line length. This guide walks through both, with the function
to call for each. Every call here also has a `Codecs` value, for code that
picks the codec at run time; see
[The `Codecs` enum](getting-started.md#the-codecs-enum).

## Start from what you have

```mermaid
flowchart TD
  start{"What do you have,<br/>and what do you need?"}
  start -- "text, need bytes" --> charset["A character encoding<br/>toUtf8, toUtf16, toLatin1, toAscii"]
  start -- "text, need other text" --> t2t{"For what?"}
  t2t -- "a domain name" --> puny["toPunycode(text, domain: true)"]
  t2t -- "an IMAP mailbox name" --> imap["toImapUtf7"]
  start -- "bytes, need text" --> where{"Where does the text go?"}
  where -- "a URL or a token" --> url["toBase64(bytes, url: true, padding: false)"]
  where -- "JSON, XML, a text column" --> b64["toBase64"]
  where -- "a person reads or types it" --> human["toBase32 with Base32Codec.crockford<br/>or toBase58"]
  where -- "an email" --> mail["toBase64 with Base64Codec.mime<br/>or toQuotedPrintable"]
  where -- "a QR code" --> qr["toBase45"]
  where -- "a log, a test, a digest" --> hex["toHex"]
```

## Output size

Each format turns a byte into a different number of characters. For
1,000 random bytes:

```mermaid
xychart-beta
  title "Characters for 1,000 random bytes"
  x-axis ["hex", "Base-32", "Base-36", "Base-45", "Base-58", "Base-62", "Base-64", "Base-85"]
  y-axis "Characters" 0 --> 2000
  bar [2000, 1600, 1547, 1500, 1366, 1344, 1336, 1250]
```

| Function   | Characters | Per byte | Characters it uses                        |
| ---------- | ---------: | -------: | ----------------------------------------- |
| `toBinary` |      8,000 |     8.00 | `0` and `1`                               |
| `toOctal`  |      2,667 |     2.67 | `0` to `7`                                |
| `toHex`    |      2,000 |     2.00 | `0` to `9`, `a` to `f`                    |
| `toBase32` |      1,600 |     1.60 | `A` to `Z`, `2` to `7`, and `=`           |
| `toBase36` |      1,547 |     1.55 | `0` to `9`, `a` to `z`                    |
| `toBase45` |      1,500 |     1.50 | `0` to `9`, `A` to `Z`, space, `$%*+-./:` |
| `toBase58` |      1,366 |     1.37 | letters and digits but `0`, `O`, `I`, `l` |
| `toBase62` |      1,344 |     1.34 | letters and digits                        |
| `toBase64` |      1,336 |     1.34 | letters, digits, `+`, `/`, and `=`        |
| `toBase85` |      1,250 |     1.25 | `!` to `u`, and `z` for 4 zero bytes      |

Base-36, Base-58 and Base-62 read the whole input as one number, and their
time grows with the square of its length. Use them for short values, such
as keys, addresses and identifiers.

## By use

| Use                                         | Call                                            | Why                                                                                                 |
| ------------------------------------------- | ----------------------------------------------- | --------------------------------------------------------------------------------------------------- |
| A token in a URL, a cookie or a JWT         | `toBase64(bytes, url: true, padding: false)`    | No `+`, `/` or `=`, so nothing needs escaping.                                                      |
| Bytes in JSON, XML or a text column         | `toBase64(bytes)`                               | The format every platform reads; 4 characters per 3 bytes.                                          |
| The Base-64 lines of a PEM block            | `toBase64(bytes, codec: Base64Codec.pem)`       | Lines of 64 characters, ending in LF. `toPem` adds the `BEGIN` and `END` lines.                     |
| An email attachment                         | `toBase64(bytes, codec: Base64Codec.mime)`      | Lines of 76 characters, ending in CRLF (RFC 2045).                                                  |
| Email text that is mostly ASCII             | `toQuotedPrintable(bytes)`                      | ASCII stays readable; other bytes become `=XX`.                                                     |
| A word in an email header                   | `toQuotedPrintable(bytes, header: true)`        | The "Q" encoding of RFC 2047.                                                                       |
| An identifier people read aloud or type     | `toBase32(bytes, codec: Base32Codec.crockford)` | Ignores case, and reads `O` as `0` and `I` or `L` as `1`.                                           |
| A short code that must not spell a word     | `toBase32(bytes, codec: Base32Codec.wordSafe)`  | An alphabet with no vowels.                                                                         |
| An authenticator (TOTP) secret              | `toBase32(bytes, padding: false)`               | The unpadded RFC 4648 Base-32 of `otpauth` links; `fromBase32` reads it with or without padding.    |
| An identifier without look-alike characters | `toBase58(bytes)`                               | No `0`, `O`, `I` or `l`; the Bitcoin alphabet.                                                      |
| A short ID of letters and digits only       | `toBase62(bytes)`                               | No punctuation at all.                                                                              |
| Data in a QR code                           | `toBase45(bytes)`                               | Fits the QR alphanumeric mode (RFC 9285).                                                           |
| The shortest text                           | `toBase85(bytes)`                               | 5 characters per 4 bytes; `codec: Base85Codec.z85` for ZeroMQ, which takes whole groups of 4 bytes. |
| A 16-byte IPv6 address                      | `toBase85(bytes, codec: Base85Codec.ipv6)`      | 20 characters (RFC 1924).                                                                           |
| A log line, a test vector, a digest         | `toHex(bytes)`                                  | 2 characters per byte, easy to read and compare.                                                    |
| A query value or a path segment             | `toPercent(bytes, component: true)`             | Escapes as `encodeURIComponent` does.                                                               |
| A form body                                 | `toPercent(bytes, form: true)`                  | `application/x-www-form-urlencoded`: a space becomes `+`.                                           |
| A domain name with non-ASCII letters        | `toPunycode(text, domain: true)`                | `münchen.de` becomes `xn--mnchen-3ya.de`.                                                           |
| An IMAP mailbox name                        | `toImapUtf7(text)`                              | The modified UTF-7 of RFC 3501.                                                                     |
| Text to bytes                               | `toUtf8(text)`                                  | UTF-16, UTF-32, Latin-1 or ASCII only when a format asks.                                           |

Some formats take or give more than one list of bytes or one string:

| Use                                     | Functions                                                  |
| --------------------------------------- | ---------------------------------------------------------- |
| A SegWit address                        | `toSegwitAddress`, `fromSegwitAddress`                     |
| Bech32 data with a human-readable part  | `toBech32`, `fromBech32`, with `m: true` for a new format  |
| Self-describing text, such as IPFS uses | `toMultibase(bytes, Multibase.base58Btc)`, `fromMultibase` |
| An integer from bytes, and back         | `toBigInt`, `fromBigInt`                                   |
| A password hash string                  | `CryptData.builder`, `toCrypt`, `fromCrypt`                |
| A PEM key or certificate                | `toPem(PemData(label, bytes))`, `fromPem`                  |

All of them but multibase, which is an enum of its own, have `Codecs`
values too.

## Pick the variant

Each family has variants, as `static const` instances of its class. Pick
one with a flag of the function, or pass the instance as `codec:`. Each
instance is also a `Codecs` value, such as `Codecs.base32Crockford`. The
[Variants](../README.md#-variants) tables in the README list every
alphabet. The choices that matter most:

- **Padding.** Base-32 and Base-64 pad their output with `=` to a whole
  block, and `padding: false` leaves it off. By default the decoders also
  read text without padding, but `padding: false` makes them reject `=`.
- **Alphabet.** `url: true` swaps `+/` for `-_` in Base-64, and Base-32 has
  eight alphabets, from `Base32Codec.standard` to `Base32Codec.wordSafe`.
  Decode with the alphabet the text was written in. The standard and
  URL-safe Base-64 decoders read both `+/` and `-_`.
- **Case.** `toHex(bytes, upper: true)` writes upper case. Hex and RFC 4648
  Base-32 decoders read either case.
- **Lines.** `Base64Codec.mime` and `Base64Codec.pem` break their output
  into lines, and skip line breaks when decoding. For any other line
  length, pass `Base64Codec.wrapped(...)` as `codec:`.
- **Byte order.** `toUtf16` and `toUtf32` write big-endian units with no
  byte order mark. `littleEndian: true` and `bom: true` change that.

[All guides](README.md) · Next: [Errors and untrusted input](errors-and-untrusted-input.md)
