# tigr_aac

AAC-LC encoder and decoder written in Tigr (ISO/IEC 14496-3), ADTS and raw frames,
44.1 / 48 kHz mono and stereo.

## Install

Not published yet: clone this repository and add it to the module path.

```powershell
daomai build app.tg --path E:\path\to\tigr_aac --release -o app.exe
```

## Quick start

```python
from aac import AacEncoder, AacDecoder
```

See [aac/docs/README.md](aac/docs/README.md) for the API, a runnable example and the limits.

## Test

```powershell
powershell -NoProfile -File tests\run_tests.ps1 -Ffmpeg C:\path\to\ffmpeg.exe
```

`tests/aac_cli.tg` encodes and decodes files (float32 little-endian PCM); `tests/snr.tg` compares two
PCM files.

## License

MIT, except `aac/_tables.tg` (Huffman and band tables from vo-aacenc), which is Apache-2.0: see
`aac/LICENSE-UPSTREAM`. AAC may be covered by patents; no patent license is granted by this code.
