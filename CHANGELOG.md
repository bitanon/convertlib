# _next_

`toNfc` brings text that can be written in several ways into one form, and
`toPem` and `fromPem` write and read PEM text.

- ✨ **New**
  - `toNfc(text)` converts a `String` to Unicode Normalization Form C, with
    the data of Unicode 18.0. An `é` typed as one character and one typed as
    `e` with an accent then compare, encode and hash the same. Normalize a
    password before you hash it, so that it works from every keyboard.
  - Add the PEM codec of RFC 7468 (`PemCodec`, `PemData`, `toPem`,
    `fromPem`, `tryFromPem`, `Codecs.pem`). `toPem` writes a label and bytes
    as one block, with Base-64 lines of 64 characters. `fromPem` reads
    exactly one block: the two labels must match, the Base-64 must be padded
    and in the standard alphabet, and white space may stand anywhere in it.
- 📝 **Documentation**
  - The guide on text and character encodings explains when to normalize.

# 4.4.3

Streaming codecs keep less input between chunks, and errors omit more caller-supplied text.

- ✨ **New**
  - `QuotedPrintableCodec.withWhitespaceLimit(n)` rejects runs of more
    than `n` literal spaces or tabs, even across chunks. Existing codecs
    keep accepting runs of any length.
- 🔧 **Improvements**
  - Wrapped Base-64 emits complete triples as they arrive. Output chunks
    can arrive earlier, with the same encoded bytes. Ascii85 keeps a
    bounded tail even across long runs of whitespace.
  - Crypt errors use `params.value` in place of names such as `params[sd]`.
    Bech32 and percent errors report `invalid character at 1` in place of
    messages such as `invalid character 32 at 1: "a b"`. Wrapped Base-64
    separator errors omit the offending separator. These argument errors
    also leave `invalidValue` null.
  - `fromUtf8` decodes short input with one call fewer: ASCII at 32 bytes
    takes 20.8 ns instead of 23.3, ahead of `dart:convert`.
- 📝 **Documentation**
  - The guides explain streaming memory limits and how to compare MACs
    and digests. Equal-length byte comparisons scan both lists in full.
    Parsing and runtime timing can vary.

# 4.4.2

- 📝 **Documentation**
  - The guides moved from `doc/` to `guides/`, one folder without
    subfolders, and ten are new: text and character encodings, streaming,
    codecs at run time, addresses and identifiers, password hash strings,
    bytes and words, building a codec, performance and memory, and, for
    contributors, testing and benchmarking.
  - The API reference groups every symbol in seven categories, each with
    its guide as its page: byte encodings, text encodings, addresses and
    identifiers, password hashes, codecs by name, bytes and words, and
    building blocks.
  - The README shows the output of a new `example/showcase_example.dart`,
    and has recipes for Bech32 and Bitcoin addresses, for domains, URLs and
    forms, and for untrusted input. pub.dev shows that output and an
    excerpt of the benchmark tables as screenshots.

# 4.4.1

`Codecs.encode` and `Codecs.decode` are nearly as fast on the web as the
functions they call.

- ⚡ **Performance**
  - `Codecs.encode` and `Codecs.decode` no longer check the type of their
    result on dart2js, which cost 15-30 ns a call. On node,
    `Codecs.utf8.encode` of 3 characters takes 31 ns, where it took 59 ns
    (`toUtf8` takes 27 ns), and `Codecs.hex.decode` of 8 characters takes
    42 ns, where it took 60 ns (`fromHex` takes 41 ns). A wrong input
    still throws a `TypeError`. The VM is unchanged.

# 4.4.0

`Codecs` now has a value for every built-in variant, its main types have
short names, and `Codecs.getByName` keeps no index in memory. The README
and the new guides lead with the functions.

- ✨ **New**
  - 17 more `Codecs` values, for 69 in all: the lenient decoders
    (`utf8Lenient`, `latin1Lenient`, `asciiLenient`, `imapUtf7Lenient`, and
    a `Lenient` form of each UTF-16 and UTF-32 value), Bech32 (`bech32`,
    `bech32m`, `bech32Lightning`), SegWit addresses (`segwit`), `BigInt`
    (`bigInt`, `bigIntMsbFirst`) and the crypt format (`crypt`).
  - Type aliases for the three directions with many values: `ByteEncoding`
    for bytes to text (`Codecs<List<int>, String>`), `Charset` for text to
    bytes (`Codecs<String, List<int>>`) and `Transcoder` for text to text
    (`Codecs<String, String>`). `Codecs.values.whereType<Charset>()` lists
    the character encodings.
- 🔧 **Improvements**
  - `Codecs.getByName` keeps nothing in memory: it scans the constant names
    instead of building a map on its first call, so the library declares no
    variable that is not constant. A lookup takes up to about 0.3 µs on the
    VM, where the map took under 0.04 µs.
