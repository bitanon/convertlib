# Addresses and identifiers

Some formats wrap bytes with more than an alphabet: a prefix that says
what the data is, or a checksum that catches a mistyped character. This
guide covers the three in convertlib: Bech32, SegWit addresses built on
it, and multibase.

## Bech32

Bech32 (BIP-173) writes data as a human-readable part (HRP), the
separator `1`, the data in a 32-character alphabet, and a six-character
checksum. The checksum catches any mistyped character, and the alphabet
leaves out characters that look alike. Bitcoin addresses, Lightning
invoices and Nostr keys use it.

`toBech32` puts bytes under a prefix, and `fromBech32` checks the checksum
and gives a `Bech32Data` back:

```dart
final key = fromHex(
    '7e7e9c42a91bfef19fa929e5fda1b72e0ebc1a4c1141673e2794234d86addf4e');
final npub = toBech32('npub', key);
// 'npub10elfcs4fr0l0r8af98jlmgdh9c8tcxjvz9qkw038js35mp4dma8qzvjptg'

final data = fromBech32(npub);
data.hrp; // 'npub'
data.bytes; // the 32 bytes of key
```

The data part is a list of 5-bit `words`. `toBech32` regroups bytes into
words, and `bytes` regroups them back. A format that defines its own
words, such as a SegWit version number, passes them to a `Bech32Data`
directly:

```dart
Bech32Codec.bech32.encode(Bech32Data('a', [0, 1, 2, 31])); // 'a1qpzlatxsft'
```

Pick the variant by what the format names:

| Variant                  | Call                             | Use                                                    |
| ------------------------ | -------------------------------- | ------------------------------------------------------ |
| Bech32 (BIP-173)         | `toBech32(hrp, bytes)`           | Formats that name BIP-173, such as Nostr keys.         |
| Bech32m (BIP-350)        | `toBech32(hrp, bytes, m: true)`  | A new format: its checksum fixes a weakness of Bech32. |
| Bech32 without the limit | `codec: Bech32Codec.lightning`   | Lightning invoices, longer than 90 characters.         |

Bech32 and Bech32m limit the whole string to 90 characters, and encoding
longer data throws an `ArgumentError`. The lightning variant has no limit.
Decoding accepts all upper case or all lower case, never a mix, and gives
the HRP in lower case.

## SegWit addresses

A Bitcoin SegWit address is Bech32 with a witness version and a witness
program. `toSegwitAddress` picks Bech32 for version 0 and Bech32m for
later versions, as BIP-350 says, and checks the program length:

```dart
final program = fromHex('751e76e8199196d454941c45d1b3a323f1433bd6');
toSegwitAddress('bc', 0, program);
// 'bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3t4'

final taproot = fromHex(
    '79be667ef9dcbbac55a06295ce870b07029bfcdb2dce28d959f2815b16f81798');
toSegwitAddress('bc', 1, taproot);
// 'bc1p0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7vqzk5jj0'
```

`fromSegwitAddress` checks the checksum, the variant the version needs,
and the program length. Pass `hrp` to accept one network only, as a wallet
should:

```dart
final address = fromSegwitAddress(input, hrp: 'bc');
address.version; // 0
address.program; // the witness program

fromSegwitAddress('bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3t4', hrp: 'tb');
// FormatException: Invalid human-readable part
tryFromSegwitAddress('not an address'); // null
```

`bc` is the Bitcoin main network and `tb` its test network.

## Multibase

Multibase text starts with one character that names its encoding, so a
reader can decode it without being told which one. IPFS content
identifiers use it.

```dart
final bytes = toUtf8('hello');
toMultibase(bytes, Multibase.base32); // 'bnbswy3dp'
toMultibase(bytes, Multibase.base58Btc); // 'zCn8eVZg'
toMultibase(bytes, Multibase.base64Url); // 'uaGVsbG8'

fromMultibase('bnbswy3dp'); // [104, 101, 108, 108, 111]
```

`Multibase.of` tells which encoding a text uses, and `bases` limits what
`fromMultibase` accepts, so input cannot pick a slow or unexpected
encoding:

```dart
Multibase.of('zCn8eVZg'); // Multibase.base58Btc
Multibase.of('zCn8eVZg')?.code; // 'base58btc', the name in the spec

fromMultibase(input, bases: [Multibase.base32, Multibase.base58Btc]);
fromMultibase('zCn8eVZg', bases: [Multibase.base32]);
// FormatException: Multibase base58btc is not accepted
```

convertlib has every encoding of the multibase table except `proquint` and
`base256emoji`. Base-36 and Base-58 read the input as one number, so limit
the length of untrusted input, as
[Errors and untrusted input](errors-and-untrusted-input.md#limit-the-length-of-untrusted-input)
explains.

[All guides](README.md) · Next: [Password hash strings](password-hash-strings.md)
