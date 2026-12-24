// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';
import 'package:unorm_dart/unorm_dart.dart' as unorm;

import '_common.dart';

/// Vietnamese has many letters with two marks, and Korean syllables have two
/// or three parts.
const _vietnamese = 'Ti\u1EBFng Vi\u1EC7t c\u00F3 s\u00E1u thanh. ';
const _korean = '\uD55C\uAD6D\uC5B4\uB97C \uACF5\uBD80\uD569\uB2C8\uB2E4. ';

/// [size] UTF-16 units of [sample], over and over. With [apart], each letter
/// is followed by its marks, and each syllable is in parts.
String _text(String sample, int size, bool apart) {
  final unit = apart ? unorm.nfd(sample) : sample;
  return (unit * (size ~/ unit.length + 1)).substring(0, size);
}

class ConvertlibNfc extends SyncBenchmark {
  final String input;

  ConvertlibNfc(int size, {bool korean = false, bool apart = false})
      : input = _text(korean ? _korean : _vietnamese, size, apart),
        super('convertlib', size);

  @override
  Object? run() {
    return toNfc(input);
  }
}

class UnormNfc extends SyncBenchmark {
  final String input;

  UnormNfc(int size, {bool korean = false, bool apart = false})
      : input = _text(korean ? _korean : _vietnamese, size, apart),
        super('unorm_dart', size);

  @override
  Object? run() {
    return unorm.nfc(input);
  }
}

/// A suite per kind of text, with its rows for a text of `size` UTF-16 units.
final suites = <String, List<Benchmark> Function(int size)>{
  'Vietnamese, in NFC': (size) => [
        ConvertlibNfc(size),
        UnormNfc(size),
      ],
  'Vietnamese, marks apart': (size) => [
        ConvertlibNfc(size, apart: true),
        UnormNfc(size, apart: true),
      ],
  'Korean, in NFC': (size) => [
        ConvertlibNfc(size, korean: true),
        UnormNfc(size, korean: true),
      ],
  'Korean, in parts': (size) => [
        ConvertlibNfc(size, korean: true, apart: true),
        UnormNfc(size, korean: true, apart: true),
      ],
};

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes('Normalization', suites, suiteHeader: 'Text');
    });
