# Module map

| File | Contents | Source |
| --- | --- | --- |
| `__init__.tg` | public names | - |
| `_bits.tg` | bit reader/writer, Huffman tree | written for this module |
| `_common.tg` | rate indices, codebook geometry | ISO/IEC 14496-3 |
| `_mdct.tg` | DCT-IV/FFT, sine and KBD windows | ISO/IEC 14496-3 |
| `_decode.tg` | AAC-LC decoder | ISO/IEC 14496-3 |
| `_encode.tg` | AAC-LC encoder and psychoacoustics | written for this module |
| `_pcm.tg` | float32 byte conversion | - |
| `_tables.tg` | Huffman codebooks, 44.1/48 kHz band offsets | generated from vo-aacenc `aacenc/src/aac_rom.c` (https://github.com/mstorsjo/vo-aacenc), Apache-2.0 |

No code from FFmpeg, FAAD, FDK-AAC or MPL projects was used. FFmpeg is used only as an external
test tool.
