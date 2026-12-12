## 🚀 Benchmarks

### Libraries

- **Convertlib** : https://pub.dev/packages/convertlib
- **Base Codecs** : https://pub.dev/packages/base_codecs
- **Base32** : https://pub.dev/packages/base32
- **Base X** : https://pub.dev/packages/base_x
- **Convert** : https://pub.dev/packages/convert
- **Hex** : https://pub.dev/packages/hex
- **PointyCastle** : https://pub.dev/packages/pointycastle
- **Dart Convert** : https://api.dart.dev/stable/dart-convert/dart-convert-library.html

> UTF-8 throughput is measured per source code point, not per byte.
> Crypt throughput is measured per character of the hash string.
> Base-36, Base-58 and Base-62 are quadratic in the input size, so they are measured only up to 1KB; larger cells are left empty.

### Encoding

<table>
<thead>
  <tr>
    <th>Codec</th>
    <th>Library</th>
    <th>1MB message</th>
    <th>1KB message</th>
    <th>32B message</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td>Base-2</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.26 Gbps</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.23 Gbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.52 Gbps</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.93 Gbps</b> ±3.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.3 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.29 Gbps</b> ±1.9% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.63 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.53 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.55 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>179 Mbps ±0.9% &#128315;20.2x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>166 Mbps ±0.3% &#128315;27.26x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>161 Mbps ±0.8% &#128315;22.1x</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>1.31 Gbps ±1.1% &#128315;2.77x</small></td>
    <td><code>███████████████░</code> <br> <small>4.12 Gbps ±2.1% &#128315;1.1x</small></td>
    <td><code>███████████████░</code> <br> <small>3.25 Gbps ±0.3% &#128315;1.09x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>145 Mbps ±0.8% &#128315;24.99x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>137 Mbps ±0.2% &#128315;33.14x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>134 Mbps ±0.8% &#128315;26.49x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.78 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.65 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.44 Gbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>339 Mbps ±0.6% &#128315;11.15x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>272 Mbps ±0.4% &#128315;17.11x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>241 Mbps ±1.7% &#128315;14.29x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>215 Kbps ±9.2% &#128315;17565.05x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>67.22 Mbps ±0.3% &#128315;69.23x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>69.28 Mbps ±0.8% &#128315;49.7x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>212 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.17 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt + pointycastle</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.09 Mbps ±0.7% &#128315;41.65x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.5 Mbps ±0.6% &#128315;60.18x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.14 Gbps</b> ±6.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.22 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.02 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>179 Mbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.47 Gbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.63 Mbps ±0.4% &#128315;68.18x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>61.04 Mbps ±0.4% &#128315;24.02x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>224 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.32 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.06 Mbps ±0.2% &#128315;55.24x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>52.92 Mbps ±0.5% &#128315;24.96x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.35 Gbps</b> ±4.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.48 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.04 Gbps</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>█████████████░░░</code> <br> <small>3.54 Gbps ±4.7% &#128315;1.23x</small></td>
    <td><code>█████████████░░░</code> <br> <small>4.48 Gbps ±0.6% &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>3.18 Gbps ±0.6% &#128315;1.27x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.12 Gbps</b> ±4.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.11 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.94 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>1.76 Gbps ±3.9% &#128315;2.34x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>2.26 Gbps ±0.2% &#128315;2.26x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.28 Gbps ±2% &#128315;3.09x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.08 Gbps</b> ±4.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.06 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.93 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.03 Gbps ±2.8% &#128315;2.01x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.38 Gbps ±0.5% &#128315;2.12x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>1.87 Gbps ±0.2% &#128315;2.1x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.26 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.4 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.03 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>799 Mbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>853 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>856 Mbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.11 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.22 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.14 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.98 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.35 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.79 Gbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>533 Mbps ±0.3% &#128315;3.71x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>556 Mbps ±0.4% &#128315;4.22x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>383 Mbps ±0.5% &#128315;4.67x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.42 Gbps</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.64 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.37 Gbps</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.7 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.18 Gbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.64 Gbps</b> ±1.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████░░░░</code> <br> <small>1.95 Gbps ±0.9% &#128315;1.39x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>2.16 Gbps ±0.5% &#128315;1.47x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>1.81 Gbps ±0.2% &#128315;1.46x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>7.51 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.66 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.85 Gbps</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████░░░░░░░░</code> <br> <small>3.67 Gbps ±3.1% &#128315;2.05x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>4.24 Gbps ±1.1% &#128315;2.04x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>3.19 Gbps ±1.2% &#128315;2.46x</small></td>
  </tr>
  <tr>
    <td>UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.38 Gbps</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.68 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.09 Gbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.42 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.89 Gbps</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.38 Gbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">ISO-8859-1</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>8.2 Gbps</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>12.01 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>9.31 Gbps</b> ±1.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████████</code> <br> <small>8.09 Gbps ±0.6% &#128315;1.01x</small></td>
    <td><code>████████████░░░░</code> <br> <small>8.99 Gbps ±2.4% &#128315;1.34x</small></td>
    <td><code>████████████░░░░</code> <br> <small>6.92 Gbps ±1.6% &#128315;1.34x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ASCII</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>8.13 Gbps</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.98 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>9.35 Gbps</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████████</code> <br> <small>8.05 Gbps ±2.2% &#128315;1.01x</small></td>
    <td><code>████████████░░░░</code> <br> <small>8.79 Gbps ±4.3% &#128315;1.36x</small></td>
    <td><code>████████████░░░░</code> <br> <small>6.97 Gbps ±3.2% &#128315;1.34x</small></td>
  </tr>
