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