- 📝 **Documentation**
  - The README leads with the functions and names the `Codecs` value of
    each codec and variant beside them, and the quickstart finds a codec by
    name. The highlights add speed, testing and memory use, and the codec
    and variant tables fit the width of the API reference.
  - Guides in `doc/`, by audience: getting started, choosing a codec, and
    errors and untrusted input for users; architecture and contributing for
    contributors; and a vocabulary for both.

# 4.3.0

The new `Codecs` enum names every codec and character encoding, decoding a
`String` is faster, and errors and closed sinks no longer reveal or keep
the input.

- ✨ **New**
  - `Codecs`: 52 values, one per codec instance of the Base-N family,
    percent, quoted-printable, Punycode, IMAP UTF-7, UTF-8, UTF-16, UTF-32,
    ISO-8859-1 and ASCII, such as `Codecs.base32Crockford` and
    `Codecs.utf16le`. `encode` and `decode` convert in the codec's
    direction, as its `to<Name>` and `from<Name>` functions do, and the
    type arguments say which: `Codecs.hex` is a
    `Codecs<List<int>, String>`, `Codecs.utf8` a
    `Codecs<String, List<int>>`.
  - `Codecs.getByName` finds a value by its name, or a character encoding
    by any of its IANA charset names (`UTF-16LE`, `latin1`), ignoring case.
  - `ByteDecoder.decode` decodes a `String`. The Base-N, percent and
    quoted-printable decoders read the text directly, without a list of its
    code units; the `from<Name>` functions, `Codecs.decode` and
    `Multibase.decode` use it.
- 🔧 **Improvements**
  - Error messages name where the input is invalid, never what it holds:
    `Invalid character at 5`, where it was `Invalid character 33 at 5`, for
    characters, bytes, code units, surrogates and code points in every
    codec. A logged error no longer reveals part of a decoded secret.
    `fromSegwitAddress` no longer names the address's prefix in its
    error, and the `ArgumentError`s for a Bech32 word above 5 bits and for
    an integer too large for its bytes no longer print the value.
- ⚡ **Performance**
  - Decoding a `String` is faster on the VM: Base-2 about 6x at 1 MB, 1.8x
    at 1 KB and 1.45x at 32 B; Base-8, Base-32, Base-45 and Base-64
    1.2-1.3x from 32 B to 1 MB; Base-85 and Z85 1.1-1.4x at 1 KB and 1 MB;
    percent 1.05-1.08x. `Multibase.decode` no longer copies the text:
    base64urlpad is 1.2-1.55x faster, base8 up to 1.2x.
  - ISO-8859-1 and ASCII encoding of a `String` (`toLatin1`, `toAscii`) is
    1.15-1.4x faster on the VM from 16 B to 5 MB, and its speed no longer
    swings with where the compiler places its code.
  - UTF-8 decoding of input under 128 bytes goes straight to
    `dart:convert`: 1.05-1.1x faster at 32 characters of ASCII, Latin-1,
    CJK or mixed text, 1.02x of Cyrillic.
  - Base-36, Base-58 and Base-62 decode strings and lists in separate
    loops: one shared loop made 32 B Base-58 strings about 2x slower in an
    application that decoded both.
- 🐛 **Fixes**
  - A closed chunked conversion sink no longer keeps the input it held
    back, such as the last 2 bytes in Base-64 or part of a UTF-8 character.
    The line-wrapped Base-64 encoders (`Base64Codec.mime`, `pem` and
    `wrapped`) also zero their buffer of up to one line of input.
- 📝 **Documentation**
  - SECURITY.md: convertlib does not zero its working memory, so keep
    secrets out of `String`s and decode a secret once. It also lists two
    documented behaviors as out of scope: the radix codecs and `BigInt`
    conversions take time quadratic in the input (cap untrusted input), and
    the MIME Base-64, Multibase and Base-85 decoders are lenient by design
    (compare decoded bytes, not text).

# 4.2.0

`fromCrypt` no longer quotes a password hash in its errors, more fixes for
untrusted input, public Base-16 encoder and decoder classes, and faster
encoding and decoding on the VM for most codecs.

- ✨ **New**
  - `Base16Encoder` and `Base16Decoder` are public, as the types of
    `Base16Codec.encoder` and `Base16Codec.decoder`.
    `Base16Decoder.decode` decodes a hex `String` without a list of its
    code units; `fromHex` uses it.
