# GhostPixel

![GhostPixel logo](assets/logo.svg)

**Low-Level Steganography & Cryptographic Vault**  
x86 MASM · Irvine32 · 24-bit BMP · LSB Embedding

**Live Demo:** https://solohackerzorg.github.io/ghostpixel/

GhostPixel is a low-level steganography project that hides an encrypted ASCII message inside the pixel data of an uncompressed 24-bit BMP image.

The project is implemented in 32-bit x86 Assembly using MASM and the Irvine32 library. It combines 7-bit ASCII packing, a passphrase-derived DJB2 hash, an XOR/ROL cipher, frame validation, and a coprime-stride LSB embedding algorithm.

The extraction process reverses the complete pipeline, validates the embedded frame, verifies its checksum, and recovers the original message.

The Assembly implementation supports two execution modes:

- **Console Mode:** An interactive four-panel dashboard for embedding, extraction, BMP inspection, and memory comparison.
- **Bridge Mode:** Reads a job from `gp_job.txt`, executes the same Assembly core, and writes structured results to `gp_result.bin`.

The live browser workspace provides a demonstration of the algorithm without requiring a Windows Assembly environment.

---

## What Is Included

- Complete 32-bit MASM/Irvine32 Assembly implementation.
- Four-panel interactive console dashboard.
- BMP header inspection using a packed MASM `STRUCT`.
- BMP validation and capacity calculation.
- Hidden passphrase input with `*` echo.
- Passphrase hashing and RAM buffer wiping.
- 7-bit ASCII packing: 2,000 characters become 1,750 bytes.
- DJB2 passphrase hashing.
- LCG-derived XOR/ROL encryption and ROR/XOR decryption.
- Passphrase-derived start position and coprime embedding stride.
- `GHPX` frame signature, message length, and checksum validation.
- LSB embedding and extraction.
- Capacity verification before modifying pixel data.
- Before/after pixel snapshots and `DumpMem` memory comparison.
- Progress bar, telemetry, operation log, and hexadecimal memory monitor.
- Console and file I/O using Irvine32.
- Batch processing through `gp_job.txt` and `gp_result.bin`.
- Browser demonstration workspace.
- Architecture, algorithm, testing, and security documentation.

---

## Live Demonstration

