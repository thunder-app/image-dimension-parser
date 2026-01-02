import 'dart:typed_data';

import '../types.dart';

/// A parser for JPEG (Joint Photographic Experts Group) images.
///
/// Detects valid JPEGs starting with the SOI marker (`0xFF 0xD8`).
///
/// Iterates through the file segments to find the Start Of Frame (SOF) markers:
/// - SOF0 (`0xC0`): Baseline DCT
/// - SOF2 (`0xC2`): Progressive DCT
///
/// Extracts height and width from the SOF segment structure.
class JpegParser extends ImageParser {
  @override
  ImageFormat get format => ImageFormat.jpeg;

  @override
  bool isValid(Uint8List bytes) {
    if (bytes.length < 2) return false;
    return bytes[0] == 0xFF && bytes[1] == 0xD8;
  }

  @override
  ImageSize parse(Uint8List bytes) {
    final view = ByteData.view(bytes.buffer);
    int offset = 2; // Start after SOI

    while (offset < bytes.length) {
      // Find next marker
      while (offset < bytes.length && bytes[offset] != 0xFF) {
        offset++;
      }

      if (offset >= bytes.length - 1) break;

      final marker = bytes[offset + 1];
      offset += 2;

      // SOF0 (0xC0) or SOF2 (0xC2)
      if (marker == 0xC0 || marker == 0xC2) {
        // Structure: Length (2), Precision (1), Height (2), Width (2)
        final height = view.getUint16(offset + 3, Endian.big);
        final width = view.getUint16(offset + 5, Endian.big);

        return ImageSize(width, height);
      } else {
        // Skip segment
        // Read segment length (2 bytes, big endian)
        if (offset + 2 > bytes.length) break;

        final length = view.getUint16(offset, Endian.big);
        // Length includes existing 2 bytes of length field
        offset += length;
      }
    }

    throw Exception('No SOF marker found in JPEG');
  }
}
