import 'dart:typed_data';

import '../types.dart';

/// A parser for GIF (Graphics Interchange Format) images.
///
/// Detects GIFs starting with `GIF87a` or `GIF89a`.
///
/// Parses dimensions from the Logical Screen Descriptor block, which follows the header (first 6 bytes).
class GifParser extends ImageParser {
  static const _gif87a = [0x47, 0x49, 0x46, 0x38, 0x37, 0x61]; // GIF87a
  static const _gif89a = [0x47, 0x49, 0x46, 0x38, 0x39, 0x61]; // GIF89a

  @override
  ImageFormat get format => ImageFormat.gif;

  @override
  bool isValid(Uint8List bytes) {
    if (bytes.length < 6) return false;

    // Check first 3 bytes 'GIF'
    if (bytes[0] != 0x47 || bytes[1] != 0x49 || bytes[2] != 0x46) return false;

    return true;
  }

  @override
  ImageSize parse(Uint8List bytes) {
    final view = ByteData.view(bytes.buffer);
    final width = view.getUint16(6, Endian.little);
    final height = view.getUint16(8, Endian.little);

    return ImageSize(width, height);
  }
}
