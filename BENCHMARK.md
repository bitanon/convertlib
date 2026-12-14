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
> Base-36, Base-58 and Base-62 are quadratic in the input size, so they are measured only up to 1 KiB; larger cells are left empty.

### Encoding

<table>
<thead>
  <tr>
    <th>Codec</th>
    <th>Library</th>
    <th>1 MiB message</th>
    <th>1 KiB message</th>
    <th>32 B message</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td>Base-2</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>183 MB/s</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>176 MB/s</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>226 MB/s</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>427 MB/s</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>686 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>499 MB/s</b> ±2% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>535 MB/s</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>815 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>597 MB/s</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>159 MB/s ±1.1% &#128315;3.37x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>470 MB/s ±1.7% &#128315;1.73x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>405 MB/s ±0.2% &#128315;1.47x</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>21.7 MB/s ±0.3% &#128315;24.67x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.8 MB/s ±3% &#128315;41.08x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.4 MB/s ±1.6% &#128315;30.75x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>17.6 MB/s ±0.9% &#128315;30.4x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>16.7 MB/s ±1.1% &#128315;48.93x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>16.3 MB/s ±0.5% &#128315;36.58x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>633 MB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>833 MB/s</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>560 MB/s</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>41.1 MB/s ±2.3% &#128315;15.4x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>33.5 MB/s ±1.1% &#128315;24.88x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>29.6 MB/s ±1.7% &#128315;18.93x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>26.8 kB/s ±6.4% &#128315;23602.7x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>8.07 MB/s ±1.9% &#128315;103.26x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>8.31 MB/s ±2.3% &#128315;67.38x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>28.9 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>163 MB/s</b> ±1.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt + pointycastle</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>647 kB/s ±0.7% &#128315;44.71x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.57 MB/s ±1.3% &#128315;63.3x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>623 MB/s</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>818 MB/s</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>609 MB/s</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>23 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>210 MB/s</b> ±1.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>290 kB/s ±2.1% &#128315;79.3x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>7.01 MB/s ±1.7% &#128315;30.02x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>30.7 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>184 MB/s</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>495 kB/s ±1.8% &#128315;61.97x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>6.37 MB/s ±1.7% &#128315;28.83x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>725 MB/s</b> ±3.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>976 MB/s</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>660 MB/s</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████░░░░░░</code> <br> <small>432 MB/s ±2.4% &#128315;1.68x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>526 MB/s ±1.4% &#128315;1.85x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>382 MB/s ±1.1% &#128315;1.73x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>583 MB/s</b> ±3.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>730 MB/s</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>546 MB/s</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>235 MB/s ±2% &#128315;2.48x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>299 MB/s ±0.9% &#128315;2.44x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>159 MB/s ±1.5% &#128315;3.42x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>592 MB/s</b> ±3.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>755 MB/s</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>555 MB/s</b> ±1.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>████████░░░░░░░░</code> <br> <small>279 MB/s ±1.3% &#128315;2.12x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>326 MB/s ±2% &#128315;2.32x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>251 MB/s ±1.5% &#128315;2.21x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>155 MB/s</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>171 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>127 MB/s</b> ±6.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>108 MB/s</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>117 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>111 MB/s</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>154 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>174 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>162 MB/s</b> ±1.4% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>245 MB/s</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>292 MB/s</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>220 MB/s</b> ±3.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>59.8 MB/s ±1.1% &#128315;4.09x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>62.9 MB/s ±1.6% &#128315;4.64x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>42.9 MB/s ±1.5% &#128315;5.13x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>196 MB/s</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>237 MB/s</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>181 MB/s</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>374 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>456 MB/s</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>355 MB/s</b> ±4.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████░░░░░░</code> <br> <small>235 MB/s ±1% &#128315;1.59x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>260 MB/s ±1.4% &#128315;1.76x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>218 MB/s ±1% &#128315;1.63x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>920 MB/s</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.06 GB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>937 MB/s</b> ±1.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████░░░░░░░░</code> <br> <small>453 MB/s ±2.2% &#128315;2.03x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>519 MB/s ±0.4% &#128315;2.04x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>387 MB/s ±1% &#128315;2.42x</small></td>
  </tr>
  <tr>
    <td>UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>467 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>523 MB/s</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>458 MB/s</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>334 MB/s</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>407 MB/s</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>330 MB/s</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>charset</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>50.1 MB/s ±3.3% &#128315;6.67x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>72.4 MB/s ±2% &#128315;5.62x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>77.2 MB/s ±0.8% &#128315;4.28x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Latin-1 / ISO-8859-1</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.41 GB/s</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.8 GB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.42 GB/s</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████░░░░░</code> <br> <small>961 MB/s ±1.7% &#128315;1.46x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>1.1 GB/s ±1.5% &#128315;1.63x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>865 MB/s ±2.5% &#128315;1.64x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ASCII</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.39 GB/s</b> ±4.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.78 GB/s</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.4 GB/s</b> ±3.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████░░░░░</code> <br> <small>956 MB/s ±2.2% &#128315;1.45x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>1.1 GB/s ±1.7% &#128315;1.62x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>866 MB/s ±1.8% &#128315;1.61x</small></td>
  </tr>
