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
    <td><code>████████████████</code> <br> <small><b>1.15 Gbps</b> ±3.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.18 Gbps</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.49 Gbps</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.7 Gbps</b> ±4.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.09 Gbps</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.24 Gbps</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.21 Gbps</b> ±3.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.03 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.23 Gbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>169 Mbps ±0.8% &#128315;19.03x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>157 Mbps ±0.3% &#128315;25.73x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>151 Mbps ±0.5% &#128315;21.32x</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>1.2 Gbps ±2% &#128315;2.68x</small></td>
    <td><code>███████████████░</code> <br> <small>3.81 Gbps ±0.3% &#128315;1.06x</small></td>
    <td><code>████████████████</code> <br> <small>3.16 Gbps ±0.1% &#128315;1.02x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>133 Mbps ±0.8% &#128315;24.25x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>126 Mbps ±0.3% &#128315;31.93x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>121 Mbps ±0.3% &#128315;26.6x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.51 Gbps</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.38 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.25 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>311 Mbps ±0.4% &#128315;11.3x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>250 Mbps ±0.4% &#128315;17.54x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>224 Mbps ±0.2% &#128315;14.5x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>197 Kbps ±6.7% &#128315;17797.51x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>62.09 Mbps ±0.4% &#128315;70.51x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>64.08 Mbps ±0.1% &#128315;50.74x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>196 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.1 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt + pointycastle</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.84 Mbps ±0.2% &#128315;40.52x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>17.72 Mbps ±0.3% &#128315;61.83x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.94 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.86 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>164 Mbps</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.32 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.14 Mbps ±0.3% &#128315;76.58x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>52.42 Mbps ±0.3% &#128315;25.14x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>206 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.22 Gbps</b> ±0.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.67 Mbps ±0.1% &#128315;56.16x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>47.84 Mbps ±0.1% &#128315;25.56x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.84 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.8 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.66 Gbps</b> ±0.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████████░░</code> <br> <small>3.37 Gbps ±1.7% &#128315;1.14x</small></td>
    <td><code>██████████████░░</code> <br> <small>4.14 Gbps ±0.3% &#128315;1.16x</small></td>
    <td><code>█████████████░░░</code> <br> <small>2.96 Gbps ±0% &#128315;1.24x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.84 Gbps</b> ±4.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.72 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.62 Gbps</b> ±0.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>████████░░░░░░░░</code> <br> <small>1.81 Gbps ±3% &#128315;2.12x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.38 Gbps ±0.2% &#128315;1.98x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>1.28 Gbps ±1.2% &#128315;2.84x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.95 Gbps</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.84 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.68 Gbps</b> ±0.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█████████░░░░░░░</code> <br> <small>2.22 Gbps ±1.1% &#128315;1.77x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>2.58 Gbps ±0.4% &#128315;1.87x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.96 Gbps ±0.6% &#128315;1.88x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.17 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.3 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>956 Mbps</b> ±0.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>763 Mbps</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>814 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>807 Mbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>967 Mbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.06 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.01 Gbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.67 Gbps</b> ±2.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.04 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.58 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>450 Mbps ±2.8% &#128315;3.71x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>467 Mbps ±2.7% &#128315;4.36x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>303 Mbps ±2.1% &#128315;5.21x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.23 Gbps</b> ±6.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.47 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.19 Gbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.37 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.89 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.36 Gbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████░░░░</code> <br> <small>1.82 Gbps ±0.9% &#128315;1.3x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>2.03 Gbps ±0.7% &#128315;1.42x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>1.69 Gbps ±0.3% &#128315;1.4x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>6.75 Gbps</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.84 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.16 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████░░░░░░░░</code> <br> <small>3.42 Gbps ±2.2% &#128315;1.97x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>3.9 Gbps ±0.3% &#128315;2.01x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>3.01 Gbps ±0.2% &#128315;2.38x</small></td>
  </tr>
  <tr>
    <td>UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.05 Gbps</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.44 Gbps</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.88 Gbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.31 Gbps</b> ±3.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.91 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.37 Gbps</b> ±2.1% &#127775;</small></td>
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
    <td><code>████████████████</code> <br> <small><b>302 Mbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>968 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.24 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.22 Gbps</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.6 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.07 Gbps</b> ±0% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>617 Mbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.62 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.7 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>136 Mbps ±1.2% &#128315;4.54x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>182 Mbps ±5.8% &#128315;8.88x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>203 Mbps ±0.3% &#128315;8.34x</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>█████████░░░░░░░</code> <br> <small>354 Mbps ±1.3% &#128315;1.74x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>716 Mbps ±0.3% &#128315;2.26x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>659 Mbps ±0.2% &#128315;2.57x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>131 Mbps ±1.2% &#128315;4.73x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>158 Mbps ±0.4% &#128315;10.23x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>191 Mbps ±0.2% &#128315;8.91x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.14 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.27 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.5 Gbps</b> ±10.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>217 Mbps ±2.6% &#128315;14.48x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>247 Mbps ±1.5% &#128315;13.21x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>267 Mbps ±8.2% &#128315;9.35x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>95.49 Mbps ±3.7% &#128315;32.91x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>147 Mbps ±0.9% &#128315;22.16x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>117 Mbps ±12.9% &#128315;21.33x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>407 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.62 Gbps</b> ±7.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt + pointycastle</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.89 Mbps ±9.6% &#128315;17.77x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>56.12 Mbps ±4% &#128315;28.9x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.51 Gbps</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.7 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.07 Gbps</b> ±0.1% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>395 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.81 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.36 Mbps ±0.1% &#128315;167.47x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>63.41 Mbps ±1.3% &#128315;28.49x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>405 Mbps</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.81 Gbps</b> ±3% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.1 Mbps ±0.1% &#128315;79.44x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>163 Mbps ±0.6% &#128315;11.12x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.5 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.71 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.02 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████░░░░░░</code> <br> <small>2.15 Gbps ±1% &#128315;1.63x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>2.23 Gbps ±0.2% &#128315;1.66x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>1.85 Gbps ±0.4% &#128315;1.63x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.35 Gbps</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.54 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.13 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>40.76 Mbps ±0.8% &#128315;106.67x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>46.37 Mbps ±1% &#128315;97.88x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>40.16 Mbps ±0.4% &#128315;77.94x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.37 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.55 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.17 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>52.29 Mbps ±1.1% &#128315;83.51x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>51.25 Mbps ±1.9% &#128315;88.7x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>48.82 Mbps ±1.9% &#128315;64.91x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>708 Mbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>904 Mbps</b> ±2.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>729 Mbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>576 Mbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>598 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>605 Mbps</b> ±2.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>514 Mbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>532 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>431 Mbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.57 Gbps</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.61 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.33 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>216 Mbps ±1.4% &#128315;7.26x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>454 Mbps ±0.5% &#128315;3.55x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>405 Mbps ±0.3% &#128315;3.29x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.99 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.13 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.68 Gbps</b> ±0.1% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>███████████████░</code> <br> <small>1.2 Gbps ±1.6%</small></td>
    <td><code>████████████████</code> <br> <small>1.26 Gbps ±0.4%</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>754 Mbps ±1.2%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████████</code> <br> <small><b>1.25 Gbps</b> ±0.6% &#128314;1.05x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.27 Gbps</b> ±0.1% &#128314;1.01x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.18 Gbps</b> ±1.3% &#128314;1.56x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>26.57 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>85.73 Gbps</b> ±9% &#127775;</small></td>
    <td><code>██████████████░░</code> <br> <small>9.7 Gbps ±0.5%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████████░</code> <br> <small>25.23 Gbps ±4.4% &#128315;1.05x</small></td>
    <td><code>████████████████</code> <br> <small>83.06 Gbps ±7.2% &#128315;1.03x</small></td>
    <td><code>████████████████</code> <br> <small><b>11.18 Gbps</b> ±0.8% &#128314;1.15x</small></td>
  </tr>
  <tr>
    <td>UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>611 Mbps</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>649 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>493 Mbps</b> ±0.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>512 Mbps</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>536 Mbps</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>428 Mbps</b> ±0.2% &#127775;</small></td>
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
    <td><code>████████████████</code> <br> <small><b>480 Mbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>548 Mbps</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>634 Mbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>hex + BigInt.parse</td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>190 Mbps ±5.8% &#128315;2.53x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>178 Mbps ±1.4% &#128315;3.08x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>92.86 Mbps ±0.6% &#128315;6.83x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.35 Mbps ±1.1% &#128315;38.85x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>102 Mbps ±0.5% &#128315;5.38x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>184 Mbps ±0.3% &#128315;3.45x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BigInt → bytes</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>935 Mbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.08 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.11 Gbps</b> ±3.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>toRadixString + fromHex</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>143 Mbps ±0.3% &#128315;6.56x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>142 Mbps ±0.4% &#128315;7.59x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>129 Mbps ±0.9% &#128315;8.61x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>30.31 Mbps ±1.1% &#128315;30.87x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>202 Mbps ±0.7% &#128315;5.34x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>284 Mbps ±2% &#128315;3.91x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>1.03 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.47 Gbps</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>toCrypt</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>655 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.17 Gbps</b> ±0.6% &#127775;</small></td>
  </tr>
</tbody>
</table>

> All benchmarks are done on _AMD Ryzen 7 5800X_ CPU + _3200MHz_ RAM using compiled _exe_
>
> Dart SDK version: 3.14.0 (stable) (Wed Nov 4 16:28:39 2026 -0800) on "windows_x64"
