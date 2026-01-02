import 'dart:typed_data';

import '../types.dart';

/// A parser for WebP images.
///
/// Detects WebP files by checking for the RIFF signature and 'WEBP' form type.
///
/// Supports parsing dimensions from:
/// - **VP8**: Lossy images.
/// - **VP8L**: Lossless images.
/// - **VP8X**: Extended format (animations, transparency, etc.).
class WebpParser extends ImageParser {
  static const _riff = [0x52, 0x49, 0x46, 0x46]; // RIFF
  static const _webp = [0x57, 0x45, 0x42, 0x50]; // WEBP
  static const _vp8_ = [0x56, 0x50, 0x38, 0x20]; // VP8
  static const _vp8l = [0x56, 0x50, 0x38, 0x4C]; // VP8L
  static const _vp8x = [0x56, 0x50, 0x38, 0x58]; // VP8X

  @override
  ImageFormat get format => ImageFormat.webp;

  @override
  bool isValid(Uint8List bytes) {
    if (bytes.length < 12) return false;

    for (var i = 0; i < 4; i++) {
      if (bytes[i] != _riff[i]) return false;
      if (bytes[i + 8] != _webp[i]) return false;
    }

    return true;
  }

  @override
  ImageSize parse(Uint8List bytes) {
    // Offset 12 should be the chunk type
    if (bytes.length < 16) throw Exception('Invalid WebP file');

    final view = ByteData.view(bytes.buffer);
    final chunkType = bytes.sublist(12, 16);

    // VP8 (Lossy)
    if (_matches(chunkType, _vp8_)) {
      // Check for start code: 0x9D 0x01 0x2A
      // Frame tag starts at offset 20 (12 + 4 'VP8 ' + 4 length)
      // Actually strictly:
      // RIFF (4) + Size (4) + WEBP (4) + VP8 (4) + Size (4) + payload
      // Payload:
      //   frame_tag (3 bytes)
      //   start_code 0x9D 0x01 0x2A (3 bytes at offset 3 of payload)
      //   width (2 bytes)
      //   height (2 bytes)

      // Offset of payload start = 20
      // Check start code at 20 + 3 = 23
      if (bytes[23] != 0x9D || bytes[24] != 0x01 || bytes[25] != 0x2A) {
        // Fallback or error?
      }

      final wRaw = view.getUint16(26, Endian.little);
      final hRaw = view.getUint16(28, Endian.little);

      // 14 bits only (scaling factor 00)
      final width = wRaw & 0x3FFF;
      final height = hRaw & 0x3FFF;

      return ImageSize(width, height);
    }

    // VP8L (Lossless)
    if (_matches(chunkType, _vp8l)) {
      // Payload starts at 20
      // signature 0x2F at 20
      if (bytes[20] != 0x2F) throw Exception('Invalid VP8L signature');

      // Next is 14 bits width, 14 bits height
      // Read 4 bytes at 21
      final b0 = bytes[21];
      final b1 = bytes[22];
      final b2 = bytes[23];
      final b3 = bytes[24];

      // width = 14 bits
      // height = 14 bits
      // alpha = 1 bit
      // version = 3 bits

      final long = (b3 << 24) | (b2 << 16) | (b1 << 8) | b0;
      final width = (long & 0x3FFF) + 1;
      final height = ((long >> 14) & 0x3FFF) + 1;

      return ImageSize(width, height);
    }

    // VP8X (Extended)
    if (_matches(chunkType, _vp8x)) {
      // Payload starts at 20
      // Flags (1 byte)
      // Reserved (3 bytes)
      // Canvas Width (3 bytes)
      // Canvas Height (3 bytes)

      // Width starts at 20 + 4 = 24
      final w1 = bytes[24];
      final w2 = bytes[25];
      final w3 = bytes[26];
      final width = (w3 << 16) | (w2 << 8) | w1;

      final h1 = bytes[27];
      final h2 = bytes[28];
      final h3 = bytes[29];
      final height = (h3 << 16) | (h2 << 8) | h1;

      return ImageSize(width + 1, height + 1);
    }

    throw Exception('Unsupported WebP chunk type');
  }

  bool _matches(List<int> a, List<int> b) {
    if (a.length != b.length) return false;

    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }

    return true;
  }
}