</tbody>
</table>

> **Geomean vs baseline:** base_codecs 10.14x slower (14 cells) · dart:convert 1.73x slower (15 cells)

### Decoding

<table>
<thead>
  <tr>
    <th>Codec</th>
    <th>Library</th>
    <th>1 MiB message</th>
    <th>1 KiB message</th>
    <th>32 B message</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td>Base-2</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>237 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>251 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>242 MB/s</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>545 MB/s</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>665 MB/s</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>561 MB/s</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>382 MB/s</b> ±2.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>447 MB/s</b> ±5.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>374 MB/s</b> ±34.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>96.8 MB/s ±2.1% &#128315;3.94x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>187 MB/s ±1.2% &#128315;2.38x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>159 MB/s ±25.3% &#128315;2.35x</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>32.8 MB/s ±2.5% &#128315;11.63x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>42.5 MB/s ±8.3% &#128315;10.5x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>40.3 MB/s ±64.7% &#128315;9.29x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>32.7 MB/s ±5.8% &#128315;11.66x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>38.7 MB/s ±1.8% &#128315;11.55x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>36.8 MB/s ±61.1% &#128315;10.19x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>465 MB/s</b> ±50.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>525 MB/s</b> ±39.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>410 MB/s</b> ±36.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.2 MB/s ±37.2% &#128315;20.06x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>26.5 MB/s ±20% &#128315;19.82x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>28.9 MB/s ±30.1% &#128315;14.18x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>11.7 MB/s ±52.2% &#128315;39.77x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>16.8 MB/s ±25.3% &#128315;31.22x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.4 MB/s ±27.4% &#128315;30.51x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>55.4 MB/s</b> ±29.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>220 MB/s</b> ±44% &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt + pointycastle</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.69 MB/s ±27.9% &#128315;20.6x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>6.57 MB/s ±31.5% &#128315;33.56x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>469 MB/s</b> ±49.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>675 MB/s</b> ±4.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>599 MB/s</b> ±6.9% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>62.9 MB/s</b> ±2.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>283 MB/s</b> ±5.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>314 kB/s ±2% &#128315;200.36x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>8.54 MB/s ±2.7% &#128315;33.21x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>64.2 MB/s</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>288 MB/s</b> ±3% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>688 kB/s ±2.3% &#128315;93.28x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.3 MB/s ±2.3% &#128315;12.93x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>659 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>738 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>631 MB/s</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>276 MB/s ±3% &#128315;2.39x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>293 MB/s ±3.6% &#128315;2.52x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>239 MB/s ±1.4% &#128315;2.64x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>695 MB/s</b> ±12.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>685 MB/s</b> ±28.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>480 MB/s</b> ±23.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.89 MB/s ±20.6% &#128315;141.9x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.36 MB/s ±20.9% &#128315;127.73x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.77 MB/s ±20.1% &#128315;100.54x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>664 MB/s</b> ±15.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>733 MB/s</b> ±18.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>587 MB/s</b> ±3.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>6.39 MB/s ±13.4% &#128315;103.93x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>6.43 MB/s ±13.4% &#128315;114.05x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>6.41 MB/s ±3.7% &#128315;91.61x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>99.5 MB/s</b> ±3.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>132 MB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>102 MB/s</b> ±6.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>81 MB/s</b> ±3.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>85.7 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>88.3 MB/s</b> ±1.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>74.8 MB/s</b> ±5.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>78.9 MB/s</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>63.2 MB/s</b> ±3.7% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>218 MB/s</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>232 MB/s</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>194 MB/s</b> ±1.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>28.3 MB/s ±2.1% &#128315;7.7x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>58.8 MB/s ±1.1% &#128315;3.95x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>53 MB/s ±0.6% &#128315;3.67x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>290 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>323 MB/s</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>261 MB/s</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>171 MB/s</b> ±3.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>185 MB/s</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small>151 MB/s ±7.5%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████████░</code> <br> <small>163 MB/s ±1.5% &#128315;1.05x</small></td>
    <td><code>██████████████░░</code> <br> <small>167 MB/s ±1.1% &#128315;1.11x</small></td>
    <td><code>████████████████</code> <br> <small><b>152 MB/s</b> ±8.1% &#128314;1x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small>3.22 GB/s ±16.7%</small></td>
    <td><code>████████████████</code> <br> <small><b>12.1 GB/s</b> ±1% &#127775;</small></td>
    <td><code>███████████████░</code> <br> <small>1.33 GB/s ±0.8%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████████</code> <br> <small><b>3.26 GB/s</b> ±5.4% &#128314;1.01x</small></td>
    <td><code>███████████████░</code> <br> <small>11 GB/s ±3.4% &#128315;1.1x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.42 GB/s</b> ±0.6% &#128314;1.07x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (Latin-1)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>668 MB/s</b> ±5.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>882 MB/s</b> ±6.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small>408 MB/s ±1.5%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████░░░░░░</code> <br> <small>404 MB/s ±1.1% &#128315;1.65x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>455 MB/s ±1.4% &#128315;1.94x</small></td>
    <td><code>████████████████</code> <br> <small><b>412 MB/s</b> ±1% &#128314;1.01x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (Cyrillic)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>243 MB/s</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>261 MB/s</b> ±6.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small>201 MB/s ±1.9%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████████░░</code> <br> <small>217 MB/s ±2.3% &#128315;1.12x</small></td>
    <td><code>██████████████░░</code> <br> <small>228 MB/s ±7.6% &#128315;1.15x</small></td>
    <td><code>████████████████</code> <br> <small><b>203 MB/s</b> ±1.7% &#128314;1.01x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (CJK)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>210 MB/s</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>223 MB/s</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small>140 MB/s ±2.3%</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████░░░░</code> <br> <small>153 MB/s ±1% &#128315;1.37x</small></td>
    <td><code>████████████░░░░</code> <br> <small>161 MB/s ±1.8% &#128315;1.38x</small></td>
    <td><code>████████████████</code> <br> <small><b>140 MB/s</b> ±2.8% &#128314;1.01x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>192 MB/s</b> ±3.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>212 MB/s</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>139 MB/s</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>charset</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.7 MB/s ±3.2% &#128315;13.96x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>25.1 MB/s ±1.4% &#128315;8.41x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>21.9 MB/s ±1% &#128315;6.34x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>179 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>194 MB/s</b> ±28.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>133 MB/s</b> ±9.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>charset</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>34.7 MB/s ±2.3% &#128315;5.16x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>41.7 MB/s ±11.4% &#128315;4.67x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>37 MB/s ±7.7% &#128315;3.6x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Latin-1 / ISO-8859-1</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.72 GB/s</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>22.7 GB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.36 GB/s</b> ±1.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>405 MB/s ±2.7% &#128315;9.18x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>445 MB/s ±0.9% &#128315;51.02x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>343 MB/s ±1.4% &#128315;6.89x</small></td>
  </tr>
  <tr>
    <td rowspan="2">ASCII</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.82 GB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.19 GB/s</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.27 GB/s</b> ±1.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>406 MB/s ±2% &#128315;6.96x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>448 MB/s ±0.3% &#128315;13.84x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>344 MB/s ±0.8% &#128315;3.7x</small></td>
  </tr>
