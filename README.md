# GhostPixel

<p align="center">
  <img src="assets/logo.svg" alt="GhostPixel Logo" width="180">
</p>

<h1 align="center">GhostPixel</h1>

<p align="center">
  <strong>Low-Level Steganography & Cryptographic Vault</strong>
  <br>
  x86 Assembly (MASM) · Irvine32 · 24-bit BMP · LSB Steganography
</p>

<p align="center">
  <a href="https://sanafatima99.github.io/ghostpixel-crptography/">Live Demo</a>
  ·
  <a href="https://github.com/SanaFatima99">GitHub Profile</a>
</p>

---

## Overview

**GhostPixel** is an image-based steganography and encryption project that demonstrates how digital information can be secured and concealed within ordinary image files.

Developed in **32-bit x86 Assembly using MASM and the Irvine32 library**, GhostPixel encrypts printable ASCII messages and embeds the resulting data into the pixel bytes of uncompressed 24-bit BMP images using the **Least Significant Bit (LSB)** technique.

The system combines 7-bit ASCII packing, passphrase-derived DJB2 hashing, a custom XOR/ROL encryption algorithm, frame validation, and coprime-stride traversal to manage the embedding and extraction process.

Its extraction pipeline reverses these operations, validates the embedded frame, checks data integrity, and reconstructs the original message when the correct passphrase is provided.

## Key Features

- **Interactive Console Dashboard:** Four-panel interface for accessing the main project operations.
- **Encryption & Decryption:** Passphrase-based custom XOR/ROL cipher with an LCG-generated key stream.
- **LSB Steganography:** Conceals encrypted message bits within BMP pixel data.
- **7-Bit ASCII Packing:** Reduces message storage requirements by packing printable ASCII characters into 7-bit values.
- **BMP Validation:** Inspects image headers, checks supported formats, and verifies embedding capacity.
- **Frame Identification:** Uses a `GHPX` signature, message length, and checksum for frame validation.
- **Coprime-Stride Traversal:** Selects pixel-byte positions without repeating a position within a traversal cycle.
- **Passphrase Protection:** Uses hidden passphrase input and clears sensitive working buffers from RAM after use.
- **Pixel Comparison:** Provides before-and-after pixel inspection using Irvine32's `DumpMem`.
- **Browser-Based Demo:** Allows users to explore the core functionality without configuring the Assembly development environment.
- **Bridge Mode:** Reads job instructions from `gp_job.txt` and writes results to `gp_result.bin`.

## Live Demonstration

**Try GhostPixel:**  
https://sanafatima99.github.io/ghostpixel-crptography/

### How to Use

1. Load a supported, unmodified BMP image.
2. Enter a printable ASCII message.
3. Provide a passphrase.
4. Encrypt the message and embed it into the image.
5. Download the generated `ghostpixel_output.bmp`.
6. Load the resulting image and extract the hidden message using the same passphrase.
7. Test extraction with an incorrect passphrase or an image without an embedded GhostPixel frame.

The supplied demonstration stego image uses the passphrase `GhostPixelDemo`.

## System Architecture & Workflow

GhostPixel follows a structured processing pipeline:

### 1. Image Validation

The program checks the BMP file structure before processing. It verifies:

- BMP signature (`BM`).
- Supported image dimensions.
- 24-bit color depth.
- Uncompressed image format.
- Pixel-data boundaries and available capacity.

### 2. Message Packing

Each printable ASCII character is represented using 7 bits instead of the standard 8-bit storage.

For example:

`2,000 characters = 1,750 packed bytes`

### 3. Frame Construction

An 8-byte header is added before the packed message.

| Byte Range | Description |
|---|---|
| 0–3 | `GHPX` frame signature |
| 4–5 | Message length (little-endian WORD) |
| 6–7 | Fletcher-style checksum of packed plaintext |
| 8 onwards | Packed message payload |

### 4. Passphrase Hashing

The passphrase is processed using the DJB2 hashing algorithm.

```text
hash = 5381

hash = hash * 33 + character
```

The resulting hash initializes the encryption key stream.

### 5. Encryption

The frame is encrypted using a custom XOR/ROL cipher and a Linear Congruential Generator (LCG).

