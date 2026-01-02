import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';

import 'package:image_dimension_parser/image_dimension_parser.dart';

void main() {
  group('detectFormat', () {
    test('detects PNG', () {
      final bytes = File('test/assets/png_test.png').readAsBytesSync();
      expect(detectFormat(bytes), ImageFormat.png);
    });

    test('detects JPEG', () {
      final bytes = File('test/assets/jpg_test.jpeg').readAsBytesSync();
      expect(detectFormat(bytes), ImageFormat.jpeg);
    });

    test('detects GIF', () {
      final bytes = File('test/assets/gif_test.gif').readAsBytesSync();
      expect(detectFormat(bytes), ImageFormat.gif);
    });

    test('detects WEBP', () {
      final bytes = File('test/assets/webp_test.webp').readAsBytesSync();
      expect(detectFormat(bytes), ImageFormat.webp);
    });

    test('detects AVIF', () {
      final bytes = File('test/assets/avif_test.avif').readAsBytesSync();
      expect(detectFormat(bytes), ImageFormat.avif);
    });

    test('returns null for unknown format', () {
      final bytes = Uint8List.fromList([1, 2, 3, 4, 5]);
      expect(detectFormat(bytes), isNull);
    });
  });
}
