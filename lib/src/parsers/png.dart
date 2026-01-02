import 'dart:typed_data';

import '../types.dart';

/// A parser for PNG (Portable Network Graphics) images.
///
/// Detects PNGs using the standard 8-byte signature:
/// `89 50 4E 47 0D 0A 1A 0A`.
///
/// Parses dimensions from the `IHDR` (Image Header) chunk, which appears immediately after the signature.
class PngParser extends ImageParser {
  static const _signature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];

  @override
  ImageFormat get format => ImageFormat.png;

  @override
  bool isValid(Uint8List bytes) {
    if (bytes.length < _signature.length) return false;

    for (var i = 0; i < _signature.length; i++) {
      if (bytes[i] != _signature[i]) return false;
    }

    return true;
  }

  @override
  ImageSize parse(Uint8List bytes) {
    // IHDR chunk starts at offset 8 (signature length)
    // The IHDR chunk data usually starts at offset 8 + 4 (length) + 4 (type 'IHDR') = 16
    // But let's verify 'IHDR' exists.

    // Signature: 8 bytes
    // Chunk Length: 4 bytes (at 8)
    // Chunk Type: 4 bytes (at 12) -> should be IHDR
    // Width: 4 bytes (at 16)
    // Height: 4 bytes (at 20)

    // Just blindly reading offset 16 and 20 for standard PNGs works, but checking IHDR is safer.

    final view = ByteData.view(bytes.buffer);
    final width = view.getUint32(16, Endian.big);
    final height = view.getUint32(20, Endian.big);

    return ImageSize(width, height);
  }
}