Open the [GhostPixel Live Workspace](https://solohackerzorg.github.io/ghostpixel/).

The browser demonstration allows you to:

1. Load a clean BMP sample.
2. Enter an ASCII message and passphrase.
3. Encrypt and hide the message.
4. Download the generated `ghostpixel_output.bmp`.
5. Extract and decrypt the message using the same passphrase.
6. Test extraction with an incorrect passphrase.
7. Verify that a clean image without a GhostPixel frame is rejected.

The supplied demo stego image uses the passphrase `GhostPixelDemo`.

Its embedded message is:

> GhostPixel hides this message inside the pixels.

---

## Assembly Quick Start

GhostPixel is a **32-bit x86 Assembly program**. Irvine32 does not link into an x64 target.

### Requirements

- Windows
- Visual Studio
- MASM build customization
- Irvine32 library
- Win32 / x86 configuration

### Setup

1. Install Irvine32 and locate `Irvine32.inc` and `Irvine32.lib`.
2. Create a Visual Studio Empty Project named `GhostPixel`.
3. Select the **Win32 / x86** platform.
4. Enable MASM under **Project → Build Dependencies → Build Customizations**.
5. Add `GhostPixel.asm` to the project.
6. Configure Irvine32 include and library directories.
7. Add `Irvine32.lib` under **Linker → Input → Additional Dependencies**.
8. Set the subsystem to Console if it is not already selected.
9. Build and run using `Ctrl + F5`.

### Input and Output

The Assembly program accepts a BMP filename or path.

The embedding operation saves the modified image as:

```text
ghostpixel_output.bmp
```

The original input image is not modified.

The bridge mode uses:

```text
gp_job.txt
gp_result.bin
```

---

## Project Configuration

The Assembly source defines the following configuration constants:

| Constant | Value | Purpose |
|---|---:|---|
| `MAX_FILE_SIZE` | 399,360 bytes | Maximum carrier BMP size (390 KiB) |
| `MAX_MESSAGE` | 2,000 | Maximum ASCII message length |
| `MAX_PASSPHRASE` | 64 | Maximum passphrase length |
| `MAX_PACKED` | 1,750 | Maximum packed message size |
| `FRAME_HEADER` | 8 bytes | GhostPixel frame header |
| `MAX_FRAME` | 1,758 bytes | Maximum complete frame |
| `SNAPSHOT_COUNT` | 32 | Pixel snapshots for memory comparison |
| `MAX_JOB_SIZE` | 4,096 bytes | Maximum bridge job buffer |

These constants define the project's configured limits. Increasing a limit requires checking dependent buffer sizes, calculations, and validation logic as well.

---

## Supported Scope

### Supported

- Uncompressed 24-bit BMP images.
- Positive image width divisible by 4.
- Positive or negative non-zero image height.
- BMP files up to 390 KiB.
- Printable ASCII messages from 1 to 2,000 characters.
- Passphrases from 1 to 64 printable ASCII characters.
- BMP header parsing and validation.
- 7-bit ASCII packing.
- Passphrase-derived XOR + ROL encryption.
- LSB embedding and extraction.
- Coprime-stride pixel traversal.
- Capacity checks before embedding.
- Saving the result to a new BMP file.
- Console dashboard and bridge execution modes.

### Deliberately Out of Scope

- JPEG, PNG, and other image formats.
- Compressed BMP formats.
- AES, RSA, or production-grade encryption.
- Hiding arbitrary files or images.
- A windowed Assembly GUI.
- Guaranteed resistance to steganalysis.
- Splitting messages across multiple images.

---

## How It Works

### 1. BMP Validation

The program loads the BMP file into an Assembly memory buffer and validates its header before accessing pixel data.

The validation checks:

- BMP signature: `BM` (`4D42h`).
- Header file size against the actual file size.
- DIB header size of at least 40 bytes.
- One colour plane.
- 24 bits per pixel.
- Zero compression (`BI_RGB`).
- Positive width divisible by 4.
- Non-zero height, including top-down BMP support.
- Pixel data offset and pixel-data bounds.
- Maximum file-size restrictions.

The project requires the image width to be divisible by 4. For a 24-bit BMP, this ensures each row's pixel data has no additional padding bytes.

### 2. Capacity Calculation

Each pixel component occupies one byte. GhostPixel uses the least significant bit of each pixel byte to store one frame bit.

```text
pixelBytes    = width * height * 3
capacityBytes = floor(pixelBytes / 8)

packedBytes   = ceil(messageCharacters * 7 / 8)
frameBytes    = FRAME_HEADER + packedBytes
```

The eight-byte frame header is reserved before calculating the usable message capacity.

For a 128 × 128 image:

```text
pixelBytes    = 128 * 128 * 3 = 49,152
capacityBytes = 49,152 / 8    = 6,144

capacityChars = floor((6,144 - 8) * 8 / 7)
              = 7,012
```

Although the theoretical capacity is 7,012 characters, the Assembly program enforces its configured maximum of 2,000 characters.

### 3. Seven-Bit ASCII Packing

Standard ASCII characters can be represented using seven bits.

GhostPixel packs seven-bit character values into a continuous bit stream to reduce the message storage requirement.

```text
packedBytes = ceil(messageCharacters * 7 / 8)
```

For the maximum message:

```text
2,000 characters × 7 bits = 14,000 bits

14,000 / 8 = 1,750 bytes
```

The `PackMessage` procedure performs the packing, while `UnpackMessage` reconstructs the original characters.

### 4. Frame Format

Each message is wrapped in an eight-byte frame header followed by its packed payload.

| Bytes | Contents |
|---|---|
| 0–3 | `GHPX` signature |
| 4–5 | Original message length, little-endian WORD |
| 6–7 | Fletcher-style checksum |
| 8 onwards | Seven-bit packed message |

The complete frame, including the header, is encrypted before embedding.

The checksum is calculated over the packed plaintext and verified during extraction.

### 5. Passphrase Hashing

GhostPixel uses the DJB2 hashing algorithm to derive a 32-bit value from the passphrase.

```text
hash = 5381

hash = hash * 33 + character
```

The Assembly implementation uses bitwise shifting and addition to perform the multiplication by 33.

After hashing, the passphrase buffer is cleared from memory.

### 6. Encryption and Decryption

The project uses a custom educational XOR/ROL cipher with an LCG-derived key stream.

The initial state is derived from the passphrase hash.

The key stream follows:

```text
state = state * 1,664,525 + 1,013,904,223
key   = top byte of state
```

Encryption:

```text
cipherByte = ROL(plainByte XOR key, (index MOD 7) + 1)
```

Decryption reverses the operations:

```text
plainByte = ROR(cipherByte, (index MOD 7) + 1) XOR key
```

The same key-stream sequence and byte index continue from the frame header into the payload.

### 7. Passphrase-Derived Stride

GhostPixel does not embed bits sequentially.

Instead, it derives a starting position and stride from the passphrase hash.

For `N` pixel bytes, the stride is adjusted until:

```text
GCD(stride, N) = 1
```

A stride coprime to the pixel-array size allows traversal through every position without repeating a byte before the sequence completes its cycle.

The `GreatestCommonDivisor`, `DeriveStrideAndStart`, and `AdvancePosition` procedures implement this traversal.

### 8. LSB Embedding

Each encrypted frame bit is inserted into the least significant bit of a selected pixel byte.

The Assembly operation is:

```asm
movzx eax, BYTE PTR [esi]
mov  edx, eax
and  edx, 0FEh
or   edx, ebx
mov  [esi], dl
```

The `AND` operation clears the original least significant bit, and `OR` inserts the hidden bit.

Only the selected bit can change. Therefore, a modified pixel component changes by at most one.

The BMP header and image dimensions remain unchanged.

### 9. Safe Extraction

Extraction follows the reverse process:

1. Derive the passphrase hash.
2. Derive the same starting position and stride.
3. Extract the first eight encrypted frame bytes.
4. Decrypt the header.
5. Validate the `GHPX` signature.
6. Validate the message length and capacity.
7. Extract the remaining encrypted payload.
8. Decrypt the payload.
9. Verify the checksum.
10. Unpack the seven-bit ASCII data.
11. Validate the printable ASCII range.
12. Recover the original message.

An incorrect passphrase should result in failed frame validation or checksum verification rather than a successful message recovery.

---

## Assembly Architecture

The project is organized around modular Assembly procedures.

Important procedures include:

| Procedure | Responsibility |
|---|---|
| `main` | Program entry point and mode selection |
| `TryRunBatchJob` | Checks and executes bridge jobs |
| `ValidateBMP` | Validates BMP headers and image boundaries |
| `HashPassphraseAndWipe` | Calculates the DJB2 hash and clears the passphrase buffer |
| `ComputeFrameLengths` | Calculates packed, frame, and bit lengths |
| `PackMessage` | Packs ASCII characters into seven-bit data |
| `UnpackMessage` | Reconstructs the original ASCII message |
| `ChecksumData` | Calculates the frame checksum |
| `BuildFrame` | Creates the GhostPixel frame |
| `ResetCrypto` | Initializes the encryption state |
| `NextKeyByte` | Generates the next key-stream byte |
| `EncryptBytes` | Encrypts frame bytes |
| `DecryptBytes` | Decrypts frame bytes |
| `GreatestCommonDivisor` | Calculates the GCD |
| `DeriveStrideAndStart` | Calculates embedding traversal parameters |
| `EmbedFrameBits` | Embeds encrypted frame bits |
| `ExtractBits` | Extracts hidden bits |
| `RunEmbedCore` | Executes the embedding pipeline |
| `RunExtractCore` | Executes the extraction pipeline |
| `WriteBatchResult` | Writes structured bridge results |

The implementation uses registers, pointers, arrays, stack operations, bitwise instructions, and Irvine32 procedures for low-level processing and file operations.

---

## Console Dashboard

The Assembly console interface contains four main panels:

- **Operations:** Embedding, extraction, BMP inspection, memory comparison, and help.
- **Telemetry:** File information, dimensions, capacity, frame size, and stride details.
- **Bit-Manipulation Log:** Displays operation progress and status.
- **Hex Memory Monitor:** Displays pixel snapshots and before/after memory comparisons.

The dashboard also includes a progress bar and operation status messages.

---

## Repository Structure

```text
ghostpixel/
├── index.html
├── assets/
│   ├── css/
│   │   └── styles.css
│   ├── favicon.svg
│   └── js/
│       ├── app.js
│       └── ghostpixel-core.js
├── src/
│   └── GhostPixel.asm
├── docs/
│   ├── ARCHITECTURE.md
│   ├── ALGORITHM.md
│   ├── PROPOSAL.md
│   └── TESTING.md
├── tests/
│   └── ghostpixel-core.test.mjs
├── verification/
│   ├── ghostpixel_reference.py
│   └── test_results.txt
├── .github/
│   └── workflows/
│       └── ci.yml
├── CHANGELOG.md
├── CONTRIBUTING.md
└── SECURITY.md
```

---

## Verification

Run the browser-core tests:

```bash
node --test tests/ghostpixel-core.test.mjs
```

Run the independent Python reference verification:

```bash
python3 verification/ghostpixel_reference.py
```

The supplied verification suites cover:

- BMP header and capacity calculations.
- One-character and 2,000-character round trips.
- Punctuation handling.
- Wrong-passphrase rejection.
- Clean-image rejection.
- Over-capacity rejection.
- Unsupported BMP rejection.
- Coprime-stride uniqueness.
- Unchanged BMP headers.
- The ±1 pixel-byte modification limit.

The Assembly implementation should additionally be built and tested in Visual Studio using the Irvine32 toolchain.

---

## Security and Limitations

GhostPixel is an educational low-level implementation designed to demonstrate Assembly programming, bitwise operations, memory handling, file processing, and steganography.

Its XOR/ROL cipher is custom and is not a replacement for AES, authenticated encryption, or a proper password-based key-derivation function.

LSB steganography may also be detected by specialist steganalysis tools.

The project does not claim production-grade cryptographic security or guaranteed undetectability.

These limitations are intentionally documented as part of the project's scope.

---



GitHub: [@solohackerzorg](https://github.com/solohackerzorg)
