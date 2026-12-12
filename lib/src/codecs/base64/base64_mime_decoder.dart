// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

part of 'base64.dart';

/// Returns [encoded] without the characters that are neither in the RFC 4648
/// alphabet nor padding, which MIME decoding ignores. Returns [encoded]
/// itself if it has none.
List<int> _stripMime(List<int> encoded) {
  const table = _base64DecodingMime;
  final int n = encoded.length, tlen = table.length;
  int i, x, m = 0;
  for (i = 0; i < n; i++) {
    x = encoded[i];
    if (x == _padding || (x >= 0 && x < tlen && table[x] >= 0)) {
      m++;
    }
  }
  if (m == n) {
    return encoded;
  }
  final out = Uint8List(m);
  for (i = m = 0; i < n; i++) {
    x = encoded[i];
    if (x == _padding || (x >= 0 && x < tlen && table[x] >= 0)) {
      out[m++] = x;
    }
  }
  return out;
}

/// Decodes Base-64 with the RFC 4648 alphabet, ignoring every other
/// character, as MIME does.
final class _MimeDecoder extends Base64Decoder {
  const _MimeDecoder()
      : super(alphabet: _base64DecodingMime, padding: _padding);

  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      _MimeSink(this, sink);

  @override
  @pragma('vm:prefer-inline')
  Uint8List convert(List<int> encoded) => super.convert(_stripMime(encoded));
}

/// The sink of a chunked MIME decoding, which drops the ignored characters
/// from each chunk before it splits the input into groups.
class _MimeSink extends ChunkedSink {
  _MimeSink(_MimeDecoder super.converter, super.sink)
      : super(block: 4, padding: _padding);

  @override
  @pragma('vm:prefer-inline')
  void add(Iterable<int> chunk) =>
      super.add(_stripMime(chunk is List<int> ? chunk : List<int>.of(chunk)));
}
