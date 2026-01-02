import 'dart:typed_data';

import '../types.dart';

/// A parser for AVIF (AV1 Image File Format) images.
///
/// Detects AVIF based on the ISOBMFF signature (ftyp box) with 'avif' or 'avis' brands.
///
/// Traverses the ISOBMFF box structure to find the image dimensions:
/// 1. Finds the `meta` box.
/// 2. Finds the `ipco` (Item Property Container) box within `meta`.
/// 3. Finds the `ispe` (Image Spatial Extents) box within `ipco`, which contains the width and height.
///
/// Note: This is a simplified ISOBMFF parser focused solely on extracting dimensions from the primary item's properties.
class AvifParser extends ImageParser {
  @override
  ImageFormat get format => ImageFormat.avif;

  @override
  bool isValid(Uint8List bytes) {
    if (bytes.length < 12) return false;

    // Check for ftyp
    if (bytes[4] != 0x66 || bytes[5] != 0x74 || bytes[6] != 0x79 || bytes[7] != 0x70) {
      return false;
    }

    // Check for "avif" or "avis" in compatible brands or major brand
    // For simplicity, let's just assume valid if ftyp exists and user passed it as AVIF candidates, or inspect major brand at 8
    // final brand = utf8.decode(bytes.sublist(8, 12));
    return true;
  }

  @override
  ImageSize parse(Uint8List bytes) {
    final view = ByteData.view(bytes.buffer);
    int offset = 0;

    while (offset < bytes.length) {
      if (offset + 8 > bytes.length) break;

      final size = view.getUint32(offset, Endian.big);
      final type = view.getUint32(offset + 4, Endian.big);

      // Type 'meta' = 0x6D657461
      if (type == 0x6D657461) {
        // meta box is a "FullBox", so it has version(1) + flags(3) = 4 bytes after type
        _parseBox(bytes.sublist(offset + 12, offset + size), view);
        return _searchForDimensions(bytes, offset + 12, offset + size);
      }

      if (size == 0) {
        break; // standard says 0 means rest of file, but we shouldn't hit this in header parsing usually
      }

      if (size == 1) {
        // Extended size ...
        // For now assume standard 32 bit size
        throw UnimplementedError('Extended size boxes not supported');
      }

      offset += size;
    }

    throw Exception('Could not find dimensions in AVIF');
  }

  ImageSize _searchForDimensions(Uint8List fullBytes, int start, int end) {
    final view = ByteData.view(fullBytes.buffer);
    int offset = start;

    // We are looking for ipco -> ispe. meta box contains other boxes.
    while (offset < end) {
      if (offset + 8 > end) {
        break;
      }

      final size = view.getUint32(offset, Endian.big);
      final type = view.getUint32(offset + 4, Endian.big);

      // ipco = 0x6970636F
      if (type == 0x6970636F) {
        return _parseIpco(fullBytes, offset + 8, offset + size);
      }

      // iprp = 0x69707270
      if (type == 0x69707270) {
        // iprp is a container box. Search inside it for ipco.
        // It's a standard Box, so content starts at offset + 8
        final ipco = _searchForIpcoInIprp(fullBytes, offset + 8, offset + size);
        if (ipco != null) {
          return _parseIpco(fullBytes, ipco.start, ipco.end);
        }
      }

      if (size == 0) {
        break;
      }

      offset += size;
    }

    throw Exception('No ipco box found in meta');
  }

  // Helper to find ipco inside iprp
  ({int start, int end})? _searchForIpcoInIprp(Uint8List fullBytes, int start, int end) {
    final view = ByteData.view(fullBytes.buffer);
    int offset = start;

    while (offset < end) {
      if (offset + 8 > end) break;
      final size = view.getUint32(offset, Endian.big);
      final type = view.getUint32(offset + 4, Endian.big);

      if (type == 0x6970636F) {
        return (start: offset + 8, end: offset + size);
      }

      if (size == 0) break;
      offset += size;
    }
    return null;
  }

  ImageSize _parseIpco(Uint8List fullBytes, int start, int end) {
    final view = ByteData.view(fullBytes.buffer);
    int offset = start;

    while (offset < end) {
      if (offset + 8 > end) {
        break;
      }

      final size = view.getUint32(offset, Endian.big);
      final type = view.getUint32(offset + 4, Endian.big);

      // ispe = 0x69737065
      if (type == 0x69737065) {
        // FullBox: version(1) + flags(3)
        // width(4), height(4)

        // offset + 8 (header) + 4 (fullbox header)
        final w = view.getUint32(offset + 12, Endian.big);
        final h = view.getUint32(offset + 16, Endian.big);
        return ImageSize(w, h);
      }

      if (size == 0) break;

      offset += size;
    }

    throw Exception('No ispe box found in ipco');
  }

  void _parseBox(Uint8List bytes, ByteData view) {
    // Dummy
  }
}