- ⚡ **Performance**
  - `fromUtf16`, `fromUtf32` and the UTF-16 and UTF-32 decoders read a
    `Uint8List` without a range check per byte. On the VM, UTF-16 decoding
    is about 2.1x faster at 1 MB, 2.6x at 1 KB and 1.7x at 32 B, and UTF-32
    decoding 2.2x, 2.3x and 1.9x. Other lists decode as before.
  - Line-wrapped Base-64 encoding (`Base64Codec.mime`, `Base64Codec.pem`,
    `Base64Codec.wrapped`) of a `Uint8List` is about 1.7-1.8x faster on the
    VM from 32 B to 1 MB, and about 1.9x in 1 KB chunks from 1 KB.
  - Encoding is faster on the VM from 32 B to 1 MB: Base-16 and Base-32
    about 1.3-1.45x, Base-45 1.25-1.35x, Base-2, Base-8, Base-85 and Z85
    1.15-1.3x, and IMAP UTF-7 and quoted-printable about 1.1x. Base-36,
    Base-58 and Base-62 encode 1.05-1.25x faster at 32 B and 1 KB.
  - Decoding is faster on the VM from 32 B to 1 MB: quoted-printable about
    1.2x, Base-32, Base-45, Base-64, Base-85 and Z85 1.1-1.15x, and Base-8
    and Bech32 1.05-1.1x. IMAP UTF-7 decodes about 1.07x faster from 1 KB,
    and Base-36, Base-58 and Base-62 1.1-1.2x faster at 32 B and 1 KB.
    `AlphabetDecoder`, for a custom alphabet, is about 1.1-1.15x faster.
  - `readUint32` with `msbFirst: true` is about 1.3-1.4x faster on the VM,
    and now faster than `ByteData.getUint32`.
- 🐛 **Fixes**
  - `fromCrypt` and `CryptDecoder` no longer quote the input in the two
    messages 4.1.1 missed: a parameters segment that is not `name=value`
    pairs, and a name given twice. A hash with `=` padding and no
    parameters, such as `$scrypt$c2VjcmV0aGFzaA==`, was copied into the
    message. `toCrypt`, `CryptData.validate` and `CryptDataBuilder.build`
    still throw an `ArgumentError`, but its message no longer ends with the
    value, and its `invalidValue` is `null`.
  - The `encode` and `decode` of every codec take any `Iterable`, as their
    type says: a `Set` or a lazy `Iterable`, such as the result of `where`,
    threw a `TypeError`.
  - `dart compile exe` no longer crashes on a program in which
    `asUint8List` returns a view of an `Int8List` that the program then
    writes to: the Dart 3.14 AOT compiler crashed when it inlined that
    view. Returning such a view takes about 3.5 ns more on the VM.
  - On the web (dart2js), the strict UTF-16 and UTF-32 decoders
    (`fromUtf16`, `fromUtf32` and their codecs, one-shot and chunked) and
    the Base-16 decoder (`fromHex`, `Base16Codec`) reject an input value
    2^32 or more away from a byte, as the VM does. They read only its low
    32 bits, so `fromUtf16([0x100000000, 0x100000041])` returned `"A"`,
    and such values could be read as a byte order mark.
  - `Base64Codec.wrapped` sent in small chunks takes time linear in the
    line length, with unchanged output. Each chunk copied the part of the
    line held so far, so a line of 2^18 characters sent one byte at a time
    could take minutes. A `lineLength` of 2^32 or more now encodes on the
    web too: it threw a `RangeError`.
  - `BitEncoder.convert` and `BitDecoder.convert` throw an `ArgumentError`,
    instead of returning wrong output, for a `target` above 8 or a `source`
    above `65 - target` (`33 - target` on the web). The message gives the
    valid ranges. No codec of this package uses such widths.
  - `RadixEncoder` and `RadixDecoder` throw an `ArgumentError` for a radix
    outside 2 to 256: the length of the encoder's `alphabet`, and the
    decoder's `radix`. Below 2, or with a `radix` that is a multiple of
    2^32, they never returned; the decoder returned wrong bytes for a
    `radix` above 2^32 on the VM, or 2^29 on the web; and an encoder
    `alphabet` of more than 256 characters can only repeat bytes. Their
    docs gave the range as 2 to 255. `RadixDecoder` also throws a
    `FormatException` for a character whose value in its `alphabet` is not
    below the `radix`, which it decoded as a digit of that value. No codec
    of this package uses such a radix or alphabet.
  - `AlphabetEncoder`, `Base64Encoder` and `Base32Encoder` throw an
    `ArgumentError` for an `alphabet` with fewer than 2^`bits` (64 or 32)
    characters, whatever the input. They threw a `RangeError` only for a
    word past its end, and encoded other inputs. No codec of this package
    uses such an alphabet.
