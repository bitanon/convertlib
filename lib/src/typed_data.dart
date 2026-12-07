// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Conversions between typed data and integers. Each part lives in
// codecs/typed_data/; the 64-bit integer conversions differ by platform.

export 'codecs/typed_data/number.dart'
    if (dart.library.io) 'codecs/typed_data/number_io.dart'
    show fromNumber, readUint64, toNumber, writeUint64;
export 'codecs/typed_data/offset.dart';
export 'codecs/typed_data/uint16.dart';
export 'codecs/typed_data/uint32.dart';
export 'codecs/typed_data/uint64.dart'
    if (dart.library.js_interop) 'codecs/typed_data/uint64_js.dart';
export 'codecs/typed_data/uint8.dart';
