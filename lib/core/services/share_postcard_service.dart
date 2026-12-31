import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Renders a widget subtree (usually a postcard) to a PNG and opens the
/// platform share sheet with the image attached. Returns false on any
/// failure so callers can fall back to copying text.
class SharePostcardService {
  static Future<bool> shareBoundary(GlobalKey boundaryKey, {required String text, required String fileName}) async {
    try {
      final context = boundaryKey.currentContext;
      if (context == null) return false;
      final renderObject = context.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) return false;
      final image = await renderObject.toImage(pixelRatio: 2.5);
      final byteData = await image.toByteData(format: ImageByteFormat.png);
      if (byteData == null) return false;
      final bytes = byteData.buffer.asUint8List();
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], text: text, subject: 'SummitTrail postcard'),
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
