# Integration: notes for convertlib

Read with the shared `integration` skill
(<https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/integration/SKILL.md>,
or `../agent-skills/plugins/dart/skills/integration/SKILL.md`). These notes win
where the two disagree.

Agreement checks here: `toBase32(x, codec: c)` == `c.encode(x)`, chunked ==
whole, stream == whole, `toXBytes` == `toX` as bytes.

## Layout

```
main.dart             runs the sections in README order, throws on failure
src/harness.dart      inputs (text, unicode, data) and helpers:
                      run / runAsync (record a throw), check, checkThrows
src/codec_api.dart    codecApi(label, IterableCodec, input, chunked:)
                      stringCodecApi(label, Codec<String, String>, input)
                      functionsApi(label, to:, from:, tryFrom:, toBytes:, invalid:)
src/base_n.dart       binary .. Base-85: every function, flag and codec instance
src/text.dart         UTF-8/16/32, ISO-8859-1, ASCII, Punycode, IMAP UTF-7,
                      percent, quoted-printable
src/identifiers.dart  BigInt, Bech32/SegWit, multibase
src/crypt.dart        PHC / MCF: CryptData, the builder, CryptFormat
src/codecs.dart       Codecs: every value in a list of its direction, so
                      the compiler checks its type arguments; getByName
src/typed_data.dart   toUint8List, asUint8List, words, numbers, read/write at an offset
src/scenarios.dart    end-to-end flows: JWT, data: URLs, query strings and
                      forms, MIME mail, IDN and IMAP names, human-facing IDs,
                      wallet addresses and CIDs, file and socket streams
src/extending.dart    user-defined codecs on the open core classes, and a
                      user type extending ByteCollector
```

A green run ends with "All checks passed."; a failed one throws, listing
the failed checks.

## Where new API goes

1. **A new codec:** in its section, `functionsApi(...)` for its
   `to<X>`/`from<X>`/`tryFrom<X>` (with an `invalid` input that `tryFrom<X>`
   must reject), one `toX(..., codec:)` override, and `codecApi(...)` for
   every `static const` instance. Pass `chunked: true` only if its
   converters support `startChunkedConversion` (the README's Streaming
   section lists the ones that don't).
2. **A new variant or flag:** add it to the codec map or a `functionsApi`
   call.
3. **A new `static const` instance** of a codec that `Codecs` covers gets
   a `Codecs` value too: add it to the list of its direction in
   `src/codecs.dart`.
4. **A new `ByteCollector` format:** add it to the `formats` map in
   `extending.dart`.
5. The whole run stays well under a second.

## Traps

- Punycode and IMAP UTF-7 are `Codec<String, String>`: use
  `stringCodecApi`.
- A text codec's input is code points (`unicode.runes.toList()`), not
  bytes.
- A `BigInt` has no leading zero bytes, so `fromBigInt(toBigInt(x))` is
  shorter than `x` when `x` starts with zero: use input without one.
- Z85 takes whole 4-byte groups; the IPv6 form of Base-85 exactly 16 bytes.
- `Bech32Data.words` must be a valid grouping of whole bytes before
  `.bytes`; build words with `Bech32Data.fromBytes`.
- `ByteEncoder`/`ByteDecoder` subclasses must override `convert` to return
  a `Uint8List` (delegate to `super.convert`).
