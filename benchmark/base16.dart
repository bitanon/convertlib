// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:base_codecs/base_codecs.dart' as bc;
import 'package:convert/convert.dart' as cvt;
import 'package:convertlib/convertlib.dart';
import 'package:hex/hex.dart' as hexpkg;

import 'package:microbench/microbench.dart';

import '_common.dart';

class ConvertlibHexEncode extends SyncBenchmark {
  final Uint8List input;

  ConvertlibHexEncode(int size)
      : input = randomBytes(size),
        super('convertlib', size);

  @override
  Object? run() {
    return toHex(input);
  }
}

class BaseCodecsHexEncode extends SyncBenchmark {
  final Uint8List input;

  BaseCodecsHexEncode(int size)
      : input = randomBytes(size),
        super('base_codecs', size);

  @override
  Object? run() {
    return bc.base16Encode(input);
  }
}

class ConvertlibHexDecode extends SyncBenchmark {
  final Uint8List input;
  String encodedLower = '';
  String encodedUpper = '';

  ConvertlibHexDecode(int size)
      : input = randomBytes(size),
        super('convertlib', size);

  @override
  void setup() {
    encodedLower = toHex(input);
    encodedUpper = toHex(input, upper: true);
  }

  @override
  Object? run() {
    return [
      fromHex(encodedLower),
      fromHex(encodedUpper),
    ];
  }
}

class BaseCodecsHexDecode extends SyncBenchmark {
  final Uint8List input;
  String encodedLower = '';
  String encodedUpper = '';

  BaseCodecsHexDecode(int size)
      : input = randomBytes(size),
        super('base_codecs', size);

  @override
  void setup() {
    encodedLower = toHex(input);
    encodedUpper = toHex(input, upper: true);
  }

  @override
  Object? run() {
    return [
      bc.base16Decode(encodedLower),
      bc.base16Decode(encodedUpper),
    ];
  }
}

class ConvertHexEncode extends SyncBenchmark {
  final Uint8List input;

  ConvertHexEncode(int size)
      : input = randomBytes(size),
        super('convert', size);

  @override
  Object? run() {
    return cvt.hex.encode(input);
  }
}

class ConvertHexDecode extends SyncBenchmark {
  final Uint8List input;
  String encodedLower = '';
  String encodedUpper = '';

  ConvertHexDecode(int size)
      : input = randomBytes(size),
        super('convert', size);

  @override
  void setup() {
    encodedLower = toHex(input);
    encodedUpper = toHex(input, upper: true);
  }

  @override
  Object? run() {
    return [
      cvt.hex.decode(encodedLower),
      cvt.hex.decode(encodedUpper),
    ];
  }
}

class HexPackageHexEncode extends SyncBenchmark {
  final Uint8List input;

  HexPackageHexEncode(int size)
      : input = randomBytes(size),
        super('hex', size);

  @override
  Object? run() {
    return hexpkg.HEX.encode(input);
  }
}

class HexPackageHexDecode extends SyncBenchmark {
  final Uint8List input;
  String encodedLower = '';
  String encodedUpper = '';

  HexPackageHexDecode(int size)
      : input = randomBytes(size),
        super('hex', size);

  @override
  void setup() {
    encodedLower = toHex(input);
    encodedUpper = toHex(input, upper: true);
  }

  @override
  Object? run() {
    return [
      hexpkg.HEX.decode(encodedLower),
      hexpkg.HEX.decode(encodedUpper),
    ];
  }
}

void main(List<String> args) => runMain(args, () async {
      await measureSizes(
          'Base-16',
          {
            'encode': (size) => [
                  ConvertlibHexEncode(size),
                  BaseCodecsHexEncode(size),
                  ConvertHexEncode(size),
                  HexPackageHexEncode(size),
                ],
            'decode': (size) => [
                  ConvertlibHexDecode(size),
                  BaseCodecsHexDecode(size),
                  ConvertHexDecode(size),
                  HexPackageHexDecode(size),
                ],
          },
          groupHeader: 'Operation');
    });