- 📝 **Documentation**
  - `fromMultibase` and `Multibase` say how decoding is lenient (padding,
    the two Base-64 alphabets, and lengths no encoder writes), so several
    texts decode to the same bytes: compare the decoded bytes, not text.
  - `ByteCollector.isEqual` says that a hex string matches in either case,
    and with an odd number of digits as if a `0` came first.
  - `toMultibase` says it uses the low 8 bits of each input value. It said
    it threw a `FormatException` for a value outside `0..255`.
  - `Base58Codec`, `Base62Codec`, `Base36Codec` and their `from` functions
    say that a megabyte of input can take minutes, not seconds.

# 4.1.1

`fromCrypt` throws a `FormatException` for every invalid string.

- 🐛 **Fixes**
  - `fromCrypt` and `CryptDecoder` throw a `FormatException`, instead of an
    `ArgumentError`, when a field has a character it does not allow. The
    message names the field but no longer quotes its value, which is often a
    password hash. `toCrypt`, `CryptData.validate` and `CryptDataBuilder`
    still throw an `ArgumentError`.

# 4.1.0

ISO-8859-1 and ASCII codecs, typed-data helpers for bytes, words and numbers,
a multibase allow-list, and fixes for untrusted input.

- ✨ **New**
  - Add the ISO-8859-1 (Latin-1) and ASCII codecs (`ISO8859Codec`,
    `ASCIICodec`, `toLatin1`, `fromLatin1`, `tryFromLatin1`, `toAscii`,
    `fromAscii`, `tryFromAscii`). Decoding is about 1.8-11x (Latin-1) and
    1.1-3x (ASCII) faster than `dart:convert` at 32 B to 1 MB on the VM;
    encoding matches it.
  - `toUint8List(data)` copies any list of bytes into a new `Uint8List`,
    like `Uint8List.fromList`: about 1.7-1.8x faster for a plain `List<int>`
    at 32 B to 1 MB on the VM, and at least as fast for a typed list.
    `asUint8List(data)` returns the same bytes without a copy when the
    memory of `data` already holds them; with `clip: false`, an element
    outside `0..255` throws a `FormatException` instead of being clipped.
  - `toUint64List`/`asUint64List`/`fromUint64Words`,
    `toUint32List`/`asUint32List`/`fromUint32Words` and
    `toUint16List`/`asUint16List`/`fromUint16Words` convert between bytes
    and 64-, 32- or 16-bit words, little-endian or (with `msbFirst: true`)
    big-endian. The `to` functions always copy; the `as` functions return a
    view of an aligned little-endian byte list. The 64-bit ones are VM-only,
    as dart2js has no `Uint64List`.
  - `fromNumber(value, length)` and `toNumber(bytes)` convert an integer to
    and from 1 to 8 bytes; `fromNumber` rejects a value that does not fit
    unless `truncate: true`.
  - `readUint16/32/64(bytes, offset)` and
    `writeUint16/32/64(bytes, offset, value)` read and write a word at any
    offset of a byte list, in either byte order.
  - `fromMultibase` and `tryFromMultibase` take `bases:`, the encodings to
    accept: text in any other is rejected before it is decoded. Untrusted
    text picks its own encoding, and the radix ones (base10, base36,
    base58) take time that grows with the square of the length.
- ⚡ **Performance**
  - `fromUtf8` (`UTF8Decoder.decode`) is faster than `dart:convert` from
    1 KB on the VM: about 1.8-2.1x for Latin-1 text (accented letters now
    build a one-byte string), 1.5x for CJK, and 1.1-1.2x for Cyrillic and
    mixed text. Below 128 bytes, input that is not all ASCII is decoded by
    `dart:convert`, which builds short strings faster (mixed text at 32 B:
    323 ns to 231 ns), unless it starts with a byte order mark, which is
    kept as U+FEFF. Decoding to code points (`UTF8Codec.decode`) is up to
    11% faster.
- 🐛 **Fixes**
  - `toQuotedPrintable` and the `standard` and `binary` quoted-printable
    encoders no longer throw a `RangeError` on input where most bytes are
    escaped, such as binary data or text in a non-Latin script: 51 to 72
    or 126 to 145 bytes that are all escaped threw, and a chunked encoding
    could throw the same way. Output that did not throw is unchanged.
  - `PunycodeCodec.domain` (`toPunycode` and `fromPunycode` with
    `domain: true`) now rejects a label with the prefix `xn--` of more than
    63 characters, the limit of a DNS label. Punycode takes time that grows
    with the square of the length, so a long label from untrusted input
    could take seconds. Decoding also rejects an `xn--` label that decodes
    to text with `。`, `．` or `｡` (U+3002, U+FF0E, U+FF61), which read as
    a dot and would make it look like two labels. Valid domain names are not
    affected.
  - Chunked decoding of quoted-printable and Ascii85 (`Base85Codec.standard`)
    now takes time linear in a run of whitespace that arrives in many small
    chunks, such as a stream from the network. Each chunk copied and scanned
    the run held so far again: 40,000 spaces, one per chunk, took about
    7 seconds on the VM. The output is unchanged.
  - The `FormatException` of `fromMultibase` for an empty text or an
    unknown prefix no longer holds the input as its `source`, so printing
    or logging it does not show text that may be a secret.
  - `constantTimeEquals` (and `ByteCollector.isEqual` with a list) compares
    whole integers on the web too: with dart2js it compared only the low
    32 bits, so `[0x100000005]` equaled `[5]`. Byte lists compare as
    before, at about 0.8-0.9x the speed on node.
