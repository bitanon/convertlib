# convertlib guides

New to convertlib? Read the first three guides in order. After that, pick
the how-to for the task in front of you, and the advanced guides when you
build on convertlib or tune it. The contributor guides are for working on
convertlib itself, and the vocabulary explains the words every guide uses.

| Section     | Guide                                                       | What you will learn                                                                     |
| ----------- | ----------------------------------------------------------- | --------------------------------------------------------------------------------------- |
| Get started | [Getting started](getting-started.md)                       | Install, encode and decode with the functions, and when a `Codecs` value serves better. |
| Get started | [Text and character encodings](text-and-charsets.md)        | Why text is not bytes, UTF-8 and the others, byte order, and malformed text.            |
| Get started | [Choosing a codec](choosing-a-codec.md)                     | Which format and variant fits a URL, an email, a QR code or a person.                   |
| How-to      | [Errors and untrusted input](errors-and-untrusted-input.md) | What decoders accept and reject, `tryFrom`, input limits and secrets.                   |
| How-to      | [Streaming and large inputs](streaming.md)                  | Convert files and sockets chunk by chunk, and the codecs that cannot.                   |
| How-to      | [Codecs at run time](codecs-at-run-time.md)                 | Find a codec by name, read its direction from its type, and write code for any codec.   |
| How-to      | [Addresses and identifiers](addresses-and-identifiers.md)   | Bech32, Bech32m, Bitcoin SegWit addresses, Nostr keys and multibase.                    |
| How-to      | [Password hash strings](password-hash-strings.md)           | Build and parse PHC strings such as `$argon2id$v=19$...`, and their rules.              |
| How-to      | [Bytes and words](bytes-and-words.md)                       | Byte lists, words, numbers at an offset, MAC comparisons and `ByteCollector`.            |
| Advanced    | [Building a codec](custom-codecs.md)                        | Make a codec of your own from the alphabet, radix and bit converters.                   |
| Advanced    | [Performance and memory](performance-and-memory.md)         | What each call costs in time, app size and memory, and how to measure your case.        |
| Contributor | [Architecture](architecture.md)                             | The three layers, the converter classes, and how a call reaches a converter.            |
| Contributor | [Contributing](contributing.md)                             | Set up, the checks every change passes, and adding a codec end to end.                  |
| Contributor | [Testing](testing.md)                                       | Where tests live, the groups of a codec test, outside references, and every platform.   |
| Contributor | [Benchmarking](benchmarking.md)                             | Measure a change, add a benchmark, and how `BENCHMARK.md` is made.                      |
| Reference   | [Vocabulary](vocabulary.md)                                 | The words the guides and the API use, from alphabet to word size.                       |

The [README](../README.md) lists every codec and variant, and the
[API reference](https://pub.dev/documentation/convertlib/latest/) documents
every symbol, grouped in the same topics as these guides.
