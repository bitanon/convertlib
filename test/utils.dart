// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Helpers shared by the tests: random inputs and the input-type check.

import 'dart:math';
import 'dart:typed_data';

import 'package:test/test.dart';

Random _generator() {
  try {
    return Random.secure();
  } catch (err) {
    return Random(DateTime.now().millisecondsSinceEpoch);
  }
}

/// A list of [length] random numbers in `start..stop`. A plain `List<int>`,
/// so it can hold values a `Uint8List` would clip.
List<int> randomNumbers(
  int length, {
  int start = 0,
  int stop = 0xFFFFFFFF,
  bool growable = true,
}) {
  var random = _generator();
  return List<int>.generate(
    length,
    (_) => random.nextInt(stop - start + 1) + start,
    growable: growable,
  );
}

/// [length] random bytes.
Uint8List randomBytes(int length) {
  var random = _generator();
  var data = Uint8List(length);
  for (int i = 0; i < data.length; i++) {
    data[i] = random.nextInt(256);
  }
  return data;
}

/// [length] random valid Unicode code points, spanning the full range up to
/// U+10FFFF, surrogates excluded.
List<int> randomCodePoints(int length) {
  var random = _generator();
  return List<int>.generate(length, (_) {
    for (;;) {
      var c = random.nextInt(0x110000);
      if (c < 0xD800 || c > 0xDFFF) return c;
    }
  });
}

/// The same [bytes] in every list type a converter can get: a `Uint8List`,
/// views into a larger buffer at offsets 1 to 7, a growable `List<int>`, a
/// fixed-length one and an unmodifiable one. Keyed by a name for the
/// failure message.
Map<String, List<int>> inputTypes(List<int> bytes) {
  return {
    'Uint8List': Uint8List.fromList(bytes),
    for (int offset = 1; offset < 8; offset++)
      'view at offset $offset': Uint8List.view(
          (Uint8List(bytes.length + 16)..setAll(offset, bytes)).buffer,
          offset,
          bytes.length),
    'List<int>': List<int>.of(bytes),
    'fixed-length List<int>': List<int>.of(bytes, growable: false),
    'unmodifiable List<int>': List<int>.unmodifiable(bytes),
  };
}

/// Checks that [convert] gives the same result for every list type of the
/// same bytes (see [inputTypes]), for random inputs of every length up to
/// [maxLength], made by [make] (random bytes by default).
void expectInputTypesAgree(
  Object? Function(List<int> input) convert, {
  int maxLength = 40,
  List<int> Function(int length)? make,
}) {
  for (int n = 0; n <= maxLength; n++) {
    final bytes = (make ?? randomBytes)(n);
    final expected = convert(Uint8List.fromList(bytes));
    inputTypes(bytes).forEach((type, input) {
      expect(convert(input), expected, reason: '$type of length $n: $bytes');
    });
  }
}

/// Matches a call that throws a [T] whose `toString()` matches [message], a
/// [String] or a [Matcher]. Check the message, not only the type: another
/// check that throws the same type would pass a type-only test.
Matcher throwsWith<T>(Object message) =>
    throwsA(isA<T>().having((e) => '$e', 'toString()', message));

/// Checks that neither the message nor invalidValue carries the input.
Matcher throwsRedactedArgument(String name, String message) =>
    throwsA(isA<ArgumentError>()
        .having((e) => e.invalidValue, 'invalidValue', isNull)
        .having((e) => '$e', 'toString()',
            'Invalid argument(s) ($name): $message'));

/// Regroups [words] of [source] bits into words of [target] bits, most
/// significant bit first, the last padded with zero bits. Written with bit
/// strings, apart from the code under test.
List<int> regroupBits(List<int> words, int source, int target) {
  final bits = words.map((w) => w.toRadixString(2).padLeft(source, '0')).join();
  final n = (bits.length + target - 1) ~/ target * target;
  final padded = bits.padRight(n, '0');
  return [
    for (int i = 0; i < n; i += target)
      int.parse(padded.substring(i, i + target), radix: 2),
  ];
}

/// The widest source width a bit converter takes with [target]: the bit
/// accumulator holds `source + target - 1` bits, which must fit in 64 bits
/// on the VM and 32 on the web, where bitwise operations are 32-bit.
int widestSource(int target) => (identical(0, 0.0) ? 32 : 64) + 1 - target;

/// Words of [bits] bits that set each end of the word: the top bit, the
/// bottom bit, both, all, and none.
List<int> edgeWords(int bits) {
  final top = 1 << (bits - 1);
  return [top, 1, top + 1, top + (top - 1), 0];
}
