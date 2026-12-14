// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:base_codecs/base_codecs.dart' as bc;
import 'package:convert/convert.dart' as cvt;
import 'package:convertlib/convertlib.dart' as my;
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
    return my.toHex(input);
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
  String encoded = '';

  ConvertlibHexDecode(int size)
      : input = randomBytes(size),
        super('convertlib', size);

  @override
  void setup() {
    encoded = my.toHex(input);
  }

  @override
  Object? run() {
    return my.fromHex(encoded);
  }
}

class BaseCodecsHexDecode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  BaseCodecsHexDecode(int size)
      : input = randomBytes(size),
        super('base_codecs', size);

  @override
  void setup() {
    encoded = my.toHex(input);
  }

  @override
  Object? run() {
    return bc.base16Decode(encoded);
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
  String encoded = '';

  ConvertHexDecode(int size)
      : input = randomBytes(size),
        super('convert', size);

  @override
  void setup() {
    encoded = my.toHex(input);
  }

  @override
  Object? run() {
    return cvt.hex.decode(encoded);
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
  String encoded = '';

  HexPackageHexDecode(int size)
      : input = randomBytes(size),
        super('hex', size);

  @override
  void setup() {
    encoded = my.toHex(input);
  }

  @override
  Object? run() {
    return hexpkg.HEX.decode(encoded);
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes(
          'Base-16',
          {
            'encode': (size) => [
                  ConvertlibHexEncode(size),
                  ConvertHexEncode(size),
                  BaseCodecsHexEncode(size),
                  HexPackageHexEncode(size),
                ],
            'decode': (size) => [
                  ConvertlibHexDecode(size),
                  ConvertHexDecode(size),
                  BaseCodecsHexDecode(size),
                  HexPackageHexDecode(size),
                ],
          },
          suiteHeader: 'Operation');
    });