- 📝 **Documentation**
  - `PunycodeCodec.standard`, `toPunycode`, `fromPunycode`, `Base58Codec`,
    `Base62Codec`, `Base36Codec` and their `from` functions say to limit
    the length of untrusted input: their time grows with the square of
    the length, so a megabyte takes seconds.
  - The README and SECURITY.md say that only `constantTimeEquals` and
    `ByteCollector.isEqual` are constant time: the encoders and decoders
    take time that depends on the data.
  - `Bech32Codec.bech32` and `toBech32` say to use Bech32m for a new
    format: a Bech32 checksum stays valid when `q` characters are
    inserted before a final `p` (BIP-350).
  - `CryptData ==` says it is not constant time, and not for checking a
    password against a stored hash.

# 4.0.0

- **Breaking Changes**:
  - Requires Dart 3.0.
  - The codec classes and their public encoders and decoders are now `final`:
    they can no longer be extended or implemented outside the package.
    `ByteCollector` and the core classes (`IterableCodec`, `BitEncoder`,
    `ByteEncoder`, `AlphabetEncoder`, `RadixEncoder`, ...) stay open.
- UTF-8 decoding of ASCII text is about 13% faster at 1 KB.

# 3.8.0

- New codecs, each with `to<Name>`, `from<Name>`, and `tryFrom<Name>`:
  - Quoted-printable (RFC 2045): `QuotedPrintableCodec` with `standard`,
    `binary` (escapes CRLF), and `header` (RFC 2047 "Q"). Also
    `toQuotedPrintableBytes`. #17
  - UTF-16 and UTF-32: `UTF16Codec` and `UTF32Codec` with `bigEndian`,
    `littleEndian`, and `standard` (writes and reads a byte order mark). The
    `const` constructor also takes `allowMalformed` (malformed input becomes
    `U+FFFD`).
  - IMAP modified UTF-7 (RFC 3501): `ImapUtf7Codec` with `standard` and
    `lenient`.
  - Multibase: the `Multibase` enum covers the multibase table except
    `proquint` and `base256emoji`; `Multibase.of` detects the prefix.
- Add the line-wrapped `Base64Codec.mime` (RFC 2045, 76 + CRLF),
  `Base64Codec.pem` (RFC 7468, 64 + LF), and `Base64Codec.wrapped`. Their
  decoders skip every character outside the alphabet, `-` and `_` included.
- Support chunked conversion (`bind`) on all encoders and decoders except
  Base-36, Base-58, Base-62, and Base-85 `ipv6`.
- Speed up `fromBigInt` (6-11x on the VM, up to 2x on the web) and `fromUtf8`
  of short ASCII text (17% at 32 bytes).
- Streaming Base-8 holds its input as bytes, using about 7x less memory
  (936 MB -> 128 MB peak for a 32 MB stream), and runs 6x faster.
- `UTF16Encoder.encode` writes into an exact-size buffer instead of a 2x one
  trimmed by a copy.
- `ByteCollector`: add `multibase([base])`, `utf16()` and `utf32()`, and a
  `codec:` parameter on `base32()` and `base64()` for the other alphabets
  (Crockford, z-base-32, geohash, bcrypt, MIME, ...).

# 3.7.0

- [**Breaking Changes**]
  - `ByteCollector.bigInt()` now defaults to `Endian.big`, matching
    `number()`. Pass `endian: Endian.little` to get the old values. The
    top-level `toBigInt` still defaults to little endian.
  - The hex, octal, and UTF-8 decoders now throw a `FormatException` on input
    values outside `0..255`. They used to keep only the low 8 bits, so
    `fromUtf8([0x141])` returned `"A"`. Use `allowMalformed: true` or
    `UTF8Codec.lenient` to keep the old UTF-8 behavior.