</tbody>
</table>

### Decoding

<table>
<thead>
  <tr>
    <th>Codec</th>
    <th>Library</th>
    <th>1MB message</th>
    <th>1KB message</th>
    <th>32B message</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td>Base-2</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>337 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.06 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.36 Gbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.43 Gbps</b> ±2.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.92 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.34 Gbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>671 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.64 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.72 Gbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>142 Mbps ±1.8% &#128315;4.73x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>185 Mbps ±6% &#128315;8.86x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>208 Mbps ±2.1% &#128315;8.26x</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>█████████░░░░░░░</code> <br> <small>382 Mbps ±0.4% &#128315;1.76x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>770 Mbps ±0.3% &#128315;2.13x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>714 Mbps ±0.1% &#128315;2.4x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>136 Mbps ±1% &#128315;4.92x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>157 Mbps ±0.2% &#128315;10.42x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>178 Mbps ±0.6% &#128315;9.65x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.29 Gbps</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.48 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.83 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>231 Mbps ±1.7% &#128315;14.26x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>263 Mbps ±5.4% &#128315;13.25x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>295 Mbps ±6.5% &#128315;9.58x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>106 Mbps ±1.2% &#128315;31.03x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>162 Mbps ±0.4% &#128315;21.53x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>135 Mbps ±0.1% &#128315;21.02x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>452 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.87 Gbps</b> ±0.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt + pointycastle</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.66 Mbps ±0.3% &#128315;18.32x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>63.52 Mbps ±1.5% &#128315;29.46x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.81 Gbps</b> ±2.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.1 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.6 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>438 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.55 Mbps ±0.3% &#128315;171.77x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>70.15 Mbps ±0.3% &#128315;28.57x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>449 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.01 Gbps</b> ±0.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.68 Mbps ±0.2% &#128315;79.16x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>181 Mbps ±0.1% &#128315;11.15x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.91 Gbps</b> ±2.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.25 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.42 Gbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████░░░░░░</code> <br> <small>2.32 Gbps ±2.2% &#128315;1.68x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>2.45 Gbps ±0.2% &#128315;1.73x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.95 Gbps ±2.6% &#128315;1.75x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.84 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.19 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.7 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>43.8 Mbps ±0.9% &#128315;110.53x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>50.58 Mbps ±0.8% &#128315;102.56x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>43.82 Mbps ±1% &#128315;84.54x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.74 Gbps</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.04 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.91 Gbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>57.56 Mbps ±1.2% &#128315;82.35x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>55.65 Mbps ±3.2% &#128315;90.65x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>53.66 Mbps ±1.8% &#128315;72.84x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>747 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>935 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>769 Mbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>603 Mbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>626 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>641 Mbps</b> ±0% &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>538 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>558 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>476 Mbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.76 Gbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.85 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.52 Gbps</b> ±1.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>232 Mbps ±0.8% &#128315;7.59x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>478 Mbps ±0.4% &#128315;3.87x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>431 Mbps ±0.2% &#128315;3.52x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.06 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.34 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.83 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small>1.37 Gbps ±0.8%</small></td>
    <td><code>████████████████</code> <br> <small><b>1.47 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>██████████████░░</code> <br> <small>1.14 Gbps ±2%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████████</code> <br> <small><b>1.38 Gbps</b> ±0.5% &#128314;1.01x</small></td>
    <td><code>███████████████░</code> <br> <small>1.39 Gbps ±0.2% &#128315;1.05x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.28 Gbps</b> ±1% &#128314;1.12x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small>27.92 Gbps ±3.1%</small></td>
    <td><code>████████████████</code> <br> <small><b>89.95 Gbps</b> ±2.3% &#127775;</small></td>
    <td><code>█████████████░░░</code> <br> <small>9.51 Gbps ±1.7%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████████</code> <br> <small><b>27.98 Gbps</b> ±3.7%</small></td>
    <td><code>███████████████░</code> <br> <small>83.37 Gbps ±1% &#128315;1.08x</small></td>
    <td><code>████████████████</code> <br> <small><b>11.91 Gbps</b> ±0.9% &#128314;1.25x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (Latin-1)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.38 Gbps</b> ±5.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.92 Gbps</b> ±4.9% &#127775;</small></td>
    <td><code>███████████████░</code> <br> <small>2.93 Gbps ±2.3%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████░░░░░░</code> <br> <small>3.3 Gbps ±0.6% &#128315;1.63x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>3.72 Gbps ±0.7% &#128315;1.86x</small></td>
    <td><code>████████████████</code> <br> <small><b>3.2 Gbps</b> ±2% &#128314;1.09x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (Cyrillic)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small>1.81 Gbps ±0.9%</small></td>
    <td><code>████████████████</code> <br> <small><b>1.99 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>███████████████░</code> <br> <small>1.63 Gbps ±1.1%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████████</code> <br> <small><b>1.84 Gbps</b> ±0.8% &#128314;1.01x</small></td>
    <td><code>████████████████</code> <br> <small>1.96 Gbps ±0.3% &#128315;1.01x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.69 Gbps</b> ±1.1% &#128314;1.04x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (CJK)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.66 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.77 Gbps</b> ±1.2% &#127775;</small></td>
    <td><code>██████████████░░</code> <br> <small>1.08 Gbps ±2%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████░░░░</code> <br> <small>1.29 Gbps ±0.7% &#128315;1.28x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.37 Gbps ±1.2% &#128315;1.29x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.19 Gbps</b> ±1.1% &#128314;1.11x</small></td>
  </tr>
  <tr>
    <td>UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>715 Mbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>753 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>584 Mbps</b> ±0.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>617 Mbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>641 Mbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>529 Mbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">ISO-8859-1</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>32.07 Gbps</b> ±4.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>186 Gbps</b> ±5.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>17.27 Gbps</b> ±3.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>3.6 Gbps ±1.1% &#128315;8.91x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.01 Gbps ±0.1% &#128315;46.55x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>3.02 Gbps ±0.2% &#128315;5.73x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ASCII</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>22.8 Gbps</b> ±4.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>50.27 Gbps</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>9.95 Gbps</b> ±1.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>3.55 Gbps ±0.7% &#128315;6.43x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4 Gbps ±0.1% &#128315;12.56x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>3.02 Gbps ±0.2% &#128315;3.3x</small></td>
  </tr>
