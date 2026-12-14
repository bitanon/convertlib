// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

import '_common.dart';

/// Typical hash strings: an Argon2 PHC string with a version and parameters,
/// and a bcrypt Modular Crypt Format string. Both run every check in
/// `CryptData.validate`, which encoding and decoding each call.
const samples = {
  'argon2id': r'$argon2id$v=19$m=65536,t=3,p=4'
      r'$c29tZXNhbHRzb21lc2FsdA$Y2RpZ2VzdGRpZ2VzdGRpZ2VzdGRpZ2VzdGRpZ2VzdA',
  'bcrypt': r'$2b$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jWMUW',
};

class ConvertlibCryptDecode extends SyncBenchmark {
  final String input;

  ConvertlibCryptDecode(String name, this.input) : super(name, input.length);

  @override
  Object? run() {
    return fromCrypt(input);
  }
}

class ConvertlibCryptEncode extends SyncBenchmark {
  final CryptData data;

  ConvertlibCryptEncode(String name, String input)
      : data = fromCrypt(input),
        super(name, input.length);

  @override
  Object? run() {
    return toCrypt(data);
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      // Size is the length of the hash string; throughput is per character.
      await measureTable<MapEntry<String, String>>(
        'Crypt',
        samples.entries.toList(),
        (entry) => '${entry.key} (${entry.value.length} chars)',
        {
          'fromCrypt': (entry) =>
              [ConvertlibCryptDecode('convertlib', entry.value)],
          'toCrypt': (entry) =>
              [ConvertlibCryptEncode('convertlib', entry.value)],
        },
        suiteHeader: 'Operation',
      );
    });
