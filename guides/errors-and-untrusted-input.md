# Errors and untrusted input

Decoders in convertlib read more than one spelling of the same data where
the format allows it, and throw a `FormatException` when the input is not
valid. This guide covers what they accept, what they reject, how to decode
without exceptions, and what to watch for with untrusted input and
secrets.

## What happens to bad input

```mermaid
flowchart TD
  input["Encoded input"] --> valid{"Valid for the codec?"}
  valid -- "yes" --> value["The decoded value"]
  valid -- "no" --> how{"How was it called?"}
  how -- "fromHex<br/>or Codecs.hex.decode" --> fe["FormatException<br/>that names the position"]
  how -- "tryFromHex" --> null["null"]
  how -- "a lenient text decoder" --> fffd["U+FFFD in place<br/>of each bad sequence"]
```

## What decoders accept

Decoders are lenient where the format allows it:

| Decoder                       | Also accepts                                                            |
| ----------------------------- | ----------------------------------------------------------------------- |
| Hex                           | Either case: `DEAD` and `dead` give the same bytes.                     |
| RFC 4648 Base-32              | Lowercase, and missing or partial padding: `mzxq` reads as `MZXQ====`.  |
| Crockford Base-32             | Either case; `O` reads as `0`, and `I` and `L` read as `1`.             |
| Standard and URL-safe Base-64 | Both alphabets, `+/` and `-_`, and missing padding.                     |
| MIME and PEM Base-64          | Line breaks and any other character outside the alphabet, skipped.      |
| Multibase                     | Any amount of padding, and either Base-64 alphabet under either prefix. |
| Base-85                       | More than one text for the same partial last group.                     |

Decoding with `padding: false`, or with a `NoPadding` instance, is the
exception: it rejects `=`.

So several texts can decode to the same bytes. To tell whether two values
are the same, compare the decoded bytes, not the text.

## What decoders reject

Invalid input raises a `FormatException`. Diagnostics can identify a
field, position or length. Keep the original input out of logs and
consider whether even its length or the error position is sensitive.

```dart
fromBase64('ab!d'); // FormatException: Invalid character at 2
fromUtf8([0x68, 0xFF]); // FormatException: Invalid lead byte at 1
```

Encoders throw too, when their input cannot be encoded:

```dart
toAscii('café'); // FormatException: Invalid character at 3
toLatin1('5€'); // FormatException: Invalid character at 1
toUtf8('a\uD800'); // FormatException: Unpaired high surrogate at 1
toBase85([1, 2, 3], codec: Base85Codec.z85); // FormatException: Invalid length 3: not a multiple of 4
toBase85([1, 2, 3], codec: Base85Codec.ipv6); // FormatException: Invalid length 3: not 16 bytes
```

## Decoding without exceptions

Every decoder function but `fromCrypt` has a `tryFrom<Name>` twin that
returns `null` instead of throwing:

```dart
final bytes = tryFromHex(input);
if (bytes == null) {
  // not hex
}
```

With a `Codecs` value, catch the `FormatException`:

```dart
try {
  final bytes = Codecs.base32Crockford.decode(input);
} on FormatException {
  // not Crockford Base-32
}
```

## Malformed text

UTF-8, UTF-16, UTF-32, Latin-1 and ASCII decoders throw on malformed input
by default. To read it anyway, ask for `U+FFFD` (�) in place of each bad
sequence, with the `allowMalformed` flag or a `lenient` instance:

```dart
fromUtf8([0x68, 0xFF], allowMalformed: true); // 'h�'
fromImapUtf7('&Jjo!', lenient: true); // '☺!'
```

Each of them also has a `Lenient` value in `Codecs`, such as
`Codecs.utf8Lenient`. Lenient only changes decoding: encoding still throws
on what the format cannot hold.

```dart
Codecs.utf8Lenient.decode([0x68, 0xFF]); // 'h�'
```

## Limit the length of untrusted input

Base-36, Base-58, Base-62 and the `BigInt` conversions read the whole input
as one number, and their time grows with the square of its length: a
megabyte can take minutes. Check the length of untrusted input before
decoding it, as these encodings are meant for short values:

```dart
if (input.length > 128) throw FormatException('Too long');
final key = fromBase58(input);
```

For streams, cap both the size of each chunk and the total input.
`QuotedPrintableCodec.withWhitespaceLimit` also bounds consecutive
spaces and tabs across chunks. See [Streaming](streaming.md#memory).

## Secrets

An encoding hides nothing: anyone can decode Base-64 or hex. Encrypt a
secret first, with a library such as `cipherlib`, if it must stay secret.

When you do encode or decode a secret, such as a key:

- **Compare decoded bytes.** `constantTimeEquals(a, b)` reads every
  element when lengths match. Decoding can take data-dependent time.
  See [Compare MACs and digests](bytes-and-words.md#compare-macs-and-digests)
  for the limits of this guarantee.
- **Decode once.** A timing attack on decoding needs many decodes of the
  same secret. Decode it once, and keep its bytes.
- **Keep it out of `String`s.** convertlib does not zero its working
  memory, and a `String` cannot be zeroed at all. Encode with a
  `to<Name>Bytes` function, such as `toHexBytes`, decode from bytes with a
  codec's `decoder.convert`, and zero the buffers you own when you are
  done.

```dart
final text = toHexBytes(key); // ASCII codes, no String
final back = Base16Codec.lower.decoder.convert(text);
// ... use them, then:
text.fillRange(0, text.length, 0);
back.fillRange(0, back.length, 0);
```

The `as<Type>List` functions, such as `asUint8List`, return a view of their
input when they can, so zeroing such a result zeroes the input too.

[All guides](README.md) · Next: [Streaming and large inputs](streaming.md)