- New codecs. Each one comes with `to<Name>`, `from<Name>`, and
  `tryFrom<Name>`, and all except Punycode and Bech32 also have
  `to<Name>Bytes`:
  - Base-36: `Base36Codec` with `standard` (lowercase) and `upper`. Decoding
    accepts either case.
  - Base-45 (RFC 9285): `Base45Codec.standard`.
  - Base-58: `Base58Codec` with the Bitcoin (`standard`), Flickr (`flickr`),
    and Ripple (`ripple`) alphabets.
  - Base-62: `Base62Codec` with `standard` (`0-9A-Za-z`) and `lowerFirst`
    (`0-9a-zA-Z`).
  - Base-85: `Base85Codec` with Ascii85 (`standard`), Z85 (`z85`), the git
    alphabet (`git`), and the RFC 1924 IPv6 form (`ipv6`).
  - Bech32 (BIP-173) and Bech32m (BIP-350): `Bech32Codec` with `bech32`,
    `bech32m`, and `lightning` (no 90-character limit), decoding to
    `Bech32Data`. SegWit addresses get `SegwitCodec`, `SegwitAddress`,
    `toSegwitAddress`, `fromSegwitAddress`, and `tryFromSegwitAddress`.
  - Percent-encoding (RFC 3986): `PercentCodec` with `standard` (unreserved
    characters only), `component` (like `Uri.encodeComponent`), `form` (like
    `Uri.encodeQueryComponent`, with `+` for a space), and
    `PercentCodec.custom` for your own set of unreserved characters. Unlike
    `Uri`, it encodes any bytes, not only UTF-8.
  - Punycode (RFC 3492): `PunycodeCodec` with `standard`, and `domain` for
    the `xn--` labels of internationalized domain names.
- Base-36, Base-58, and Base-62 write each leading zero byte as the
  alphabet's first character (`0`, or `1` in Bitcoin Base-58), so leading
  zeros survive a roundtrip.
- Export the `RadixEncoder` and `RadixDecoder` base classes, which convert
  bytes to and from any radix up to 255. Base-36, Base-58, and Base-62 are
  built on them.
- Add the `Base64Codec.imap` alphabet (`A-Za-z0-9+,`, not padded), the
  modified Base-64 of IMAP mailbox names (RFC 3501).
- Add `base36()`, `base45()`, `base58()`, `base62()`, `base85()`, and
  `bech32(hrp)` to `ByteCollector`.
- Add `allowMalformed` to `fromUtf8`, `tryFromUtf8`, and
  `ByteCollector.utf8()`, and the `UTF8Codec.lenient` codec. They clip
  out-of-range values and decode ill-formed UTF-8 to `U+FFFD`, as
  `dart:convert` does, instead of throwing.
- `ByteCollector.utf8()` now decodes with `fromUtf8` instead of
  `dart:convert`. It accepts and rejects the same bytes, but its error
  messages now name the failing byte and its position.
- `UTF8Decoder.decode` now accepts any `List<int>`.
- Fix `fromHex` accepting `:;<=>?` as the digits `A`-`F`.
- Fix `CryptDataBuilder.build` sharing its parameter map with the built
  `CryptData`, so later `param` calls changed the built value.
- Speed up UTF-8 encoding and decoding on the VM, especially for ASCII text.

# 3.6.1

- Update `README.md` for the 3.6.0 API: the `to<Name>Bytes` byte encoders, the
  non-throwing `tryFrom<Name>` decoders, `constantTimeEquals`, the exported
  converter base classes, and the case-insensitive Crockford decoding.

# 3.6.0

- [**Breaking Changes**]
  - `CipherlibConverter` -> `BitConverter` (the exported bit-converter base class).
  - `BigIntDecoder` narrows from `Converter<BigInt, Iterable<int>>` to
    `Converter<BigInt, Uint8List>`; `BigIntCodec` decoders now return a `Uint8List`.
- Export the `ByteEncoder`, `ByteDecoder`, `AlphabetEncoder`, and `AlphabetDecoder`
  base classes, previously part of the API surface but not reachable through
  `package:convertlib/convertlib.dart`.
- Add `constantTimeEquals`, a top-level constant-time byte comparison for
  verifying MACs and digests without wrapping them in a `ByteCollector`.
- Add `toHexBytes`, `toBinaryBytes`, `toOctalBytes`, `toBase32Bytes`, and
  `toBase64Bytes`, returning the encoded ASCII output as a `Uint8List` without
  the intermediate `String`.
- Add non-throwing decoders `tryFromHex`, `tryFromBinary`, `tryFromOctal`,
  `tryFromBase32`, `tryFromBase64`, `tryFromUtf8`, and `tryFromBigInt`, which
  return `null` instead of throwing a `FormatException` on invalid input.
- Fix the UTF-8 encoder emitting invalid bytes for scalar code points in
  `U+10000..U+10FFFF`; `UTF8Encoder.convert` now uses the 4-byte form (the public
  `toUtf8` was unaffected). Verified against `dart:convert`.
