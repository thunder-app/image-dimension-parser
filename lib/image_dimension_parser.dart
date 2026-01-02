import 'dart:typed_data';

import 'src/parsers/avif.dart';
import 'src/parsers/gif.dart';
import 'src/parsers/jpeg.dart';
import 'src/parsers/png.dart';
import 'src/parsers/webp.dart';
import 'src/types.dart';

export 'src/types.dart';
export 'src/utils/format.dart';

/// A utility for parsing image dimensions from byte data.
///
/// This class supports detecting and parsing dimensions for multiple image formats
/// including JPEG, PNG, GIF, WebP, and AVIF. It delegates to specific [ImageParser]
/// implementations based on the input data.
class ImageDimensionParser {
  static final List<ImageParser> _parsers = [JpegParser(), PngParser(), GifParser(), WebpParser(), AvifParser()];

  /// Parses the image dimensions from the given [bytes].
  ///
  /// Iterates through supported parsers to find one that recognizes the image format.
  /// Once a valid parser is found, it extracts the dimensions.
  ///
  /// Throws an [UnsupportedError] if the image format is not supported
  /// or if the dimensions cannot be parsed by any registered parser.
  ///
  /// Example:
  /// ```dart
  /// final parser = ImageDimensionParser();
  /// final size = parser.parse(fileBytes);
  /// print('Size: ${size.width}x${size.height}');
  /// ```
  ImageSize parse(Uint8List bytes) {
    for (final parser in _parsers) {
      if (parser.isValid(bytes)) {
        return parser.parse(bytes);
      }
    }
    throw UnsupportedError('Unsupported image format');
  }
}
