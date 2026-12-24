import 'src/base_n.dart';
import 'src/codecs.dart';
import 'src/crypt.dart';
import 'src/extending.dart';
import 'src/harness.dart';
import 'src/identifiers.dart';
import 'src/pem.dart';
import 'src/scenarios.dart';
import 'src/text.dart';
import 'src/typed_data.dart';

// Integration test: a plain Dart application that depends on convertlib like
// a user's project does, and runs every public feature of
// package:convertlib/convertlib.dart. It proves the package resolves,
// compiles and works; it does not prove the codecs correct (the unit tests in
// ../test do). The run throws at the end if any call threw or a round trip
// did not return its input.
//
//   dart pub get && dart run main.dart

Future<void> main() async {
  final watch = Stopwatch()..start();

  // features, in README order
  await baseN();
  await textCodecs();
  bigIntApi();
  bech32Api();
  multibaseApi();
  cryptApi();
  pemApi();
  codecsApi();
  typedDataApi();

  // how applications combine and extend them
  await scenarios();
  await extending();

  print('');
  print('$checkCount checks in ${watch.elapsedMilliseconds} ms');
  if (failures.isNotEmpty) {
    throw StateError('${failures.length} checks failed: $failures');
  }
  print('All checks passed.');
}
