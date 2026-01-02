import 'dart:io';

import 'package:test/test.dart';

import 'package:image_dimension_parser/src/parsers/jpeg.dart';

void main() {
  group('JpegParser', () {
    final parser = JpegParser();

    test('parses valid JPEG', () {
      final bytes = File('test/assets/jpg_test.jpeg').readAsBytesSync();
      expect(parser.isValid(bytes), isTrue);

      final size = parser.parse(bytes);
      expect(size.width, 600);
      expect(size.height, 400);
    });
  });
}
