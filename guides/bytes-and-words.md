# Bytes and words

Hashing, ciphers and binary file formats work on bytes, and often on
16, 32 or 64-bit words built from them. convertlib has the small helpers
that this code keeps needing: copying any list into a `Uint8List`,
splitting bytes into words, reading a number at an offset, comparing
MACs and digests, and `ByteCollector`, a container that turns its
bytes into any encoding.

## Byte lists

Every function of convertlib takes any `List<int>` and returns a
`Uint8List`. To make one yourself:

```dart
toUint8List(data); // always a new copy
asUint8List(data); // the same list when it already is a Uint8List
```

`toUint8List` copies, faster than `Uint8List.fromList`. `asUint8List`
copies only when it must, so the result may be your input: writing to it,
or zeroing it, changes the input too. Use it to read, and `toUint8List`
for a copy you own.

Values outside 0 to 255 keep their low 8 bits, as `Uint8List` does. Pass
`clip: false` to reject them instead:

```dart
asUint8List([1, 300, -1]); // [1, 44, 255]
asUint8List([1, 300], clip: false); // FormatException: Invalid byte at 1
```

## Words

`toUint16List`, `toUint32List` and `toUint64List` group bytes into words,
and `fromUint16Words`, `fromUint32Words` and `fromUint64Words` turn words
back into bytes. Words are little-endian unless `msbFirst: true`, and
bytes that do not fill a last word are left out:

```dart
toUint32List([1, 0, 0, 0, 0, 0, 0, 1]); // [1, 16777216]
toUint32List([1, 0, 0, 0, 0, 0, 0, 1], msbFirst: true); // [16777216, 1]
fromUint32Words(Uint32List.fromList([1, 256])); // [1, 0, 0, 0, 0, 1, 0, 0]
```

The `as` forms, `asUint16List` and the rest, return a view of the input's
memory when its alignment and byte order allow, and a copy otherwise. The
64-bit forms run on the VM only: dart2js has no `Uint64List`.

## A number at an offset

`readUint16`, `readUint32` and `readUint64` read a word from any
`List<int>` at any offset, and the `write` forms write one, as a file
header or a packet needs:

```dart
final header = Uint8List(8);
writeUint32(header, 2, 0xCAFEBABE, msbFirst: true);
toHex(header); // '0000cafebabe0000'
readUint32(header, 2, msbFirst: true); // 0xCAFEBABE
readUint32(header, 6); // RangeError: the word would pass the end
```

`fromNumber` and `toNumber` convert an integer to and from 1 to 8 bytes:

```dart
fromNumber(0x1234, 4); // [0x34, 0x12, 0, 0]
fromNumber(0x1234, 4, msbFirst: true); // [0, 0, 0x12, 0x34]
toNumber([0x34, 0x12]); // 0x1234
```

On the web an `int` holds 53 bits exactly, so a 64-bit value above that
loses its low bits there.

## Compare MACs and digests

Use `constantTimeEquals` on already decoded byte arrays. When their
lengths match, it reads every element of both arrays even if the first
bytes differ.

```dart
if (constantTimeEquals(expectedMac, receivedMac)) {
  // accept
}
```

Lengths are public. A length mismatch returns `false` immediately.
The full scan avoids an early exit based on the first different byte.
Execution time can still depend on the list implementation, compiler
and runtime. Dart does not guarantee constant execution time.

## ByteCollector

`ByteCollector` holds bytes, such as a digest, and gives them back in any
encoding. `hashlib`'s digests extend it. To use it for your own type,
extend it and give it the bytes:

```dart
class Digest extends ByteCollector {
  const Digest(this.bytes);

  @override
  final Uint8List bytes;
}

final digest = Digest(toUtf8('digest bytes'));
digest.hex(); // '646967657374206279746573'
digest.base64(); // 'ZGlnZXN0IGJ5dGVz'
digest.base58(); // '2tuJ8CpAJMDqoy1kN'
print(digest); // its hex
```

It has a method for each encoding, with the options of its function:
`binary`, `octal`, `hex`, `base32`, `base36`, `base45`, `base58`,
`base62`, `base64`, `base85`, `bech32`, `multibase` and `bigInt`, and
`utf8`, `utf16`, `utf32` and `ascii` to read the bytes as text. The
[README](../README.md#-bytecollector) lists them all.

`isEqual` accepts bytes, a `ByteBuffer`, another collector or hex text.
It can return early for identical objects, unsupported types or invalid
hex. It uses `constantTimeEquals` for the byte comparison. Decoding hex
and copying an iterable happen first and can take variable time.

```dart
digest.isEqual('646967657374206279746573'); // true
digest.isEqual(toUtf8('digest bytes')); // true
```

[All guides](README.md) · Next: [Building a codec](custom-codecs.md)
