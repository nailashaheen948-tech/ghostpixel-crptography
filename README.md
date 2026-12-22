
# GhostPixel

![GhostPixel logo](assets/logo.svg)

**Low-Level Steganography & Cryptographic Vault**  
x86 MASM · Irvine32 · 24-bit BMP · LSB Embedding

**Live Demo:** https://sanafatima99.github.io/ghostpixel-crptography/

GhostPixel hides an encrypted ASCII message inside the pixel data of an uncompressed 24-bit BMP image. It is written in 32-bit x86 Assembly (MASM + Irvine32) and combines 7-bit ASCII packing, a passphrase-derived DJB2 hash, an XOR/ROL cipher, frame validation and coprime-stride LSB embedding.

Extraction reverses the pipeline, validates the frame, verifies the checksum and recovers the message.

## Features

- Interactive four-panel console dashboard
- Bridge mode: reads `gp_job.txt` and writes `gp_result.bin`
- BMP header inspection, validation and capacity check
- Hidden passphrase input and RAM buffer wiping
- 7-bit packing (2,000 characters become 1,750 bytes)
- `GHPX` frame signature, message length and checksum
- LSB embedding and extraction
- Before/after pixel comparison with `DumpMem`
- Browser demo that needs no Windows Assembly setup

## Live Demo

1. Load a clean BMP sample.
2. Enter an ASCII message and passphrase.
3. Encrypt and hide the message.
4. Download `ghostpixel_output.bmp`.
5. Extract the message with the same passphrase.
6. Try a wrong passphrase or a clean image to see it rejected.

The supplied demo stego image uses the passphrase `GhostPixelDemo`.

## Assembly Quick Start

**Requirements:** Windows, Visual Studio with MASM, the Irvine32 library, Win32 / x86 configuration (Irvine32 does not link into x64).

1. Create a Visual Studio Empty Project named `GhostPixel`.
2. Select the **Win32 / x86** platform.
3. Enable MASM under **Project → Build Dependencies → Build Customizations**.
4. Add `src/GhostPixel.asm` to the project.
5. Configure the Irvine32 include and library directories.
6. Add `Irvine32.lib` under **Linker → Input → Additional Dependencies**.
7. Set the subsystem to Console, then press `Ctrl + F5`.

The output is saved as `ghostpixel_output.bmp`. The input image is not modified.

## Supported Scope

| Item | Limit |
|---|---|
| Image format | Uncompressed 24-bit BMP |
| Width | Positive, divisible by 4 |
| Height | Non-zero (positive or negative) |
| File size | Up to 390 KiB |
| Message | 1 to 2,000 printable ASCII characters |
| Passphrase | 1 to 64 printable ASCII characters |

JPEG, PNG, compressed BMP, AES/RSA, file hiding and splitting across images are out of scope.

## How It Works

1. **Validate:** check the `BM` signature, headers, 24-bit depth, no compression and data bounds.
2. **Pack:** store each character in 7 bits.
3. **Frame:** add an 8-byte header.

   | Bytes | Contents |
   |---|---|
   | 0–3 | `GHPX` signature |
   | 4–5 | Message length (little-endian WORD) |
   | 6–7 | Fletcher-style checksum of the packed plaintext |
   | 8+ | Packed message |

4. **Hash:** DJB2 (`hash = hash * 33 + character`, starting at 5381).
5. **Encrypt:** the whole frame is encrypted with an LCG key stream.

   ```text
   state  = state * 1664525 + 1013904223
   key    = top byte of state
   cipher = ROL(plain XOR key, (index MOD 7) + 1)
   ```

6. **Traverse:** derive a start position and a stride coprime to the pixel byte count, so no byte repeats within a cycle.
7. **Embed:** write one bit into each selected byte's least significant bit, so a byte changes by at most 1.
8. **Extract:** read and validate the header first, then decrypt the payload, verify the checksum and unpack.

Capacity is `floor(width * height * 3 / 8)` bytes, including the 8-byte header.

## Repository Structure

```text
├── index.html
├── assets/          # CSS, JavaScript and icons
├── src/             # GhostPixel.asm
├── docs/            # Architecture, algorithm, proposal, testing
├── tests/           # Browser-core tests
├── verification/    # Python reference check
├── .github/         # CI workflow
├── CHANGELOG.md
├── CONTRIBUTING.md
└── SECURITY.md
```

## Verification

```bash
node --test tests/ghostpixel-core.test.mjs
python3 verification/ghostpixel_reference.py
```

The Assembly build should also be tested in Visual Studio with Irvine32.

## Security and Limitations

This is an educational project. The XOR/ROL cipher is custom and is not a replacement for AES, authenticated encryption or a proper key-derivation function. LSB steganography can be detected by steganalysis tools.

## Author

**Sana Fatima** · GitHub: [@SanaFatima99](https://github.com/SanaFatima99)
