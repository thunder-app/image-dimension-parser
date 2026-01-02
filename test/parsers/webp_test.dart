import 'dart:io';

import 'package:test/test.dart';

import 'package:image_dimension_parser/src/parsers/webp.dart';

void main() {
  group('WebpParser', () {
    final parser = WebpParser();

    test('parses valid WebP', () {
      final bytes = File('test/assets/webp_test.webp').readAsBytesSync();
      expect(parser.isValid(bytes), isTrue);

      final size = parser.parse(bytes);
      expect(size.width, 600);
      expect(size.height, 400);
    });
  });
}
