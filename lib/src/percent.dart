// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'codecs/percent.dart';

@pragma('vm:prefer-inline')
PercentCodec _codecFromParameters({
  bool component = false,
  bool form = false,
}) =>
    form
        ? PercentCodec.form
        : (component ? PercentCodec.component : PercentCodec.standard);

/// Converts 8-bit integer sequence to a percent-encoded string
/// ([RFC 3986][rfc3986]).
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers. Pass `utf8.encode(text)` to
///   encode a string.
/// - If [component] is true, `!'()*` are kept too, as `Uri.encodeComponent`
///   does ([PercentCodec.component]).
/// - If [form] is true, a space is written as `+`, as HTML forms and
///   `Uri.encodeQueryComponent` do ([PercentCodec.form]). It overrides
///   [component].
/// - [codec] overrides [component] and [form] when given. Default:
///   [PercentCodec.standard], which keeps only the RFC 3986 unreserved
///   characters `A-Z`, `a-z`, `0-9` and `-._~`.
///
/// [rfc3986]: https://www.rfc-editor.org/rfc/rfc3986#section-2.1
///
/// {@category Byte encodings}
String toPercent(
  List<int> input, {
  bool component = false,
  bool form = false,
  PercentCodec? codec,
}) =>
    String.fromCharCodes(
        toPercentBytes(input, component: component, form: form, codec: codec));

/// Converts 8-bit integer sequence to a percent-encoded string and returns
/// its ASCII bytes.
///
/// This is the same as [toPercent] but returns the encoded characters as a
/// [Uint8List] of ASCII codes, skipping the intermediate [String].
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers.
/// - If [component] is true, `!'()*` are kept too ([PercentCodec.component]).
/// - If [form] is true, a space is written as `+` ([PercentCodec.form]). It
///   overrides [component].
/// - [codec] overrides [component] and [form] when given. Default:
///   [PercentCodec.standard].
///
/// {@category Byte encodings}
Uint8List toPercentBytes(
  List<int> input, {
  bool component = false,
  bool form = false,
  PercentCodec? codec,
}) {
  codec ??= _codecFromParameters(component: component, form: form);
  return codec.encoder.convert(input);
}

/// Converts a percent-encoded string ([RFC 3986][rfc3986]) to 8-bit integer
/// sequence.
///
/// Parameters:
/// - [input] is the percent-encoded string. The hexadecimal digits may be in
///   either case, and any other ASCII character is kept as it is. Pass the
///   result to `utf8.decode` to decode a string.
/// - If [form] is true, a `+` is read as a space ([PercentCodec.form]).
///   Otherwise it is kept as it is ([PercentCodec.standard]).
/// - [codec] overrides [form] when given.
///
/// Throws:
/// - [FormatException] if the [input] has a character outside ASCII, or a
///   `%` that is not followed by two hexadecimal digits.
///
/// [rfc3986]: https://www.rfc-editor.org/rfc/rfc3986#section-2.1
///
/// {@category Byte encodings}
Uint8List fromPercent(
  String input, {
  bool form = false,
  PercentCodec? codec,
}) {
  codec ??= _codecFromParameters(form: form);
  return codec.decoder.decode(input);
}

/// Converts a percent-encoded string to 8-bit integer sequence, returning
/// `null` instead of throwing when the [input] is not valid.
///
/// This is the non-throwing counterpart of [fromPercent]. See [fromPercent]
/// for the meaning of [form] and [codec].
///
/// {@category Byte encodings}
Uint8List? tryFromPercent(
  String input, {
  bool form = false,
  PercentCodec? codec,
}) {
  try {
    return fromPercent(input, form: form, codec: codec);
  } on FormatException {
    return null;
  }
}
