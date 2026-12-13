## 🚀 Benchmarks

### Libraries

- **Convertlib** : https://pub.dev/packages/convertlib
- **Base Codecs** : https://pub.dev/packages/base_codecs
- **Base32** : https://pub.dev/packages/base32
- **Base X** : https://pub.dev/packages/base_x
- **Charset** : https://pub.dev/packages/charset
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
    <td><code>████████████████</code> <br> <small><b>1.55 Gbps</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.48 Gbps</b> ±2.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.93 Gbps</b> ±2.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.57 Gbps</b> ±3.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.52 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.95 Gbps</b> ±2.1% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.91 Gbps</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.59 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.81 Gbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>1.32 Gbps ±1.4% &#128315;3.72x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>4.05 Gbps ±0.3% &#128315;1.63x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>3.14 Gbps ±0.5% &#128315;1.53x</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>180 Mbps ±1.1% &#128315;27.32x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>167 Mbps ±0.5% &#128315;39.34x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>161 Mbps ±1.1% &#128315;29.89x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>146 Mbps ±0.5% &#128315;33.55x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>138 Mbps ±1.2% &#128315;47.81x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>134 Mbps ±1% &#128315;35.82x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.18 Gbps</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.83 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.57 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>340 Mbps ±0.9% &#128315;15.22x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>273 Mbps ±0.4% &#128315;25.04x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>242 Mbps ±0.4% &#128315;18.89x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>227 Kbps ±6.6% &#128315;22841.74x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>64.27 Mbps ±0.3% &#128315;106.19x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>66.74 Mbps ±0.3% &#128315;68.53x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>237 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.39 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt + pointycastle</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.24 Mbps ±0.5% &#128315;45.28x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>20.02 Mbps ±1% &#128315;69.33x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.35 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.98 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.07 Gbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>182 Mbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.7 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.37 Mbps ±0.4% &#128315;76.74x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>57.94 Mbps ±0.4% &#128315;29.29x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>251 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.54 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.05 Mbps ±0.3% &#128315;61.95x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>52.32 Mbps ±0.8% &#128315;29.51x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.77 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.73 Gbps</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.23 Gbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████░░░░░░</code> <br> <small>3.51 Gbps ±0.9% &#128315;1.64x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>4.28 Gbps ±1.2% &#128315;1.81x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>3.09 Gbps ±0.5% &#128315;1.69x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.69 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.45 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>1.96 Gbps ±0.9% &#128315;2.39x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>2.64 Gbps ±0.5% &#128315;2.28x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.39 Gbps ±0.7% &#128315;3.21x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.79 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.21 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.58 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.41 Gbps ±0.6% &#128315;1.99x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>2.86 Gbps ±0.3% &#128315;2.17x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.15 Gbps ±0.4% &#128315;2.13x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.3 Gbps</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.45 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.1 Gbps</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>900 Mbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>976 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>933 Mbps</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.21 Gbps</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.38 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.29 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.89 Gbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.23 Gbps</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.71 Gbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>530 Mbps ±0.8% &#128315;3.57x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>557 Mbps ±0.4% &#128315;4x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>370 Mbps ±3.8% &#128315;4.62x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.61 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.89 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.51 Gbps</b> ±1.9% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.59 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.54 Gbps</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.84 Gbps</b> ±1.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████░░░░</code> <br> <small>1.9 Gbps ±0.6% &#128315;1.36x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>2.21 Gbps ±0.5% &#128315;1.6x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>1.82 Gbps ±0.8% &#128315;1.57x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>7.14 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.56 Gbps</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.68 Gbps</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████░░░░░░░░</code> <br> <small>3.63 Gbps ±0.9% &#128315;1.97x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>4.04 Gbps ±9.5% &#128315;2.12x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>3.17 Gbps ±1.3% &#128315;2.43x</small></td>
  </tr>
  <tr>
    <td>UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.48 Gbps</b> ±5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.59 Gbps</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.04 Gbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.63 Gbps</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.37 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.71 Gbps</b> ±1.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>charset</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>405 Mbps ±0.9% &#128315;6.49x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>604 Mbps ±0.8% &#128315;5.58x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>629 Mbps ±0.6% &#128315;4.3x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ISO-8859-1</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>10.4 Gbps</b> ±7.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.17 Gbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.59 Gbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████████░░</code> <br> <small>9.12 Gbps ±3.9% &#128315;1.14x</small></td>
    <td><code>████████████░░░░</code> <br> <small>11.73 Gbps ±0.8% &#128315;1.29x</small></td>
    <td><code>████████████░░░░</code> <br> <small>9.05 Gbps ±0.9% &#128315;1.28x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ASCII</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>10.65 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.14 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.59 Gbps</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████████░░</code> <br> <small>9.28 Gbps ±0.9% &#128315;1.15x</small></td>
    <td><code>████████████░░░░</code> <br> <small>11.75 Gbps ±0.6% &#128315;1.29x</small></td>
    <td><code>█████████████░░░</code> <br> <small>9.08 Gbps ±0.7% &#128315;1.28x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>1.94 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.06 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.97 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.54 Gbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.41 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.59 Gbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.09 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.47 Gbps</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.3 Gbps</b> ±2.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>802 Mbps ±0.2% &#128315;3.85x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>1.55 Gbps ±1.7% &#128315;2.24x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>1.43 Gbps ±1.5% &#128315;2.31x</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>265 Mbps ±0.6% &#128315;11.64x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>352 Mbps ±5.8% &#128315;9.85x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>381 Mbps ±6.5% &#128315;8.66x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>266 Mbps ±1.6% &#128315;11.63x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>329 Mbps ±3.2% &#128315;10.53x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>355 Mbps ±2.4% &#128315;9.29x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.81 Gbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.32 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.17 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>222 Mbps ±1.9% &#128315;21.64x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>247 Mbps ±2.6% &#128315;21.54x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>287 Mbps ±1.3% &#128315;14.56x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>107 Mbps ±0.4% &#128315;45x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>161 Mbps ±0.9% &#128315;33.01x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>134 Mbps ±0.3% &#128315;31.09x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>528 Mbps</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.02 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt + pointycastle</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>27 Mbps ±0.4% &#128315;19.57x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>64.71 Mbps ±1.5% &#128315;31.2x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.39 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.03 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.3 Gbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>515 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.17 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.5 Mbps ±0.3% &#128315;206.25x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>69.46 Mbps ±0.2% &#128315;31.24x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>529 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.18 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.64 Mbps ±0.2% &#128315;93.74x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>179 Mbps ±2% &#128315;12.21x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.37 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.04 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.14 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>2.26 Gbps ±0.5% &#128315;2.38x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>2.4 Gbps ±0.2% &#128315;2.52x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>1.98 Gbps ±1.2% &#128315;2.6x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.94 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.51 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.42 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>43.26 Mbps ±1.7% &#128315;137.4x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>50.44 Mbps ±1.2% &#128315;129.15x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>44.08 Mbps ±0.9% &#128315;100.36x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.9 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.53 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.8 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>56.41 Mbps ±1.3% &#128315;104.55x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>55.89 Mbps ±2.3% &#128315;116.86x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>53.4 Mbps ±1.6% &#128315;89.96x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>811 Mbps</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.09 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>828 Mbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>670 Mbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>704 Mbps</b> ±3.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>721 Mbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>632 Mbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>652 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>544 Mbps</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.89 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.96 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.67 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>227 Mbps ±0.5% &#128315;8.32x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>487 Mbps ±6.7% &#128315;4.03x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>445 Mbps ±1.3% &#128315;3.75x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.37 Gbps</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.78 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.3 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.4 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.53 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small>1.29 Gbps ±0.4%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████████░</code> <br> <small>1.31 Gbps ±0.8% &#128315;1.07x</small></td>
    <td><code>███████████████░</code> <br> <small>1.45 Gbps ±0.3% &#128315;1.05x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.3 Gbps</b> ±1.3% &#128314;1.01x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>28.31 Gbps</b> ±4.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>96.21 Gbps</b> ±4.2% &#127775;</small></td>
    <td><code>███████████████░</code> <br> <small>10.86 Gbps ±1.4%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████████░</code> <br> <small>26.41 Gbps ±4.5% &#128315;1.07x</small></td>
    <td><code>███████████████░</code> <br> <small>89.91 Gbps ±4.9% &#128315;1.07x</small></td>
    <td><code>████████████████</code> <br> <small><b>11.73 Gbps</b> ±1.6% &#128314;1.08x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (Latin-1)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.19 Gbps</b> ±4.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.75 Gbps</b> ±4.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small>3.32 Gbps ±0.2%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████░░░░░</code> <br> <small>3.41 Gbps ±1.3% &#128315;1.52x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>3.65 Gbps ±1.4% &#128315;1.85x</small></td>
    <td><code>████████████████</code> <br> <small><b>3.33 Gbps</b> ±0.2% &#128314;1x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (Cyrillic)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.97 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.13 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small>1.64 Gbps ±0.2%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████████░░</code> <br> <small>1.76 Gbps ±0.2% &#128315;1.11x</small></td>
    <td><code>███████████████░</code> <br> <small>1.94 Gbps ±0.4% &#128315;1.1x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.67 Gbps</b> ±0.2% &#128314;1.01x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (CJK)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.74 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.84 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small>1.17 Gbps ±0.6%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████░░░░</code> <br> <small>1.29 Gbps ±0.6% &#128315;1.35x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.37 Gbps ±0.3% &#128315;1.34x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.18 Gbps</b> ±0.3% &#128314;1.01x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.55 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.73 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.13 Gbps</b> ±1.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>charset</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>109 Mbps ±1.3% &#128315;14.31x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>201 Mbps ±1.4% &#128315;8.6x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>174 Mbps ±1.1% &#128315;6.52x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.4 Gbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.55 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.03 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>charset</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>278 Mbps ±0.5% &#128315;5.03x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>344 Mbps ±0.7% &#128315;4.51x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>295 Mbps ±0.5% &#128315;3.5x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ISO-8859-1</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>30.73 Gbps</b> ±6.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>195 Gbps</b> ±3.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>19.74 Gbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.86 Gbps ±1% &#128315;10.75x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.29 Gbps ±0.3% &#128315;59.21x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.69 Gbps ±0.4% &#128315;7.34x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ASCII</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>21.7 Gbps</b> ±5.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>50.16 Gbps</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>10.4 Gbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.85 Gbps ±1.1% &#128315;7.6x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.3 Gbps ±0.6% &#128315;15.22x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>2.69 Gbps ±0.6% &#128315;3.86x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>518 Mbps</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>589 Mbps</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>691 Mbps</b> ±1.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>hex + BigInt.parse</td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>190 Mbps ±3% &#128315;2.72x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>193 Mbps ±1.8% &#128315;3.05x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>102 Mbps ±1% &#128315;6.78x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.06 Mbps ±1.2% &#128315;39.64x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>112 Mbps ±0.9% &#128315;5.26x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>200 Mbps ±1.3% &#128315;3.45x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BigInt → bytes</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>961 Mbps</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.09 Gbps</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.18 Gbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>toRadixString + fromHex</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>142 Mbps ±5.1% &#128315;6.77x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>150 Mbps ±3.2% &#128315;7.32x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>139 Mbps ±1.3% &#128315;8.46x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>40.36 Mbps ±1.1% &#128315;23.82x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>224 Mbps ±1% &#128315;4.88x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>314 Mbps ±0.5% &#128315;3.75x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>1.03 Gbps</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.4 Gbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>toCrypt</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>717 Mbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.23 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
</tbody>
</table>

> Measured on 16 logical processors; windows "Windows 10 Pro for Workstations" 10.0 (Build 19045); Dart 3.14.3 (stable) (Tue Dec 8 00:01:08 2026 -0800) on "windows_x64", AOT
