// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Vectors for multibase_test.dart and compare/multibase_test.dart.

// github.com/multiformats/multibase, multibase.csv: the prefix and name
// of each encoding, in table order, without the reserved prefixes,
// proquint and base256emoji.
const multibaseTable = [
  ("0", "base2"),
  ("7", "base8"),
  ("9", "base10"),
  ("f", "base16"),
  ("F", "base16upper"),
  ("v", "base32hex"),
  ("V", "base32hexupper"),
  ("t", "base32hexpad"),
  ("T", "base32hexpadupper"),
  ("b", "base32"),
  ("B", "base32upper"),
  ("c", "base32pad"),
  ("C", "base32padupper"),
  ("h", "base32z"),
  ("k", "base36"),
  ("K", "base36upper"),
  ("R", "base45"),
  ("z", "base58btc"),
  ("Z", "base58flickr"),
  ("m", "base64"),
  ("M", "base64pad"),
  ("u", "base64url"),
  ("U", "base64urlpad"),
];

// github.com/multiformats/multibase, tests/basic.csv: "yes mani !".
const multibaseBasic = [
  (
    "base2",
    "001111001011001010111001100100000011011010110000101101110011010010010000000100001"
  ),
  ("base8", "7362625631006654133464440102"),
  ("base10", "9573277761329450583662625"),
  ("base16", "f796573206d616e692021"),
  ("base16upper", "F796573206D616E692021"),
  ("base32", "bpfsxgidnmfxgsibb"),
  ("base32upper", "BPFSXGIDNMFXGSIBB"),
  ("base32hex", "vf5in683dc5n6i811"),
  ("base32hexupper", "VF5IN683DC5N6I811"),
  ("base32pad", "cpfsxgidnmfxgsibb"),
  ("base32padupper", "CPFSXGIDNMFXGSIBB"),
  ("base32hexpad", "tf5in683dc5n6i811"),
  ("base32hexpadupper", "TF5IN683DC5N6I811"),
  ("base32z", "hxf1zgedpcfzg1ebb"),
  ("base36", "k2lcpzo5yikidynfl"),
  ("base36upper", "K2LCPZO5YIKIDYNFL"),
  ("base58flickr", "Z7Pznk19XTTzBtx"),
  ("base58btc", "z7paNL19xttacUY"),
  ("base64", "meWVzIG1hbmkgIQ"),
  ("base64pad", "MeWVzIG1hbmkgIQ=="),
  ("base64url", "ueWVzIG1hbmkgIQ"),
  ("base64urlpad", "UeWVzIG1hbmkgIQ=="),
];

// github.com/multiformats/multibase, tests/leading_zero.csv: a zero byte, then "yes mani !".
const multibaseLeadingZero = [
  (
    "base2",
    "00000000001111001011001010111001100100000011011010110000101101110011010010010000000100001"
  ),
  ("base8", "7000745453462015530267151100204"),
  ("base10", "90573277761329450583662625"),
  ("base16", "f00796573206d616e692021"),
  ("base16upper", "F00796573206D616E692021"),
  ("base32", "bab4wk4zanvqw42jaee"),
  ("base32upper", "BAB4WK4ZANVQW42JAEE"),
  ("base32hex", "v01smasp0dlgmsq9044"),
  ("base32hexupper", "V01SMASP0DLGMSQ9044"),
  ("base32pad", "cab4wk4zanvqw42jaee======"),
  ("base32padupper", "CAB4WK4ZANVQW42JAEE======"),
  ("base32hexpad", "t01smasp0dlgmsq9044======"),
  ("base32hexpadupper", "T01SMASP0DLGMSQ9044======"),
  ("base32z", "hybhskh3ypiosh4jyrr"),
  ("base36", "k02lcpzo5yikidynfl"),
  ("base36upper", "K02LCPZO5YIKIDYNFL"),
  ("base58flickr", "Z17Pznk19XTTzBtx"),
  ("base58btc", "z17paNL19xttacUY"),
  ("base64", "mAHllcyBtYW5pICE"),
  ("base64pad", "MAHllcyBtYW5pICE="),
  ("base64url", "uAHllcyBtYW5pICE"),
  ("base64urlpad", "UAHllcyBtYW5pICE="),
];

// github.com/multiformats/multibase, tests/two_leading_zeros.csv: two zero bytes, then "yes mani !".
const multibaseTwoLeadingZeros = [
  (
    "base2",
    "0000000000000000001111001011001010111001100100000011011010110000101101110011010010010000000100001"
  ),
  ("base8", "700000171312714403326055632220041"),
  ("base10", "900573277761329450583662625"),
  ("base16", "f0000796573206d616e692021"),
  ("base16upper", "F0000796573206D616E692021"),
  ("base32", "baaahszltebwwc3tjeaqq"),
  ("base32upper", "BAAAHSZLTEBWWC3TJEAQQ"),
  ("base32hex", "v0007ipbj41mm2rj940gg"),
  ("base32hexupper", "V0007IPBJ41MM2RJ940GG"),
  ("base32pad", "caaahszltebwwc3tjeaqq===="),
  ("base32padupper", "CAAAHSZLTEBWWC3TJEAQQ===="),
  ("base32hexpad", "t0007ipbj41mm2rj940gg===="),
  ("base32hexpadupper", "T0007IPBJ41MM2RJ940GG===="),
  ("base32z", "hyyy813murbssn5ujryoo"),
  ("base36", "k002lcpzo5yikidynfl"),
  ("base36upper", "K002LCPZO5YIKIDYNFL"),
  ("base58flickr", "Z117Pznk19XTTzBtx"),
  ("base58btc", "z117paNL19xttacUY"),
  ("base64", "mAAB5ZXMgbWFuaSAh"),
  ("base64pad", "MAAB5ZXMgbWFuaSAh"),
  ("base64url", "uAAB5ZXMgbWFuaSAh"),
  ("base64urlpad", "UAAB5ZXMgbWFuaSAh"),
];

// github.com/multiformats/multibase, tests/case_insensitivity.csv: "hello world", in non-canonical mixed case.
const multibaseCaseInsensitivity = [
  ("base16", "f68656c6c6f20776F726C64"),
  ("base16upper", "F68656c6c6f20776F726C64"),
  ("base32", "bnbswy3dpeB3W64TMMQ"),
  ("base32upper", "Bnbswy3dpeB3W64TMMQ"),
  ("base32hex", "vd1imor3f41RMUSJCCG"),
  ("base32hexupper", "Vd1imor3f41RMUSJCCG"),
  ("base32pad", "cnbswy3dpeB3W64TMMQ======"),
  ("base32padupper", "Cnbswy3dpeB3W64TMMQ======"),
  ("base32hexpad", "td1imor3f41RMUSJCCG======"),
  ("base32hexpadupper", "Td1imor3f41RMUSJCCG======"),
  ("base36", "kfUvrsIvVnfRbjWaJo"),
  ("base36upper", "KfUVrSIVVnFRbJWAJo"),
];
