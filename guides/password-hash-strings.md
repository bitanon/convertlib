# Password hash strings

A stored password hash is more than the hash: it also records the
algorithm, its version, its cost parameters and the salt, so the hash can
be checked again later. The PHC string format writes all of them in one
line:

```text
$argon2id$v=19$m=65536,t=3,p=4$c2FsdHNhbHQ$AAECAwQFBgcICQoL
```

| Part                 | Field   | Holds                                     |
| -------------------- | ------- | ----------------------------------------- |
| `argon2id`           | id      | the algorithm                             |
| `v=19`               | version | the version of the algorithm, if it has one |
| `m=65536,t=3,p=4`    | params  | the cost parameters, as `name=value`       |
| `c2FsdHNhbHQ`        | salt    | the salt, in Base-64 without padding       |
| `AAECAwQFBgcICQoL`   | hash    | the hash, in Base-64 without padding       |

convertlib builds and parses these strings. It does not hash passwords:
compute the hash with a library such as `hashlib`, then store it with
convertlib.

## Build a string

`CryptData.builder` takes the fields one at a time. `saltBytes` and
`hashBytes` take raw bytes and write them in Base-64 without padding, as
the format asks:

```dart
final data = CryptData.builder('argon2id')
    .version('19')
    .param('m', 65536)
    .param('t', 3)
    .param('p', 4)
    .saltBytes(salt)
    .hashBytes(hash)
    .build();

final stored = toCrypt(data);
// '$argon2id$v=19$m=65536,t=3,p=4$c2FsdHNhbHQ$AAECAwQFBgcICQoL'
```

`salt` and `hash` take text that is already encoded, and `CryptData` can
be made directly too:

```dart
toCrypt(CryptData('scrypt',
    params: {'ln': '15', 'r': '8', 'p': '1'}, salt: 'abc', hash: 'def'));
// '$scrypt$ln=15,r=8,p=1$abc$def'
```

## Parse a string

`fromCrypt` splits a string into its fields, and the accessors read them
in the type you need:

```dart
final parsed = fromCrypt(stored);
parsed.id; // 'argon2id'
parsed.versionInt(); // 19
parsed.getIntParam('m'); // 65536
parsed.hasParam('t'); // true
parsed.saltBytes(); // the salt, decoded from Base-64
parsed.hashBytes(); // the hash, decoded from Base-64
```

To check a password, parse the stored string, hash the password again
with the same id, version, parameters and salt, and compare the two hashes
with `constantTimeEquals`, never with `==`.

## Rules the fields follow

`toCrypt` and `CryptData.validate` check each field, and `fromCrypt`
checks the string:

| Field           | Allowed                                                   |
| --------------- | --------------------------------------------------------- |
| id              | `a-z`, `0-9` and `-`, 1 to 32 characters                  |
| version         | decimal digits, no leading zero                           |
| parameter name  | `a-z`, `0-9` and `-`, 1 to 32 characters                  |
| parameter value | `a-z`, `A-Z`, `0-9`, `/`, `+`, `.` and `-`; may be empty  |
| salt, hash      | `a-z`, `A-Z`, `0-9`, `/`, `+`, `.` and `-`                |

A field that breaks a rule throws an error that names the field but not
its value, which may be a hash:

```dart
toCrypt(CryptData('Argon2'));
// ArgumentError: Invalid argument(s) (id): must be [a-z0-9-] and under 32 characters
fromCrypt('argon2id'); // FormatException: Does not start with "$"
```

## Older crypt formats

Strings in the older Modular Crypt Format, such as bcrypt's
`$2b$12$<salt and hash>`, parse too, but by the positions of the PHC
format: bcrypt's cost `12` lands in `salt`, and its 53 characters of salt
and hash in `hash`. Its Base-64 alphabet is not the standard one either,
so `saltBytes` and `hashBytes` do not apply. Read such a string with the
library that implements its algorithm.

## As a codec

`crypt` is a `const` instance of `CryptFormat`, a `Codec<CryptData,
String>`, and `Codecs.crypt` names it, for code that treats every format
the same way:

```dart
crypt.decode(stored).id; // 'argon2id'
```

[All guides](README.md) · Next: [Bytes and words](bytes-and-words.md)
