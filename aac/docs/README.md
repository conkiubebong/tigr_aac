# tigr_aac

## Contents
- [API](#api)
- [Example](#example)
- [Scope and limits](#scope-and-limits)

## API

PCM is `list[float]`, interleaved, nominal range [-1, 1] (float32 precision is preserved by
`pcm_from_f32le` / `pcm_to_f32le`). Bytes are `list[int]`.

| Call | Meaning |
| --- | --- |
| `AacEncoder(rate, channels, bitrate)` | rate 44100 or 48000, 1 or 2 channels, bits per second |
| `.encode(pcm)` / `.flush()` | streaming ADTS output, any chunk size |
| `.encode_frame(pcm)` / `.flush_frame()` | raw frames; input is exactly 1024 samples per channel. The first call returns empty; call `flush_frame` until it returns empty (two frames) |
| `.audio_specific_config()` | the 2-byte AudioSpecificConfig for raw frames |
| `AacDecoder().decode_adts(bytes)` | whole ADTS frames to PCM |
| `.configure(asc)` then `.decode_frame(raw)` | raw frames to PCM |

Use one object per stream and one API style (ADTS or raw) per encoder. Decoded output starts with
1024 samples of codec delay, which is not trimmed. Invalid input raises `ValueError`.

## Example

```python
import math
from aac import AacEncoder, AacDecoder

def main() -> None:
    pcm: list[float] = []
    for i in range(48000):
        pcm.append(0.5 * math.sin(2.0 * math.pi * 440.0 * float(i) / 48000.0))
    encoder: AacEncoder = AacEncoder(48000, 1, 128000)
    stream: list[int] = encoder.encode(pcm)
    tail: list[int] = encoder.flush()
    for i in range(len(tail)):
        stream.append(tail[i])
    decoder: AacDecoder = AacDecoder()
    back: list[float] = decoder.decode_adts(stream)
    print(len(stream), decoder.sample_rate, decoder.channels, len(back))

main()
```

Build natively (`daomai build app.tg --path <repo> --release -o app.exe`): the PCM byte helpers use
`mem`, and the codec is far too slow to be useful in the interpreter.

## Scope and limits

Encoder: AAC-LC, sine windows, long/start/short/stop switching, window grouping, M/S stereo,
CBR-like bit reservoir. No TNS, PNS, intensity stereo, pulse data or KBD windows.

Decoder: AAC-LC with all window sequences and shapes, sections, pulse data, TNS, M/S, intensity
stereo, PNS (own random generator, so noise bands are not sample-identical to other decoders),
DSE and FIL.

Unsupported: HE-AAC (SBR / PS; implicit SBR extension data is skipped and only the LC core is
decoded), Main / SSR / LTP / ER object types, sample rates other than 44.1 and 48 kHz, more than two
channels, CCE, LFE, PCE (channel configuration 0), 960-sample frames, LATM/LOAS, MP4 containers,
CRC checking. No threads. Tested on Windows x64 only.
