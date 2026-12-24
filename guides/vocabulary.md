# Vocabulary

The words the guides, the README and the API reference use, grouped by
topic. A word in **bold** inside a definition has its own entry.

## Codecs and directions

- **Codec**: a pair of an **encoder** and a **decoder** that undo each
  other, such as Base-64 or UTF-8. In code, a class such as `Base64Codec`.
- **Encoder**: the half of a codec that converts what you have into the
  form you store or send: bytes into Base-64 text, a `String` into UTF-8
  bytes.
- **Decoder**: the half that converts back.
- **Direction**: which way a codec's encoder goes: bytes to text (Base-N,
  percent, quoted-printable), text to bytes (the **character encodings**),
  or text to text (Punycode, IMAP UTF-7). A `Codecs` value's type
  arguments state it, and `ByteEncoding`, `Charset` and `Transcoder` name
  these three types.
- **Variant**: one form of a codec, with its own alphabet, padding, line
  length or byte order, such as Crockford Base-32 or URL-safe Base-64.
- **Instance**: a variant as a `static const` of its codec class, such as
  `Base32Codec.crockford`.
- **`Codecs` value**: a variant as a value of the `Codecs` enum, such as
  `Codecs.base32Crockford`, for a codec chosen at run time.
- **Flag**: a named parameter of a `to<Name>` or `from<Name>` function
  that picks a variant, such as `url: true` or `padding: false`.
- **Round trip**: encoding, then decoding, and getting the input back.
  Every codec round-trips any input its encoder accepts.

## Bits and alphabets

Base-32 turns the two bytes of `fo` into `MZXQ====` in four steps:

```mermaid
flowchart LR
  bytes["Bytes<br/>f = 01100110<br/>o = 01101111"] --> groups["5-bit words<br/>01100 11001 10111 10000<br/>the last one filled with zeros"]
  groups --> values["Values<br/>12, 25, 23, 16"]
  values --> chars["Alphabet<br/>M, Z, X, Q"]
  chars --> padded["Padding<br/>MZXQ===="]
```

- **Byte**: 8 bits, a value from 0 to 255. Bytes go into convertlib as any
  `List<int>` and come out as a `Uint8List`.
- **Word**: a group of bits of a fixed size. A Base-32 encoder turns 8-bit
  words, bytes, into 5-bit words.
- **Word size**: the bits in a word: 1 for binary, 3 for octal, 4 for hex,
  5 for Base-32, 6 for Base-64.
- **Bit regrouping**: reading input as one long run of bits and cutting it
  into words of another size. Hex, Base-32 and Base-64 work this way.
- **Trailing bits**: the bits that fill the last word when the input runs
  out. Encoders write zeros, and the Base-32 and Base-64 decoders reject
  text whose trailing bits are not zero.
- **Alphabet**: the characters a codec writes, one per word value, in
  order. `A` is 0 in Base-32 and `M` is 12.
- **Padding**: `=` characters that fill the last block of Base-32 (8
  characters per 5 bytes) or Base-64 (4 characters per 3 bytes).
- **Radix**, or **base**: the number of characters in an alphabet: 16 for
  hex, 58 for Base-58.
- **Radix codec**: a codec that reads the whole input as one number and
  writes it in another radix: Base-36, Base-58, Base-62. Its time grows
  with the square of the input length, and it writes each leading zero
  byte as the first character of its alphabet.
- **Line wrapping**: breaking the output into lines of a fixed length, as
  MIME (76 characters, CRLF) and PEM (64 characters, LF) Base-64 do.

## Text

- **Character encoding**, or **charset**: a codec between text and bytes:
  UTF-8, UTF-16, UTF-32, ISO-8859-1 (Latin-1), ASCII. `Charset` is the
  type of their `Codecs` values.
- **IANA charset name**: a registered name of a character encoding, such
  as `UTF-8`, `latin1` or `UTF-16LE`. `Codecs.getByName` takes them.
- **Code point**: the number of a character in Unicode, from 0 to
  `0x10FFFF`. `€` is `0x20AC`.
- **Code unit**: one element of a Dart `String`, 16 bits. A code point
  above `0xFFFF` takes two.
- **Surrogate pair**: the two code units of a code point above `0xFFFF`. A
  lone half is an **unpaired surrogate**, which the UTF encoders reject.
- **Byte order**, or **endianness**: whether a multi-byte unit is written
  with its high byte first (big-endian, `be`) or last (little-endian,
  `le`).
- **Byte order mark (BOM)**: a code point, `U+FEFF`, written first to tell
  the byte order. `Codecs.utf16` and `Codecs.utf32` write one.
- **Normalization**: giving text that can be written in several ways one
  form, so that equal text has equal bytes. In **NFC**, the form of `toNfc`,
  a letter and its accents are one code point where Unicode has one.
- **Malformed input**: bytes that are not valid in a character encoding,
  such as `0xFF` in UTF-8.
- **Replacement character**: `U+FFFD` (�), which a **lenient** decoder
  writes in place of malformed input.

## Formats

- **Bech32 and Bech32m**: a Base-32 text with a **human-readable part**
  and a checksum, used for SegWit addresses (BIP-173 and BIP-350).
- **Human-readable part (HRP)**: the prefix of a Bech32 text before the
  `1`, such as `bc` in a Bitcoin address.
- **Checksum**: characters computed from the data and added to it, so a
  decoder can detect a typo.
- **Multibase**: text that starts with a character naming its encoding,
  such as `z` for Base-58, so a reader needs no other context.
- **Punycode**: the ASCII form of a non-ASCII domain label. Its labels
  start with the ACE prefix `xn--`, as in `xn--mnchen-3ya`.
- **Percent encoding**: writing a byte as `%` and two hex digits, as URLs
  do.
- **Quoted-printable**: writing a byte as `=` and two hex digits, and
  keeping ASCII text as it is, as email does.
- **PHC string / Modular Crypt Format**: the text form of a password hash,
  such as `$argon2id$v=19$m=65536,t=3,p=4$salt$hash`: an algorithm, a
  version, parameters, a salt and a hash.

## Behavior

- **Strict**: a decoder that throws on any input outside its format.
- **Lenient**: a decoder that also reads other spellings of the same
  data, such as either case of hex, or writes `U+FFFD` for malformed
  text. The `lenient` instances, the `allowMalformed` flag and the
  `Lenient` values of `Codecs`, such as `Codecs.utf8Lenient`, ask for the
  second kind.
- **`FormatException`**: what convertlib throws on invalid input. Its
  message names the position, never the content.
- **`tryFrom<Name>`**: a decoder function that returns `null` instead of
  throwing.
- **Chunked conversion**: converting a stream piece by piece, with the
  same output as converting it whole. A **sink** takes the pieces.
- **Constant time** means execution time is independent of secret data.
  `constantTimeEquals` scans both equal-length lists in full. This also
  applies to the byte comparison in `ByteCollector.isEqual`. Dart does
  not guarantee constant execution time.
- **View**: a typed list that shares the memory of another, as the
  `as<Type>List` functions return when they can. Writing to a view
  writes to the original.
- **`ByteCollector`**: the byte container that `hashlib` digests extend,
  which re-encodes its bytes in one call, such as `digest.base64()`.

## Testing

- **Known-answer test**: a test that checks output against vectors from
  the spec.
- **Differential test**: a test that compares a codec with an outside
  implementation over random input.
- **Paths agree**: a test that `codec:` overrides the flags of a function,
  and that every kind of input list gives the same output.
- **Fuzzing**: feeding random input to find a crash or a disagreement.

[All guides](README.md)
