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
    <td><code>████████████████</code> <br> <small><b>1.37 Gbps</b> ±9.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.48 Gbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.93 Gbps</b> ±2.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.38 Gbps</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.55 Gbps</b> ±3.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.88 Gbps</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.61 Gbps</b> ±3.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.58 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.84 Gbps</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.3 Gbps ±0.8% &#128315;3.54x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>4.05 Gbps ±1.4% &#128315;1.63x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>3.25 Gbps ±0.9% &#128315;1.49x</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>177 Mbps ±0.7% &#128315;26.03x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>166 Mbps ±0.8% &#128315;39.68x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>161 Mbps ±0.8% &#128315;30.12x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>146 Mbps ±0.4% &#128315;31.67x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>137 Mbps ±1% &#128315;48.06x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>134 Mbps ±0.9% &#128315;36.27x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.97 Gbps</b> ±2.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.83 Gbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.55 Gbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>339 Mbps ±0.7% &#128315;14.67x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>274 Mbps ±0.4% &#128315;24.97x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>243 Mbps ±0.5% &#128315;18.75x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>206 Kbps ±8% &#128315;24118.66x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>66.15 Mbps ±0.4% &#128315;103.24x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>68.46 Mbps ±0.5% &#128315;66.43x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>236 Mbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.35 Gbps</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt + pointycastle</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.29 Mbps ±2.9% &#128315;44.54x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>20.2 Mbps ±1% &#128315;66.84x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.1 Gbps</b> ±3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.09 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.11 Gbps</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>187 Mbps</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.72 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.38 Mbps ±0.3% &#128315;78.72x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>57.91 Mbps ±0.4% &#128315;29.77x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>250 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.52 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.08 Mbps ±0.1% &#128315;61.44x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>52.82 Mbps ±0.7% &#128315;28.71x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.57 Gbps</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.69 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.29 Gbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████░░░░░░</code> <br> <small>3.44 Gbps ±2.2% &#128315;1.62x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>4.34 Gbps ±0.4% &#128315;1.77x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>3.11 Gbps ±0.5% &#128315;1.7x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.63 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.06 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.45 Gbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>1.98 Gbps ±1.1% &#128315;2.34x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>2.67 Gbps ±0.3% &#128315;2.27x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.39 Gbps ±1% &#128315;3.2x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.72 Gbps</b> ±2.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.28 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.57 Gbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.39 Gbps ±1.3% &#128315;1.97x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>2.87 Gbps ±1.1% &#128315;2.19x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.18 Gbps ±0.3% &#128315;2.09x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.3 Gbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.47 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.08 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>908 Mbps</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>998 Mbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>975 Mbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.18 Gbps</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.41 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.32 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.85 Gbps</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.27 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.73 Gbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>507 Mbps ±5.2% &#128315;3.65x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>534 Mbps ±5.4% &#128315;4.25x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>369 Mbps ±6.9% &#128315;4.7x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.56 Gbps</b> ±3.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.93 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.55 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.89 Gbps</b> ±5.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.69 Gbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.05 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████░░░░░</code> <br> <small>1.94 Gbps ±2% &#128315;1.49x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>2.22 Gbps ±0.8% &#128315;1.66x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>1.84 Gbps ±0.7% &#128315;1.66x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>7.41 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.68 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.77 Gbps</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████░░░░░░░░</code> <br> <small>3.62 Gbps ±3.2% &#128315;2.04x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>4.24 Gbps ±0.3% &#128315;2.05x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>3.2 Gbps ±1% &#128315;2.43x</small></td>
  </tr>
  <tr>
    <td>UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.36 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.86 Gbps</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.42 Gbps</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.56 Gbps</b> ±5.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.48 Gbps</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.81 Gbps</b> ±6% &#127775;</small></td>
  </tr>
  <tr>
    <td>charset</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>395 Mbps ±5.4% &#128315;6.48x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>610 Mbps ±1% &#128315;5.71x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>631 Mbps ±1.5% &#128315;4.45x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ISO-8859-1</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>9.8 Gbps</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.82 Gbps</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>9.34 Gbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████████</code> <br> <small>9.75 Gbps ±2.4% &#128315;1.01x</small></td>
    <td><code>████████████████</code> <br> <small>11.67 Gbps ±1.8% &#128315;1.01x</small></td>
    <td><code>███████████████░</code> <br> <small>9.03 Gbps ±1.5% &#128315;1.03x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ASCII</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>9.64 Gbps</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.76 Gbps</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>9.29 Gbps</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████████</code> <br> <small>9.63 Gbps ±1.1% &#128315;1x</small></td>
    <td><code>████████████████</code> <br> <small>11.71 Gbps ±1.9% &#128315;1x</small></td>
    <td><code>███████████████░</code> <br> <small>8.91 Gbps ±1.8% &#128315;1.04x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>333 Mbps</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.12 Gbps</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.4 Gbps</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.59 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.13 Gbps</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.49 Gbps</b> ±1.9% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.03 Gbps</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.4 Gbps</b> ±3.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.37 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>788 Mbps ±1.4% &#128315;3.85x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>1.51 Gbps ±1.8% &#128315;2.25x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>1.43 Gbps ±1.8% &#128315;2.36x</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>279 Mbps ±2.6% &#128315;10.84x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>370 Mbps ±3.8% &#128315;9.19x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>424 Mbps ±1.9% &#128315;7.95x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>280 Mbps ±3.1% &#128315;10.82x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>347 Mbps ±2.9% &#128315;9.81x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>414 Mbps ±0.8% &#128315;8.15x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.81 Gbps</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.07 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.24 Gbps</b> ±1.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>240 Mbps ±2.7% &#128315;15.87x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>276 Mbps ±2.3% &#128315;14.73x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>314 Mbps ±1.7% &#128315;10.3x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>102 Mbps ±2% &#128315;37.51x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>161 Mbps ±0.6% &#128315;25.21x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>134 Mbps ±1.2% &#128315;24.19x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>525 Mbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.97 Gbps</b> ±1.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt + pointycastle</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>27.37 Mbps ±1.3% &#128315;19.18x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>64.76 Mbps ±1.7% &#128315;30.41x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.39 Gbps</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.83 Gbps</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.17 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>511 Mbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.14 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.49 Mbps ±0.9% &#128315;205.1x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>68.75 Mbps ±0.8% &#128315;31.16x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>525 Mbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.15 Gbps</b> ±1.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.65 Mbps ±0.8% &#128315;93.01x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>180 Mbps ±0.5% &#128315;11.98x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.54 Gbps</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.95 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.18 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.29 Gbps ±1.3% &#128315;1.98x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.4 Gbps ±0.2% &#128315;2.06x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>1.99 Gbps ±1.1% &#128315;2.1x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.38 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.02 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.24 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>43.95 Mbps ±1% &#128315;122.52x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>50.48 Mbps ±0.7% &#128315;119.18x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>44.3 Mbps ±0.7% &#128315;95.73x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.38 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.03 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.6 Gbps</b> ±0.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>57.28 Mbps ±1.3% &#128315;93.87x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>56.68 Mbps ±1.9% &#128315;106.44x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>54.73 Mbps ±1.2% &#128315;84.1x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>810 Mbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.03 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>858 Mbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>668 Mbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>695 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>723 Mbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>610 Mbps</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>610 Mbps</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>508 Mbps</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.64 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.75 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.43 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>229 Mbps ±0.7% &#128315;7.15x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>500 Mbps ±0.9% &#128315;3.49x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>443 Mbps ±0.5% &#128315;3.22x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.41 Gbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.68 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.07 Gbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.36 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.5 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>██████████████░░</code> <br> <small>1.16 Gbps ±0.4%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████████░</code> <br> <small>1.3 Gbps ±1% &#128315;1.05x</small></td>
    <td><code>███████████████░</code> <br> <small>1.43 Gbps ±0.3% &#128315;1.05x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.29 Gbps</b> ±0.5% &#128314;1.11x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>26.65 Gbps</b> ±5.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>95.28 Gbps</b> ±10.8% &#127775;</small></td>
    <td><code>████████████░░░░</code> <br> <small>9.25 Gbps ±0.4%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████████░</code> <br> <small>24.81 Gbps ±4.6% &#128315;1.07x</small></td>
    <td><code>████████████████</code> <br> <small>94.52 Gbps ±1.5% &#128315;1.01x</small></td>
    <td><code>████████████████</code> <br> <small><b>12.01 Gbps</b> ±2% &#128314;1.3x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (Latin-1)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>5.2 Gbps</b> ±4.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.89 Gbps</b> ±6.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small>3 Gbps ±0.2%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████░░░░░░</code> <br> <small>3.35 Gbps ±0.5% &#128315;1.55x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>3.68 Gbps ±0.7% &#128315;1.87x</small></td>
    <td><code>████████████████</code> <br> <small><b>3.08 Gbps</b> ±7% &#128314;1.03x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (Cyrillic)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small>1.79 Gbps ±1.3%</small></td>
    <td><code>████████████████</code> <br> <small><b>2.03 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small>1.63 Gbps ±0.9%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████████</code> <br> <small><b>1.81 Gbps</b> ±1.7% &#128314;1.01x</small></td>
    <td><code>███████████████░</code> <br> <small>1.96 Gbps ±0.8% &#128315;1.04x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.68 Gbps</b> ±0.3% &#128314;1.03x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (CJK)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.63 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.79 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>███████████████░</code> <br> <small>1.07 Gbps ±0.3%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>█████████████░░░</code> <br> <small>1.29 Gbps ±0.8% &#128315;1.26x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.34 Gbps ±0.5% &#128315;1.34x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.16 Gbps</b> ±0.2% &#128314;1.08x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.48 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.66 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.1 Gbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>charset</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>109 Mbps ±3.6% &#128315;13.6x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>204 Mbps ±1.1% &#128315;8.14x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>176 Mbps ±0.7% &#128315;6.22x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.33 Gbps</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.49 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.01 Gbps</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>charset</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>265 Mbps ±1.8% &#128315;5.01x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>325 Mbps ±0.5% &#128315;4.6x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>281 Mbps ±0.7% &#128315;3.58x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ISO-8859-1</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>28.72 Gbps</b> ±6.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>192 Gbps</b> ±8.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>19.44 Gbps</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.79 Gbps ±1.6% &#128315;10.3x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.32 Gbps ±0.7% &#128315;57.96x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.71 Gbps ±0.8% &#128315;7.19x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ASCII</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>20.75 Gbps</b> ±3.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>51.28 Gbps</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>10.47 Gbps</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.81 Gbps ±0.9% &#128315;7.39x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.31 Gbps ±0.2% &#128315;15.49x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>2.71 Gbps ±0.5% &#128315;3.87x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>530 Mbps</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>620 Mbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>728 Mbps</b> ±2% &#127775;</small></td>
  </tr>
  <tr>
    <td>hex + BigInt.parse</td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>202 Mbps ±10.5% &#128315;2.62x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>197 Mbps ±1.4% &#128315;3.15x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>104 Mbps ±1.2% &#128315;7.02x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.16 Mbps ±2% &#128315;40.26x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>111 Mbps ±0.5% &#128315;5.57x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>200 Mbps ±0.5% &#128315;3.64x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BigInt → bytes</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>998 Mbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.14 Gbps</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.21 Gbps</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>toRadixString + fromHex</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>150 Mbps ±1% &#128315;6.64x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>148 Mbps ±1.4% &#128315;7.68x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>136 Mbps ±2.1% &#128315;8.83x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>40.97 Mbps ±2% &#128315;24.35x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>232 Mbps ±0.9% &#128315;4.91x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>323 Mbps ±0.7% &#128315;3.73x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>1.06 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.48 Gbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>toCrypt</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>716 Mbps</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.28 Gbps</b> ±1% &#127775;</small></td>
  </tr>
</tbody>
</table>

> Measured on 16 logical processors; windows "Windows 10 Pro for Workstations" 10.0 (Build 19045); Dart 3.14.3 (stable) (Tue Dec 8 00:01:08 2026 -0800) on "windows_x64", AOT
