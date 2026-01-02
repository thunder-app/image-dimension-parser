import 'dart:io';

import 'package:test/test.dart';

import 'package:image_dimension_parser/src/parsers/avif.dart';

void main() {
  group('AvifParser', () {
    final parser = AvifParser();

    test('parses AVIF', () {
      final bytes = File('test/assets/avif_test.avif').readAsBytesSync();
      expect(parser.isValid(bytes), isTrue);

      final size = parser.parse(bytes);
      expect(size.width, 600);
      expect(size.height, 400);
    });
  });
}
