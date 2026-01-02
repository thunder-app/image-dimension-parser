import 'dart:typed_data';

import 'package:image_dimension_parser/image_dimension_parser.dart';

void main() {
  final parser = ImageDimensionParser();

  // Example: PNG Header
  final pngBytes = Uint8List.fromList([
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, // Signature
    0x00, 0x00, 0x00, 0x0D, // IHDR Length
    0x49, 0x48, 0x44, 0x52, // IHDR Type
    0x00, 0x00, 0x00, 0x64, // Width: 100
    0x00, 0x00, 0x00, 0xC8, // Height: 200
  ]);

  try {
    // 1. Detect Format
    final format = detectFormat(pngBytes);
    print('Detected Format: $format'); // Detected Format: ImageFormat.png

    // 2. Parse Dimensions
    final size = parser.parse(pngBytes);
    print('Image Size: $size'); // Image Size: ImageSize(width: 100, height: 200)

    print('Width: ${size.width}, Height: ${size.height}');
  } catch (e) {
    print('Error: $e');
  }

  // Example: Unsupported/Unknown
  final randomBytes = Uint8List.fromList([1, 2, 3, 4]);
  final unknownFormat = detectFormat(randomBytes);
  print('Unknown Format: $unknownFormat'); // Unknown Format: null
}
