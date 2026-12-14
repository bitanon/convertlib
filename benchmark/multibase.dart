// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:multibase/multibase.dart' as mb;

import 'package:microbench/microbench.dart';

import '_common.dart';
import 'base58.dart' show base58MaxSize;

// The `multibase` package supports base16, base32, base58btc and base64, but
// encodes base16, base32 and base64 (without padding) as one big number, not
// in RFC 4648 bit groups, so its output differs from the multibase test
// vectors whenever there are leading zero bytes. Only its base58btc and
// base64urlpad match them, so only those are compared.
//
// Base8 and base10 are the two encodings only multibase has, so convertlib
// runs alone. Base58btc and base10 are quadratic in the input size, so their
// payload has the cap of Base-58.

int _capped(Multibase base, int size) =>
    (base == Multibase.base10 || base == Multibase.base58Btc) &&
            size > base58MaxSize
        ? base58MaxSize
        : size;

Uint8List _input(Multibase base, int size) => randomBytes(_capped(base, size));

class ConvertlibMultibaseEncode extends SyncBenchmark {
  final Multibase base;
  final Uint8List input;

  ConvertlibMultibaseEncode(this.base, int size)
      : input = _input(base, size),
        super('convertlib', _capped(base, size));

  @override
  Object? run() {
    return toMultibase(input, base);
  }
}

class ConvertlibMultibaseDecode extends SyncBenchmark {
  final Multibase base;
  final Uint8List input;
  String encoded = '';

  ConvertlibMultibaseDecode(this.base, int size)
      : input = _input(base, size),
        super('convertlib', _capped(base, size));

  @override
  void setup() {
    encoded = toMultibase(input, base);
  }

  @override
  Object? run() {
    return fromMultibase(encoded);
  }
}

// The `multibase` encoding that matches each compared convertlib one.
mb.Multibase _peer(Multibase base) {
  switch (base) {
    case Multibase.base58Btc:
      return mb.Multibase.base58btc;
    case Multibase.base64UrlPad:
      return mb.Multibase.base64urlpad;
    default:
      throw ArgumentError.value(base, 'base', 'not compared');
  }
}

class MultibasePackageEncode extends SyncBenchmark {
  final mb.Multibase base;
  final Uint8List input;

  MultibasePackageEncode(Multibase base, int size)
      : base = _peer(base),
        input = _input(base, size),
        super('multibase', _capped(base, size));

  @override
  Object? run() {
    return mb.multibaseEncode(base, input);
  }
}

class MultibasePackageDecode extends SyncBenchmark {
  final Multibase ours;
  final Uint8List input;
  String encoded = '';

  MultibasePackageDecode(this.ours, int size)
      : input = _input(ours, size),
        super('multibase', _capped(ours, size));

  @override
  void setup() {
    encoded = toMultibase(input, ours);
  }

  @override
  Object? run() {
    return mb.multibaseDecode(encoded);
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      // base8 and base10 have no peer in package:multibase.
      await measureSizes(
          'Multibase',
          {
            'z encode': (size) => [
                  ConvertlibMultibaseEncode(Multibase.base58Btc, size),
                  MultibasePackageEncode(Multibase.base58Btc, size),
                ],
            'z decode': (size) => [
                  ConvertlibMultibaseDecode(Multibase.base58Btc, size),
                  MultibasePackageDecode(Multibase.base58Btc, size),
                ],
            'U encode': (size) => [
                  ConvertlibMultibaseEncode(Multibase.base64UrlPad, size),
                  MultibasePackageEncode(Multibase.base64UrlPad, size),
                ],
            'U decode': (size) => [
                  ConvertlibMultibaseDecode(Multibase.base64UrlPad, size),
                  MultibasePackageDecode(Multibase.base64UrlPad, size),
                ],
            '7 encode': (size) => [
                  ConvertlibMultibaseEncode(Multibase.base8, size),
                ],
            '7 decode': (size) => [
                  ConvertlibMultibaseDecode(Multibase.base8, size),
                ],
            '9 encode': (size) => [
                  ConvertlibMultibaseEncode(Multibase.base10, size),
                ],
            '9 decode': (size) => [
                  ConvertlibMultibaseDecode(Multibase.base10, size),
                ],
          },
          suiteHeader: 'Operation');
    });
