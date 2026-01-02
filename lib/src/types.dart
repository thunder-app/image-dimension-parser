import 'dart:typed_data';

/// Represents the dimensions of an image in pixels.
///
/// This class holds the [width] and [height] of an image.
class ImageSize {
  /// The width of the image in pixels.
  final int width;

  /// The height of the image in pixels.
  final int height;

  /// Creates a new [ImageSize] with the given [width] and [height].
  const ImageSize(this.width, this.height);

  @override
  String toString() => 'ImageSize(width: $width, height: $height)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ImageSize && runtimeType == other.runtimeType && width == other.width && height == other.height;

  @override
  int get hashCode => width.hashCode ^ height.hashCode;
}

/// Supported image formats.
enum ImageFormat { jpeg, png, gif, webp, avif }

/// Abstract interface for image format parsers.
///
/// Implementations of this class are responsible for parsing the dimensions
/// of a specific image format (e.g., JPEG, PNG) from its byte data.
abstract class ImageParser {
  /// The format supported by this parser.
  ImageFormat get format;

  /// Checks if the given [bytes] represent a valid image of this format.
  ///
  /// This typically involves checking file signatures (magic numbers) or
  /// structural requirements.
  ///
  /// Returns `true` if the bytes match the format, `false` otherwise.
  bool isValid(Uint8List bytes);

  /// Parses the [ImageSize] from the given [bytes].
  ///
  /// This method should only be called if [isValid] returns `true`.
  /// It extracts the width and height without decoding the entire image.
  ///
  /// Throws an error if parsing fails or dimensions cannot be found.
  ImageSize parse(Uint8List bytes);
}
