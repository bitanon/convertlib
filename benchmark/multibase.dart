// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:multibase/multibase.dart' as mb;

import 'package:microbench/microbench.dart';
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

Uint8List _input(Multibase base, int size) =>
    Uint8List.fromList(List.filled(_capped(base, size), 0x3f));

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

void main() async {
  print('--------- Multibase --------');
  for (var size in [1 << 20, 1 << 10, 1 << 5]) {
    for (final base in [Multibase.base58Btc, Multibase.base64UrlPad]) {
      print('---- ${base.code} encode: ${formatSize(size)} ----');
      await ConvertlibMultibaseEncode(base, size).measureDiff([
        MultibasePackageEncode(base, size),
      ]);
      print('---- ${base.code} decode: ${formatSize(size)} ----');
      await ConvertlibMultibaseDecode(base, size).measureDiff([
        MultibasePackageDecode(base, size),
      ]);
    }
    for (final base in [Multibase.base8, Multibase.base10]) {
      print('---- ${base.code} encode: ${formatSize(size)} ----');
      await ConvertlibMultibaseEncode(base, size).measureRate();
      print('---- ${base.code} decode: ${formatSize(size)} ----');
      await ConvertlibMultibaseDecode(base, size).measureRate();
    }
    print('');
  }
}
