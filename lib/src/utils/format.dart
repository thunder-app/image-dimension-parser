import 'dart:typed_data';

import '../parsers/avif.dart';
import '../parsers/gif.dart';
import '../parsers/jpeg.dart';
import '../parsers/png.dart';
import '../parsers/webp.dart';
import '../types.dart';

final _parsers = [JpegParser(), PngParser(), GifParser(), WebpParser(), AvifParser()];

/// Detects the [ImageFormat] of the given [bytes].
///
/// Iterates through supported parsers to find one that recognizes the image format.
/// returns the [ImageFormat] if found, otherwise returns null.
///
/// Example:
/// ```dart
/// final format = detectFormat(fileBytes);
/// print('Format: $format'); // ImageFormat.png
/// ```
ImageFormat? detectFormat(Uint8List bytes) {
  for (final parser in _parsers) {
    if (parser.isValid(bytes)) {
      return parser.format;
    }
  }
  return null;
}