- Make the Crockford Base-32 decoder case-insensitive and decode the ambiguous
  letters `I`/`i`/`L`/`l` as `1` and `O`/`o` as `0`. Encoding output is unchanged.
- Fix `ByteCollector.number` truncating values wider than 32 bits on the web; it
  now accumulates with multiplication and is exact up to `2^53` (VM unchanged).
- `ByteCollector.isEqual` returns `false` for a [String] that is not valid
  hexadecimal instead of throwing a `FormatException`, matching its contract.
- Add value-based `==` and `hashCode` to `CryptData`; a null and an empty
  `params` map now compare equal (both encode to the same string).
- PHC/crypt: allow empty parameter values (e.g. `$id$data=`), and fix the decoder
  mis-classifying a comma-containing `v=...` segment as the version.
- Speed up `fromBase32`/`fromBase64` decoding and the generic `AlphabetEncoder` by
  removing extra allocations and passes; output is byte-identical.
- Clarify the `FormatException` message for non-canonical encoded input:
  `'Invalid length'` is now `'Invalid length or non-zero trailing bits'`.

# 3.5.1

- Widen `fromUtf8` to accept any `List<int>` input instead of requiring a
  `Uint8List`. Non-`Uint8List` inputs are copied to a `Uint8List` before
  decoding.

# 3.5.0

- [**Breaking Changes**]
  - Removes `encodeString`, `decodeString` from `IterableCodec`.
- Renames internal abstract class `HashlibConverter` to `CipherlibConverter`.
- Fix `CryptDataBuilder.param` to throw an `ArgumentError` when the value is
  `null`, instead of a raw `TypeError`.
- Speed up Base-64 and Base-32 **encoding** with specialized single-pass encoders.
  Base-64 encoding now outperforms `dart:convert`.
- Speed up Base-64 and Base-32 **decoding** with specialized single-pass decoders.
  Base-64 decoding now outperforms `dart:convert`.
- Speed up `toUtf8` using `Uint8List` buffer instead of plain `List<int>`.
  UTF-8 encoding now outperforms `dart:convert`.
- Speed up `fromUtf8` with a dedicated byte-to-string decoder.
  UTF-8 decoding now matches closely with `dart:convert`.
- Refactor existing benchmarks and add missing ones. Dropping `benchmark_harness`
  dependency in favor of custom benchmarking class with better flexibility.

# 3.4.0

- Rename the package from `hashlib_codecs` to `convertlib`. The public API is
  unchanged: update the dependency to `convertlib` and imports to
  `package:convertlib/convertlib.dart`.
- The `hashlib_codecs` package continues to be published as a thin re-export of
  `convertlib` for backward compatibility, and will be discontinued after a
  migration period.

# 3.3.1

- Fix `CryptData.validate` rejecting valid Modular Crypt Format hashes such as
  `bcrypt`, whose base64 alphabet uses `.`. The `hash` field now accepts the
  same characters as the `salt` (`[a-zA-Z0-9/+.-]`), reverting the overly
  strict B64 restriction introduced in `3.3.0`.
- Document every public API element (100% dartdoc coverage) and correct several
  inaccurate doc comments, including the `Base8Codec` alphabet (`01234567`) and
  the octal/binary notes on `toOctal`.

# 3.3.0

