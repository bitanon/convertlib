// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Not exported: `CryptData.validate` throws the problem found here as an
// `ArgumentError`, and `CryptDecoder` throws it as a `FormatException`.

import 'crypt_data.dart';

// Character checks for [cryptDataError]. They scan code units directly, so
// validation allocates nothing and keeps nothing alive between calls.

// Matches `^[a-z0-9-]{1,32}$`: the id and parameter names.
bool _isSymbol(String s) {
  int i, c, n = s.length;
  if (n < 1 || n > 32) return false;
  for (i = 0; i < n; i++) {
    c = s.codeUnitAt(i);
    if (!((c >= 0x61 && c <= 0x7a) || (c >= 0x30 && c <= 0x39) || c == 0x2d)) {
      return false;
    }
  }
  return true;
}

// Matches `^(0|[1-9][0-9]*)$`: decimal digits without a leading zero.
bool _isVersion(String s) {
  int i, c, n = s.length;
  if (n < 1 || (n > 1 && s.codeUnitAt(0) == 0x30)) return false;
  for (i = 0; i < n; i++) {
    c = s.codeUnitAt(i);
    if (c < 0x30 || c > 0x39) return false;
  }
  return true;
}

// Matches `^[a-zA-Z0-9/+.-]+$`, or `*` instead of `+` when [allowEmpty].
bool _isValue(String s, bool allowEmpty) {
  int i, c, n = s.length;
  if (n == 0) return allowEmpty;
  for (i = 0; i < n; i++) {
    c = s.codeUnitAt(i);
    if (!((c >= 0x61 && c <= 0x7a) || // a-z
        (c >= 0x41 && c <= 0x5a) || // A-Z
        (c >= 0x2d && c <= 0x39) || // - . / 0-9
        c == 0x2b)) // +
    {
      return false;
    }
  }
  return true;
}

/// The first invalid field of [data], or null when every field is valid.
({String name, String value, String message})? cryptDataError(
  CryptData data,
) {
  // Character sets follow the PHC string format specification, but the salt
  // and hash stay permissive to accept Modular Crypt Format strings such as
  // bcrypt (whose base64 alphabet uses '.').
  // https://github.com/C2SP/C2SP/blob/main/phc-strings.md
  final id = data.id;
  final version = data.version;
  final params = data.params;
  final salt = data.salt;
  final hash = data.hash;

  // id
  if (!_isSymbol(id)) {
    return (
      name: 'id',
      value: id,
      message: 'must be [a-z0-9-] and under 32 characters',
    );
  }

  // version (optional)
  if (version != null && !_isVersion(version)) {
    return (
      name: 'version',
      value: version,
      message: 'must be decimal digits without leading zeros',
    );
  }

  // params (optional)
  if (params != null) {
    for (final e in params.entries) {
      final k = e.key;
      final v = e.value;
      if (!_isSymbol(k)) {
        return (
          name: 'params.key',
          value: k,
          message: 'must be [a-z0-9-] and under 32 chars',
        );
      }
      if (k == 'v') {
        return (
          name: 'params.key',
          value: k,
          message: 'reserved; use version field instead',
        );
      }
      if (!_isValue(v, true)) {
        return (
          name: 'params[$k]',
          value: v,
          message: 'value has invalid characters',
        );
      }
    }
  }

  // salt (optional)
  if (salt != null && !_isValue(salt, false)) {
    return (
      name: 'salt',
      value: salt,
      message: 'must be characters in [a-zA-Z0-9/+.-]',
    );
  }

  // hash (optional)
  if (hash != null && !_isValue(hash, false)) {
    return (
      name: 'hash',
      value: hash,
      message: 'must be characters in [a-zA-Z0-9/+.-]',
    );
  }

  return null;
}
