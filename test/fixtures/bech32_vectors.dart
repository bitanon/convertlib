// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Vectors for bech32_test.dart and compare/bech32_test.dart.

// Each with the reason this codec gives.
const bech32InvalidBech32 = {
  '\x201nwldj5': 'Invalid character 32 at 0',
  '\x7f1axkwrx': 'Invalid character 127 at 0',
  '\x801eym55h': 'Invalid character 128 at 0',
  'an84characterslonghumanreadablepartthatcontainsthenumber1andtheexcludedcharactersbio1569pvx':
      'Invalid length 91: above 90',
  'pzry9x0s0muk': 'Missing separator 1',
  '1pzry9x0s0muk': 'Empty human-readable part',
  'x1b4n0q5v': 'Invalid character 98 at 2',
  'li1dgmt3': 'Invalid checksum: shorter than 6 characters',
  'de1lg7wt\xff': 'Invalid character 255 at 8',
  'A1G7SGD8': 'Invalid checksum',
  '10a06t8': 'Empty human-readable part',
  '1qzzfhee': 'Empty human-readable part',
};

const bech32InvalidBech32m = {
  '\x201xj0phk': 'Invalid character 32 at 0',
  '\x7f1g6xzxy': 'Invalid character 127 at 0',
  '\x801vctc34': 'Invalid character 128 at 0',
  'an84characterslonghumanreadablepartthatcontainsthetheexcludedcharactersbioandnumber11d6pts4':
      'Invalid length 91: above 90',
  'qyrz8wqd2c9m': 'Missing separator 1',
  '1qyrz8wqd2c9m': 'Empty human-readable part',
  'y1b0jsk6g': 'Invalid character 98 at 2',
  'lt1igcx5c0': 'Invalid character 105 at 3',
  'in1muywd': 'Invalid checksum: shorter than 6 characters',
  'mm1crxm3i': 'Invalid character 105 at 8',
  'au1s5cgom': 'Invalid character 111 at 7',
  'M1VUXWEZ': 'Invalid checksum',
  '16plkw9': 'Empty human-readable part',
  '1p2gdwpf': 'Empty human-readable part',
};

// Address and scriptPubKey: the version (0, or 0x50 + version), the program
// length, and the program.
const bech32ValidSegwit = {
  'BC1QW508D6QEJXTDG4Y5R3ZARVARY0C5XW7KV8F3T4':
      '0014751e76e8199196d454941c45d1b3a323f1433bd6',
  'tb1qrp33g0q5c5txsp9arysrx4k6zdkfs4nce4xj0gdcccefvpysxf3q0sl5k7':
      '00201863143c14c5166804bd19203356da136c985678cd4d27a1b8c6329604903262',
  'bc1pw508d6qejxtdg4y5r3zarvary0c5xw7kw508d6qejxtdg4y5r3zarvary0c5xw7kt5nd6y':
      '5128751e76e8199196d454941c45d1b3a323f1433bd6751e76e8199196d454941c45d1b3a323f1433bd6',
  'BC1SW50QGDZ25J': '6002751e',
  'bc1zw508d6qejxtdg4y5r3zarvaryvaxxpcs':
      '5210751e76e8199196d454941c45d1b3a323',
  'tb1qqqqqp399et2xygdj5xreqhjjvcmzhxw4aywxecjdzew6hylgvsesrxh6hy':
      '0020000000c4a5cad46221b2a187905e5266362b99d5e91c6ce24d165dab93e86433',
  'tb1pqqqqp399et2xygdj5xreqhjjvcmzhxw4aywxecjdzew6hylgvsesf3hn0c':
      '5120000000c4a5cad46221b2a187905e5266362b99d5e91c6ce24d165dab93e86433',
  'bc1p0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7vqzk5jj0':
      '512079be667ef9dcbbac55a06295ce870b07029bfcdb2dce28d959f2815b16f81798',
};

// Each with the BIP's reason, and this codec's message.
const bech32InvalidSegwit = {
  // Invalid human-readable part (checked with hrp: 'bc' or 'tb').
  'tc1p0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7vq5zuyut':
      'Invalid human-readable part: tc',
  // Invalid checksum (Bech32 instead of Bech32m).
  'bc1p0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7vqh2y7hd':
      'Invalid checksum for version 1',
  'tb1z0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7vqglt7rf':
      'Invalid checksum for version 2',
  'BC1S0XLXVLHEMJA6C4DQV22UAPCTQUPFHLXM9H8Z3K2E72Q4K9HCZ7VQ54WELL':
      'Invalid checksum for version 16',
  // Invalid checksum (Bech32m instead of Bech32).
  'bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kemeawh':
      'Invalid checksum for version 0',
  'tb1q0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7vq24jc47':
      'Invalid checksum for version 0',
  // Invalid character in checksum.
  'bc1p38j9r5y49hruaue7wxjce0updqjuyyx0kh56v8s25huc6995vvpql3jow4':
      'Invalid character 111 at 59',
  // Invalid witness version.
  'BC130XLXVLHEMJA6C4DQV22UAPCTQUPFHLXM9H8Z3K2E72Q4K9HCZ7VQ7ZWS8R':
      'Invalid version: not between 0 and 16',
  // Invalid program length (1 byte).
  'bc1pw5dgrnzv': 'Invalid program: length not between 2 and 40',
  // Invalid program length (41 bytes).
  'bc1p0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7v8n0nx0muaewav253zgeav':
      'Invalid program: length not between 2 and 40',
  // Invalid program length for witness version 0 (per BIP141).
  'BC1QR508D6QEJXTDG4Y5R3ZARVARYV98GJ9P':
      'Invalid program: length not 20 or 32 for version 0',
  // Mixed case.
  'tb1p0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7vq47Zagq':
      'Invalid case: both lowercase and uppercase',
  // Zero padding of more than 4 bits.
  'bc1p0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7v07qwwzcrf':
      'Invalid padding: 6 bits',
  // Non-zero padding in 8-to-5 conversion.
  'tb1p0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7vpggkg4j':
      'Invalid padding: not zero',
  // Empty data section.
  'bc1gmk9yu': 'Invalid data: empty',
};