</tbody>
</table>

> **Geomean vs baseline:** base_codecs 43.4x slower (14 cells) · dart:convert 2.2x slower (24 cells) · charset 6.33x slower (6 cells)

> **Warning:** "Base-32 / base_codecs" varied by ±12% between batches in "32 B message": the machine was busy. Close other programs and run again.

### BigInt

<table>
<thead>
  <tr>
    <th>Codec</th>
    <th>Library</th>
    <th>4 KiB message</th>
    <th>256 B message</th>
    <th>32 B message</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td rowspan="3">bytes → BigInt</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>63 MB/s</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>72.4 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>85.1 MB/s</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>hex + BigInt.parse</td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>24.5 MB/s ±4.8% &#128315;2.57x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>24.4 MB/s ±1.5% &#128315;2.96x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>12.7 MB/s ±1% &#128315;6.67x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.6 MB/s ±0.7% &#128315;39.36x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>13.6 MB/s ±0.5% &#128315;5.33x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>24 MB/s ±0.5% &#128315;3.55x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BigInt → bytes</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>117 MB/s</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>131 MB/s</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>140 MB/s</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>toRadixString + fromHex</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>18.2 MB/s ±1.4% &#128315;6.42x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>18.2 MB/s ±0.6% &#128315;7.23x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>16.9 MB/s ±1% &#128315;8.27x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.92 MB/s ±0.6% &#128315;23.77x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>27.2 MB/s ±0.4% &#128315;4.84x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>37.5 MB/s ±0.4% &#128315;3.74x</small></td>
  </tr>
</tbody>
</table>

> **Geomean vs baseline:** pointycastle 8.27x slower (6 cells)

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
    <td><code>████████████████</code> <br> <small><b>131 MB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>176 MB/s</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>toCrypt</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>85.9 MB/s</b> ±3.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>150 MB/s</b> ±1.1% &#127775;</small></td>
  </tr>
</tbody>
</table>

> Measured on 16 logical processors; windows "Windows 10 Pro for Workstations" 10.0 (Build 19045); Dart 3.14.3 (stable) (Tue Dec 8 00:01:08 2026 -0800) on "windows_x64", AOT; peak memory 240 MiB