```text
state  = state * 1664525 + 1013904223
key    = top byte of state
cipher = ROL(plain XOR key, (index MOD 7) + 1)
```

### 6. Pixel Traversal

A starting position and a coprime stride are derived to distribute embedded bits across the available pixel-byte positions.

### 7. LSB Embedding

Each encrypted data bit is stored in the least significant bit of a selected pixel byte.

This limits the direct change to an individual modified byte to at most one.

### 8. Extraction & Decryption

The extraction process reverses the embedding and encryption pipeline:

- Reads the embedded frame.
- Identifies and validates the `GHPX` signature.
- Recovers the encrypted payload.
- Decrypts the data using the supplied passphrase.
- Verifies the checksum.
- Unpacks the original 7-bit ASCII message.

## Supported Specifications

| Component | Supported Limit |
|---|---|
| Image Format | Uncompressed 24-bit BMP |
| Width | Positive and divisible by 4 |
| Height | Non-zero, positive or negative |
| Maximum File Size | 390 KiB |
| Message Length | 1–2,000 printable ASCII characters |
| Passphrase Length | 1–64 printable ASCII characters |
| Embedding Method | Least Significant Bit (LSB) |
| Architecture | 32-bit x86 |
| Assembly Environment | MASM + Irvine32 |

**Embedding Capacity:**

```text
Capacity = floor(width × height × 3 / 8)
```

The calculated capacity is in bytes and includes the 8-byte frame header.

## Assembly Development Setup

### Requirements

- Windows operating system
- Visual Studio with MASM support
- Irvine32 library
- Win32 / x86 build configuration

> Note: Irvine32 is designed for 32-bit x86 projects and does not link directly with x64 configurations.

### Build Instructions

1. Open Visual Studio.
2. Create an Empty Project named `GhostPixel`.
3. Select the **Win32 / x86** platform.
4. Enable MASM through **Project → Build Dependencies → Build Customizations**.
5. Add `src/GhostPixel.asm` to the project.
6. Configure the Irvine32 include and library directories.
7. Add `Irvine32.lib` under **Linker → Input → Additional Dependencies**.
8. Set the subsystem to Console.
9. Build and run using `Ctrl + F5`.

The processed image is saved as:

```text
ghostpixel_output.bmp
```

The original input image remains unchanged.

## Project Structure

```text
GhostPixel/
│
├── index.html
│
├── assets/
│   ├── CSS
│   ├── JavaScript
│   └── icons
│
├── src/
│   └── GhostPixel.asm
│
├── docs/
│   ├── architecture
│   ├── algorithm
│   ├── proposal
│   └── testing
│
├── tests/
│   └── ghostpixel-core.test.mjs
│
├── verification/
│   └── ghostpixel_reference.py
│
├── .github/
│   └── workflows/
│
├── CHANGELOG.md
├── CONTRIBUTING.md
└── SECURITY.md
```

## Testing & Verification

The browser implementation includes automated tests and a Python reference implementation for algorithm verification.

Run the browser-core tests:

```bash
node --test tests/ghostpixel-core.test.mjs
```

Run the Python reference verification:

```bash
python3 verification/ghostpixel_reference.py
```

The Assembly implementation should additionally be built and tested in Visual Studio with the Irvine32 library.

## Limitations & Security Considerations

GhostPixel is an educational demonstration of low-level encryption and image steganography.

- Its custom XOR/ROL cipher is not a replacement for established encryption standards such as AES.
- DJB2 is a hash function, not a secure password-based key-derivation function.
- LSB embedding does not guarantee undetectability; statistical steganalysis may identify modified images.
- Image conversion, compression, or editing may destroy the embedded information.
- The project supports only its specified BMP format and input limits.

## Learning Outcomes

This project demonstrates practical applications of:

- Low-level x86 Assembly programming.
- Memory management and buffer handling.
- Bitwise operations and data manipulation.
- File handling and BMP structure analysis.
- Hashing and custom encryption logic.
- Data packing and unpacking.
- Array traversal and modular arithmetic.
- Steganography and data-integrity validation.

## Author

**Sana Fatima**

GitHub: [@SanaFatima99](https://github.com/SanaFatima99)

---

<p align="center">
  <strong>GhostPixel — Secure the Message. Hide the Presence.</strong>
</p>
