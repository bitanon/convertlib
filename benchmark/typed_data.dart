// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:microbench/microbench.dart';

import '../test/utils.dart';
import '_common.dart' show measureSizes;

/// The kinds of input a caller passes, each holding the bytes of
/// [randomBytes].
enum Input {
  /// A growable `List<int>`, as `List.of` or a list literal makes.
  list('List<int>'),

  /// A fixed-length `List<int>`.
  fixed('fixed List<int>'),

  /// The `codeUnits` of a `String`.
  codeUnits('codeUnits'),

  /// A whole `Uint8List`.
  bytes('Uint8List'),

  /// A `Uint8List` view at byte offset 1, so not word-aligned.
  view('Uint8List view'),

  /// An `Int8List` over the same bytes.
  int8('Int8List'),

  /// A `Uint16List` with one element per byte, so twice the memory.
  uint16('Uint16List'),

  /// A lazy `Iterable<int>`, as `map` makes.
  iterable('Iterable<int>');

  const Input(this.label);

  /// The name in the table.
  final String label;

  /// [size] elements of this kind.
  Iterable<int> make(int size) {
    switch (this) {
      case list:
        return randomNumbers(size);
      case fixed:
        return randomNumbers(size, growable: false);
      case codeUnits:
        return randomCodePoints(size);
      case Input.bytes:
        return randomBytes(size);
      case view:
        return Uint8List.sublistView(
          Uint8List(size + 1)..setAll(1, randomBytes(size)),
          1,
        );
      case int8:
        return Int8List.view(randomBytes(size).buffer);
      case uint16:
        return Uint16List.fromList(randomNumbers(size));
      case iterable:
        return randomBytes(size).map((b) => b);
    }
  }
}

class ConvertlibToUint8List extends SyncBenchmark {
  final Iterable<int> input;

  ConvertlibToUint8List(Input kind, int size)
      : input = kind.make(size),
        super('convertlib', size);

  @override
  Object? run() => toUint8List(input);
}

/// `Uint8List.fromList`, after `toList()` for an input that is not a list,
/// as a caller would write it.
class FromListToUint8List extends SyncBenchmark {
  final Iterable<int> input;

  FromListToUint8List(Input kind, int size)
      : input = kind.make(size),
        super('Uint8List.fromList', size);

  @override
  Object? run() {
    final data = input;
    return Uint8List.fromList(data is List<int> ? data : data.toList());
  }
}

class ConvertlibAsUint8List extends SyncBenchmark {
  final Iterable<int> input;

  ConvertlibAsUint8List(Input kind, int size)
      : input = kind.make(size),
        super('convertlib', size);

  @override
  Object? run() => asUint8List(input);
}

/// The idiom [asUint8List] replaces:
/// `x is Uint8List ? x : Uint8List.fromList(x)`.
class IdiomAsUint8List extends SyncBenchmark {
  final Iterable<int> input;

  IdiomAsUint8List(Input kind, int size)
      : input = kind.make(size),
        super('is Uint8List ? : fromList', size);

  @override
  Object? run() {
    final data = input;
    if (data is Uint8List) return data;
    return Uint8List.fromList(data is List<int> ? data : data.toList());
  }
}

/// Little-endian words of any input, always in a new list.
class ConvertlibLittleEndianWords extends SyncBenchmark {
  final Iterable<int> input;

  ConvertlibLittleEndianWords(Input kind, int size)
      : input = kind.make(size),
        super('convertlib', size);

  @override
  Object? run() => toUint32List(input);
}

/// The same without convertlib: copy with `Uint8List.fromList` (after
/// `toList()` for an input that is not a list), then view the copy as
/// words.
class FromListLittleEndianWords extends SyncBenchmark {
  final Iterable<int> input;

  FromListLittleEndianWords(Input kind, int size)
      : input = kind.make(size),
        super('Uint8List.fromList', size);

  @override
  Object? run() {
    final data = input;
    final bytes = Uint8List.fromList(data is List<int> ? data : data.toList());
    return Uint32List.view(bytes.buffer, 0, bytes.length >>> 2);
  }
}

class ConvertlibBigEndianWords extends SyncBenchmark {
  final Iterable<int> input;

  ConvertlibBigEndianWords(Input kind, int size)
      : input = kind.make(size),
        super('convertlib', size);

  @override
  Object? run() => toUint32List(input, msbFirst: true);
}

class ByteDataBigEndianWords extends SyncBenchmark {
  final Iterable<int> input;

  ByteDataBigEndianWords(Input kind, int size)
      : input = kind.make(size),
        super('Uint8List.fromList', size);

  @override
  Object? run() {
    final data = input;
    final bytes = Uint8List.fromList(data is List<int> ? data : data.toList());
    final bd = ByteData.sublistView(bytes);
    final words = Uint32List(input.length >>> 2);
    for (int i = 0; i < words.length; ++i) {
      words[i] = bd.getUint32(i << 2, Endian.big);
    }
    return words;
  }
}

class ConvertlibReadUint32 extends SyncBenchmark {
  final Uint8List input;

  ConvertlibReadUint32(int size)
      : input = randomBytes(size),
        super('convertlib', size);

  @override
  Object? run() {
    int sum = 0;
    for (int i = 0; i + 4 <= input.length; i += 4) {
      sum ^= readUint32(input, i, msbFirst: true);
    }
    return sum;
  }
}

class ByteDataReadUint32 extends SyncBenchmark {
  final Uint8List input;

  ByteDataReadUint32(int size)
      : input = randomBytes(size),
        super('ByteData', size);

  @override
  Object? run() {
    final data = ByteData.sublistView(input);
    int sum = 0;
    for (int i = 0; i + 4 <= input.length; i += 4) {
      sum ^= data.getUint32(i, Endian.big);
    }
    return sum;
  }
}

/// The input kinds of the word groups: an aligned view, an unaligned copy,
/// and a loop.
const wordInputs = [Input.bytes, Input.view, Input.list];

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes(
        'Typed data',
        {
          for (final kind in Input.values)
            'toUint8List(${kind.label})': (size) => [
                  ConvertlibToUint8List(kind, size),
                  FromListToUint8List(kind, size),
                ],
          for (final kind in Input.values)
            'asUint8List(${kind.label})': (size) => [
                  ConvertlibAsUint8List(kind, size),
                  IdiomAsUint8List(kind, size),
                ],
          for (final kind in Input.values)
            'toUint32List(${kind.label}), little-endian': (size) => [
                  ConvertlibLittleEndianWords(kind, size),
                  FromListLittleEndianWords(kind, size),
                ],
          for (final kind in Input.values)
            'toUint32List(${kind.label}), big-endian': (size) => [
                  ConvertlibBigEndianWords(kind, size),
                  ByteDataBigEndianWords(kind, size),
                ],
          'readUint32 (big-endian)': (size) => [
                ConvertlibReadUint32(size),
                ByteDataReadUint32(size),
              ],
        },
        suiteHeader: 'Operation',
      );
    });
