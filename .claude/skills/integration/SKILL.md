---
name: integration
description: Maintain convertlib's test_integration/ consumer app, which runs every public feature the way an application does. Use when adding or changing any public API (a codec, variant, option, class, member or function), when the integration gate fails, or for "integration test".
---

# Integration test: convertlib as a real app uses it

`test_integration/` is a separate Dart package that depends on convertlib by
path, like a user's project. It answers one question: **does every public
feature resolve, compile and work in a real Dart application?**

It is not a correctness suite. Known-answer vectors, differential checks and
fuzzing belong in `test/`. Here a check passes when a call runs without
throwing and a decode of its encode returns the input, or when two public
paths that must agree do (`toBase32(x, codec: c)` == `c.encode(x)`, chunked
== whole, stream == whole, `toXBytes` == `toX` as bytes).

## Layout

```
main.dart             runs the sections in README order, throws on failure
src/harness.dart      inputs (text, unicode, data) and helpers:
                      run / runAsync (record a throw), check, checkThrows
src/codec_api.dart    codecApi(label, IterableCodec, input, chunked:)
                      stringCodecApi(label, Codec<String, String>, input)
                      functionsApi(label, to:, from:, tryFrom:, toBytes:, invalid:)
src/base_n.dart       binary .. Base-85: every function, flag and codec instance
src/text.dart         UTF-8/16/32, Punycode, IMAP UTF-7, percent, quoted-printable
src/identifiers.dart  BigInt, Bech32/SegWit, multibase
src/crypt.dart        PHC / MCF: CryptData, the builder, CryptFormat
src/scenarios.dart    end-to-end flows: JWT, data: URLs, query strings and
                      forms, MIME mail, IDN and IMAP names, human-facing IDs,
                      wallet addresses and CIDs, file and socket streams
src/extending.dart    user-defined codecs on the open core classes, and a
                      user type extending ByteCollector
```

## Adding to it

When the public API grows, in the same change:

1. A new codec: in its section, `functionsApi(...)` for its
   `to<X>`/`from<X>`/`tryFrom<X>` (with an `invalid` input that `tryFrom<X>`
   must reject), one `toX(..., codec:)` override, and `codecApi(...)` for
   every `static const` instance. Pass `chunked: true` only if its converters
   support `startChunkedConversion` (the README's Streaming section lists the
   ones that don't).
2. A new variant or flag: add it to the codec map or a `functionsApi` call.
3. A new `ByteCollector` format: add it to the `formats` map in
   `extending.dart`.
4. A new core extension point: subclass it in `extending.dart`.
5. If applications use it in a way the sections don't show, add a flow to
   `scenarios.dart` (what would an app actually do with it?).
6. No published vectors. Assert round trips and agreement only; print the
   rest with `run`. Keep the whole run well under a second.

## Verify

```sh
cd test_integration && dart pub get && dart run main.dart   # must end "All checks passed."
cd .. && dart run tool/check_integration_api.dart           # must name every API element
dart analyze --fatal-infos                                  # covers test_integration/ too
```

`tool/check_integration_api.dart` builds the dartdoc index and lists every
public element `test_integration/` never names. Fix a gap by calling the
symbol, not by adding it to the tool's `_allowed` set; that set is only for
members a consumer never writes (with a comment saying why). The same tool
lives in hashlib and cipherlib; keep the copies identical apart from
`_allowed`.

CI runs `main.dart` on the stable SDK and on the 3.0 floor. After using a
newer language or SDK API in the app, check it on 3.0 too (download the SDK
zip from `storage.googleapis.com/dart-archive` into the scratchpad).

## Traps

- `List == List` is identity in Dart: compare `.join(',')`.
- Punycode and IMAP UTF-7 are `Codec<String, String>`: use `stringCodecApi`.
- A text codec's input is code points (`unicode.runes.toList()`), not bytes.
- A `BigInt` has no leading zero bytes, so `fromBigInt(toBigInt(x))` is
  shorter than `x` when `x` starts with zero: use input without one.
- Z85 takes whole 4-byte groups; the IPv6 form of Base-85 exactly 16 bytes.
- `Bech32Data.words` must be a valid grouping of whole bytes before `.bytes`;
  build words with `Bech32Data.fromBytes`.
- `ByteEncoder`/`ByteDecoder` subclasses must override `convert` to return a
  `Uint8List` (delegate to `super.convert`).
- Files go in `Directory.systemTemp.createTempSync`, deleted in `finally`.
