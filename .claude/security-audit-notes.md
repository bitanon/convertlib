# Security audit: notes for convertlib

Read with the shared `security-audit` skill
(<https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/security-audit/SKILL.md>,
or `../agent-skills/plugins/dart/skills/security-audit/SKILL.md`). These notes
add only what it cannot know, and win where the two disagree.

## Attacker model

convertlib holds no keys, but callers convert secrets with it: a key in hex,
a token in Base-64. The attacker writes the text or bytes a caller decodes,
and sees the error text and the time a decode takes; or reads the
application's logs or memory afterwards. Scope: SECURITY.md (what is in
scope and what is not).

## Surfaces

- Every decoder in `lib/src/` and its chunked form: the base-N and radix
  codecs, multibase, bech32, punycode, percent, quoted-printable,
  IMAP UTF-7, and UTF-8, UTF-16 and UTF-32.
- Crypt parsing (`CryptData`).
- `constantTimeEquals` and `ByteCollector.isEqual`.
- `Base64Codec.wrapped` in chunks: the caller sets the line length, and
  whoever feeds the stream sets the chunk sizes.
- What a chunked sink keeps between chunks and after `close`.
- The public building blocks `BitEncoder`, `BitDecoder`, `RadixEncoder`
  and `RadixDecoder`, whose widths, radix and alphabet the caller sets.
- hashlib re-exports these codecs, so a flaw here reaches hashlib and
  cipherlib users too.

## Accepted risks

- Crypt is PHC-like, not PHC, and stays as permissive as it is: no strict
  Base-64, integer or salt rules. Ask before tightening it.
- The general decoders have no strict mode.
- `constantTimeEquals` scans equal-length lists in full. Check the byte
  comparison in `ByteCollector.isEqual` separately from hex decoding and
  iterable conversion. Dart runtimes do not guarantee constant timing.
- Multibase decoding stays lenient: any amount of padding, either Base-64
  alphabet under the other's prefix, and body lengths no encoder writes.
  Several texts decode to the same bytes; the docs say to compare the
  decoded bytes, not the text.
- `ByteCollector.isEqual` with a `String` reads hex in either case, and an
  odd number of digits as if a `0` came first. The docs say so.
- Base-85 accepts more than one text for the same partial last group.
- MIME Base-64 decoding skips every value outside its alphabet, values
  outside a byte included, as RFC 2045 asks.
- The radix codecs (Base-36, Base-58, Base-62) take time quadratic in the
  input: a megabyte can take minutes. The docs say so; callers cap the
  input.
- convertlib does not zero its working memory: results and the copies made
  on the way stay until the garbage collector reuses them, and a `String`
  cannot be wiped. SECURITY.md says so and points to the byte APIs.

## Traps

- A chunked decoder keeps state between chunks: try cuts at every byte,
  and input that ends inside an escape or a multi-byte sequence.
- The radix codecs share code: a flaw in one usually sits in the others.
- On dart2js, `|`, `&` and `>>>` keep only the low 32 bits of an input
  value. UTF-16, UTF-32 and Base-16 check the byte range with comparisons
  there (`_web ? compares : bitwise`, free on the VM); a decoder that
  checks a range bitwise needs the same.
- `ChunkedSink` joins what it holds to each new chunk, so a large `block`
  fed in small chunks is quadratic. Wrapped Base-64 holds only a partial
  triple. Ascii85 compacts pending whitespace. Test quoted-printable
  with and without the optional whitespace limit across chunk boundaries.
- Error texts name a position or a field, never an input value (AGENTS.md,
  "Error messages"). A crypt string holds a password hash and salt: crypt
  errors name the field only. Check every new message.
- A closed sink keeps no input: `ChunkedSink.release()` drops what it holds,
  and a buffer the sink owns is zeroed with `wipe` before it is dropped.
  Never zero the held input itself: a converter may have passed it on as
  its output, as Latin-1 decoding does with valid bytes.
