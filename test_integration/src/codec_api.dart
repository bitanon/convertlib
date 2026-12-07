import 'dart:convert' show ChunkedConversionSink, Codec;
import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';

import 'harness.dart';

String _same(Iterable<int> x) => x.join(',');

/// Runs every [IterableCodec] entry point of [codec] on [input] and checks
/// that each decodes back to [input]. With [chunked], also feeds the input
/// through `startChunkedConversion` and a stream, for converters that
/// support chunked conversion.
Future<void> codecApi(
  String label,
  IterableCodec codec,
  List<int> input, {
  bool chunked = false,
}) async {
  final encoded = run(label, () => codec.encode(input).toList());
  if (encoded == null) return;
  final expected = _same(input);
  final paths = <String, bool>{
    'decode': _same(codec.decode(encoded)) == expected,
    'encoder/decoder':
        _same(codec.decoder.convert(codec.encoder.convert(input))) == expected,
    'fuse': _same(codec.fuse(codec.inverted).encode(input)) == expected,
  };
  if (input.every((b) => b >= 0 && b < 256)) {
    final buffer = Uint8List.fromList(input).buffer;
    final back = Uint8List.fromList(codec.encodeBuffer(buffer).toList());
    paths['encodeBuffer/decodeBuffer'] =
        _same(codec.decodeBuffer(back.buffer)) == expected;
  }
  if (chunked) {
    await runAsync('$label chunked', () async {
      final out = <int>[];
      final sink = codec.encoder.startChunkedConversion(
        ChunkedConversionSink<Iterable<int>>.withCallback(
          (chunks) => chunks.forEach(out.addAll),
        ),
      );
      for (int i = 0; i < input.length; i += 13) {
        final end = i + 13 < input.length ? i + 13 : input.length;
        sink.add(input.sublist(i, end));
      }
      sink.close();
      final third = input.length ~/ 3;
      final streamed = await Stream<Iterable<int>>.fromIterable(
        [input.sublist(0, third), input.sublist(third)],
      ).transform(codec.encoder).expand((x) => x).toList();
      paths['chunked'] = _same(out) == _same(encoded);
      paths['stream'] = _same(streamed) == _same(encoded);
      return out.length;
    });
  }
  if (paths.containsValue(false)) check('$label paths', paths, 'all true');
}

/// Checks the `to<X>`/`from<X>`/`tryFrom<X>` functions of one encoding:
/// [to] of [data] decodes back with [from] and [tryFrom], [toBytes] gives the
/// same text as bytes, and [tryFrom] returns null for [invalid].
void functionsApi(
  String label, {
  required String Function(List<int> input) to,
  required List<int> Function(String input) from,
  required List<int>? Function(String input) tryFrom,
  List<int> Function(List<int> input)? toBytes,
  String? invalid,
  List<int>? input,
}) {
  final bytes = input ?? data;
  final text = run(label, () => to(bytes));
  if (text == null) return;
  final ok = [
    _same(from(text)) == _same(bytes),
    _same(tryFrom(text) ?? const []) == _same(bytes),
    toBytes == null || String.fromCharCodes(toBytes(bytes)) == text,
    invalid == null || tryFrom(invalid) == null,
  ];
  if (ok.contains(false)) check('$label functions', ok, 'all true');
}

/// [codecApi] for a `Codec<String, String>`.
void stringCodecApi(String label, Codec<String, String> codec, String input) {
  final encoded = run(label, () => codec.encode(input));
  if (encoded == null) return;
  final ok = [
    codec.decode(encoded) == input,
    codec.decoder.convert(codec.encoder.convert(input)) == input,
    codec.fuse(codec.inverted).encode(input) == input,
  ];
  if (ok.contains(false)) check('$label paths', ok, 'all true');
}
