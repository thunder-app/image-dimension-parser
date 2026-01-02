import 'dart:io';

import 'package:test/test.dart';

import 'package:image_dimension_parser/src/parsers/gif.dart';

void main() {
  group('GifParser', () {
    final parser = GifParser();

    test('parses valid GIF', () {
      final bytes = File('test/assets/gif_test.gif').readAsBytesSync();
      expect(parser.isValid(bytes), isTrue);

      final size = parser.parse(bytes);
      expect(size.width, 600);
      expect(size.height, 400);
    });
  });
}