</tbody>
</table>

### BigInt

<table>
<thead>
  <tr>
    <th>Codec</th>
    <th>Library</th>
    <th>4KB message</th>
    <th>256B message</th>
    <th>32B message</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td rowspan="3">bytes → BigInt</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>513 Mbps</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>589 Mbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>694 Mbps</b> ±2% &#127775;</small></td>
  </tr>
  <tr>
    <td>hex + BigInt.parse</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>212 Mbps ±5.2% &#128315;2.41x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>198 Mbps ±1% &#128315;2.97x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>103 Mbps ±1% &#128315;6.73x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.51 Mbps ±0.3% &#128315;41.01x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>106 Mbps ±0.6% &#128315;5.56x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>190 Mbps ±0.9% &#128315;3.65x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BigInt → bytes</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>938 Mbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.09 Gbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.17 Gbps</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>toRadixString + fromHex</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>150 Mbps ±1.9% &#128315;6.24x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>151 Mbps ±1.4% &#128315;7.25x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>139 Mbps ±1.1% &#128315;8.4x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>29.91 Mbps ±0.5% &#128315;31.37x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>211 Mbps ±0.4% &#128315;5.19x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>314 Mbps ±0.7% &#128315;3.72x</small></td>
  </tr>
</tbody>
</table>

### Crypt

<table>
<thead>
  <tr>
    <th>Codec</th>
    <th>Library</th>
    <th>argon2id (96 chars)</th>
    <th>bcrypt (60 chars)</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td>fromCrypt</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.11 Gbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.52 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>toCrypt</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>710 Mbps</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.23 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
</tbody>
</table>

> All benchmarks are done on _AMD Ryzen 7 5800X_ CPU + _3200MHz_ RAM using compiled _exe_
>
> Dart SDK version: 3.14.3 (stable) (Tue Dec 8 00:01:08 2026 -0800) on "windows_x64"
