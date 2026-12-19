# Security policy

## Supported versions

Security fixes are published in new releases on [pub.dev](https://pub.dev/packages/convertlib). We recommend using the latest release compatible with your Dart SDK. Older major or minor lines may not receive backports; ask in a report if you need a fix on a specific version line.

## Reporting a vulnerability

**Do not** open a public issue, pull request, or discussion for undisclosed security vulnerabilities. That can put users at risk before a fix is available. Use **Report a vulnerability** (private vulnerability reporting) in the [**Security** tab](https://github.com/bitanon/convertlib/security).

## What to include

Helpful information for triage and fixes:

- A short description of the issue and the affected component (e.g. a Base-32/64 codec, hex, BigInt conversion, UTF-8, PHC/Modular Crypt Format parsing, `ByteCollector`, API usage).
- The **affected version(s)** or commit, if known, and your environment (Dart SDK, platform) if relevant.
- **Steps to reproduce** or a minimal proof of concept, when it is safe to share.
- **Impact** (confidentiality, integrity, availability) and any suggested mitigation, if you have one.

## Our process

- We aim to **acknowledge** new reports within a few business days.
- We will work with you on **coordinated disclosure**: we prefer to fix the issue, ship a release, and only then publish an advisory, unless there is a strong reason to do otherwise.
- We may ask follow-up questions or for a re-test of a pre-release fix.

## Scope (in)

Reports we want to see include:

- Incorrect encode/decode behavior with a security impact, such as a decoder accepting malformed input as valid, or wrong-alphabet / masking errors that silently corrupt or confuse data.
- Memory-safety or denial-of-service issues when handling untrusted or malformed input — for example unbounded allocation, crashes, or pathological slowdowns while decoding a Base-N string, a BigInt, or a PHC/Modular Crypt Format string.
- Timing or side-channel weaknesses in the byte comparisons performed by `constantTimeEquals` and `ByteCollector.isEqual` that could leak information about the bytes being compared.
- **Downstream integration**: convertlib is the base of the [`hashlib`](https://pub.dev/packages/hashlib) and [`cipherlib`](https://pub.dev/packages/cipherlib) packages. Issues in how those packages _consume_ convertlib should be reported to that project; report it here if you believe the flaw is in convertlib itself.

## Scope (out of scope or lower priority)

- Theoretical issues without a plausible impact for this package’s use on supported platforms.
- Treating an encoding as if it were encryption. convertlib provides **codecs, not cryptography** — Base-64, hex, and the other encodings are reversible transformations and hide nothing; using them to protect secrets is a misuse, not a vulnerability.
- Timing of encoding, decoding and input preparation. `constantTimeEquals` reads every element of equal-length lists. `ByteCollector.isEqual` uses it for the byte comparison. Lengths are public. Hex decoding, iterable conversion and custom list access can take data-dependent time. Pass already decoded byte arrays for sensitive comparisons. Dart runtimes do not guarantee constant execution time.
- [Streaming limits](guides/streaming.md#memory). Bound chunk sizes and total input. Base-8 buffers the full input. Quoted-printable body decoders retain pending spaces and tabs without a limit by default. Use `QuotedPrintableCodec.withWhitespaceLimit` to cap each run across chunks.
- Secrets left in memory. convertlib does not zero its working memory: the results it returns, and the copies it makes on the way, stay in memory until the garbage collector reuses it, and a `String` cannot be wiped at all. To handle a secret, keep it out of `String`s: encode it with a `to<Name>Bytes` function, such as `toHexBytes`, decode the encoded text from bytes with a codec's `decoder.convert`, such as `Base16Codec.lower.decoder.convert(bytes)`, and zero the results you own when you are done. The `as<Type>List` functions, such as `asUint8List`, return a view of their input instead of a copy when they can: zeroing such a result zeroes the input too. A chunked conversion keeps none of its input once it is closed.
- Slow decoding of long input by the radix codecs. Base-36, Base-58, Base-62 and the conversions to and from `BigInt` take time quadratic in the input length: a megabyte can take minutes. Limit the length of untrusted input before decoding it; these encodings are meant for short values such as keys, addresses and identifiers.
- Decoders that are lenient by design. MIME Base-64 skips every character outside its alphabet, as RFC 2045 asks; Multibase accepts any amount of padding and either Base-64 alphabet under the other's prefix; Base-85 accepts more than one text for the same partial last group. Several texts can therefore decode to the same bytes: to tell whether two values are the same, compare the decoded bytes, not the text.
- Vulnerabilities in your application that only misuse the public API (we may still document hardening, but the fix may be in your code).
- Automated tool output without a clear, reproducible security impact.

We appreciate responsible disclosure and will credit reporters in release notes or advisories when they wish to be named.