- [**Breaking Changes**]
  - `ByteCollector.isEqual` requires an `Iterable` argument to match the full
    length; previously a strict prefix of the bytes compared equal.
  - `CryptData.validate` now follows the [PHC string format specification](https://github.com/C2SP/C2SP/blob/main/phc-strings.md)
    strictly: the hash must be a B64 string (`[a-zA-Z0-9/+]`, no `.` or `-`),
    and the version must not have leading zeros.
  - Reject invalid values after padding in `AlphabetDecoder`. Affected codecs are `Base32` and `Base64`.
- `ByteCollector.isEqual` now compares content in constant time, making it safe
  for comparing MACs and message digests
- Performance improvements (measured on Apple Silicon, 10KB inputs):
  - Base-32 decoding: ~6x faster (425 Mbps -> 2.52 Gbps)
  - Base-64 decoding: ~6.4x faster (453 Mbps -> 2.9 Gbps)
  - UTF-8 encoding: ~6.5x faster (403 Mbps -> 2.61 Gbps)
- Update the PHC string format specification link to its new home at C2SP

# 3.2.0

- [**Breaking Changes**]
  - Fix `Base32Codec.wordSafe` to use the documented word-safe alphabet
    (`23456789CFGHJMPQRVWXcfghjmpqrvwx`); it previously used the z-base-32 alphabet.
  - `ByteCollector` equality is now value-based: `==` and `hashCode` compare the
    collected bytes instead of the identity of the underlying list.
- Fix UTF-8 decoder producing wrong code points for some 2-byte sequences (e.g. `U+0100`)
- Fix `ByteCollector.isEqual` comparing against its own buffer when given a `ByteBuffer`
- Fix `ByteCollector.isEqual` ignoring the offset and length of a partial `TypedData` view
- Fix incorrect alphabets of `crockford` and `geohash` in the README
- Fix incorrect parameter descriptions of `toBase32`, `fromBase32`, `fromBase64`, and `fromUtf8`
- Document that `toUtf8` rejects unpaired surrogates

# 3.1.2

- Add const constructor to `ByteCollector` class.

# 3.1.0

- Introduce `ByteCollector` abstract class with methods for various encoding formats (hex, binary, octal, base32, base64, BigInt).
  and utility methods for equality check.

# 3.0.1

- Test release with workflow

# 3.0.0

- Set minimum Dart SDK to 2.19.0

# 2.6.0

- [**Breaking Changes**]
  - Change the behavior of the Base-8 encoder to follow the standard
  - Accept only `List<int>` instead of `Iterable<int>` in converters

# 2.5.0

- Support UTF-8 encoding and decoding.
  - New class: `UTF8Codec`
  - New methods: `toUtf8`, `fromUtf8`
- Renames:
  - `HashlibCodec` -> `IterableCodec`
- Minor performance impovements

# 2.4.1

- Refactor: Remove all sync generator to improve runtime.

# 2.4.0

- **Breaking Changes**: Uses string for salt and hash in `CryptData`
- New class `CryptDataBuilder` is available to construct `CryptData` instances.

# 2.3.0

- **Breaking Changes**: Renames PHCSF -> CryptFormat. Affected names:
  - Class:
    - `PHCSF` -> `CryptFormat`
    - `PHCSFData` -> `CryptData`
    - `PHCSFEncoder` -> `CryptEncoder`
    - `PHCSFDecoder` -> `CryptDecoder`
  - Constant:
    - `phcsf` -> `crypt`
  - Methods:
    - `toPHCSF` -> `toCrypt`
    - `fromPHCSF` -> `fromCrypt`

# 2.2.0

- Support encoding and decoding with [PHC string format specification](https://github.com/P-H-C/phc-string-format/blob/master/phc-sf-spec.md)
  - New Class : `PHCSF`
  - New Constant: `phcsf`
  - New Methods : `toPHCSF`, `fromPHCSF`

# 2.1.1

- Adds new alphabet to `Base64Codec`: [bcrypt](https://en.wikipedia.org/wiki/Bcrypt#base64_encoding_alphabet)

# 2.1.0

- Adds more alphabets to `Base32Codec`. Additional alphabets are:
  - [base32hex](https://en.wikipedia.org/wiki/Base32#base32hex)
  - Lowerase base32hex
  - [Crockford's Base32](https://en.wikipedia.org/wiki/Base32#Crockford's_Base32)
  - [Geohash's Base32](https://en.wikipedia.org/wiki/Base32#Geohash)
  - [z-base-32](https://en.wikipedia.org/wiki/Base32#z-base-32)
  - [Word-safe alphabet](https://en.wikipedia.org/wiki/Base32#Word-safe_alphabet)
- Allows the `padding` parameter to be effective to any codecs in `Base32Codec` and `Base64Codec`.

# 2.0.0

- **Breaking**: Removes all constant exports.
  - They are now available inside codec class. e.g.: `Base64Codec.urlSafe`
- **Breaking**: Modify parameters of all public methods.
- Improves encoding and decoding algorithm.
- Adds Base-8 (Octal) codec support
  - New class: `Base8Codec`
  - New methods: `fromOctal`, `toOctal`
- Renames a lot of exports
  - `Uint8Converter` -> `BitConverter`
  - `Uint8Codec` -> `HashlibCodec`
  - `BinaryCodec` -> `Base2Codec`
  - `B16Codec` -> `Base16Codec`
  - `B64Codec` -> `Base64Codec`
- Separates base encoder and decoders
  - Generic encoders: `BitEncoder`, `AlphabetEncoder`
  - Generic decoders: `BitDecoder`, `AlphabetDecoder`

# 1.2.0

- Adds `BigInt` codec support.
  - New class: `BigIntCodec`
  - New methods: `fromBigInt`, `toBigInt`
  - New constant: `bigintLE`, `bigintBE`
- Updates documentations.

# 1.1.1

- Updates project description.

# 1.1.0

- Fixes padding issues with `base2` and `base16`
- In `toBase32`, uses the parameter `lower` replacing `upper`.
- Transfers `fromBase64Url` to `fromBase64` with extended alphabet.
- Transfers `toBase64Url` to `toBase64` with optional `url` parameter.
- Improves documentation

# 1.0.0

- First release
