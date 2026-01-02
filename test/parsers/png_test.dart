import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';

import 'package:image_dimension_parser/src/parsers/png.dart';

void main() {
  group('PngParser', () {
    final parser = PngParser();

    test('parses valid PNG', () {
      final bytes = File('test/assets/png_test.png').readAsBytesSync();
      expect(parser.isValid(bytes), isTrue);

      final size = parser.parse(bytes);
      expect(size.width, 600);
      expect(size.height, 400);
    });
  });
}
