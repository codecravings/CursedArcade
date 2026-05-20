import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';

/// Image decoding utilities used by the SpriteManager. Pulled out so they're
/// trivially mockable in tests and reusable across non-Flame UI (preview tiles).
class ImageUtils {
  ImageUtils._();

  /// Decode an image from a device file path (user-picked photo).
  static Future<ui.Image> decodeFile(String path) async {
    final bytes = await File(path).readAsBytes();
    return _decode(bytes);
  }

  /// Decode an image from a Flutter asset path (defaults).
  static Future<ui.Image> decodeAsset(String assetKey) async {
    final data = await rootBundle.load(assetKey);
    return _decode(data.buffer.asUint8List());
  }

  static Future<ui.Image> _decode(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    return frame.image;
  }
}
