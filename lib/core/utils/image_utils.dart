import 'dart:typed_data';
import 'dart:math' as math;
import 'dart:ui' as ui;

class ImageUtils {
  ImageUtils._();

  /// Resizes image to max 1024px on longest edge, output as PNG.
  /// Returns compressed Uint8List ready for base64 encoding.
  /// If image is already <= 1024px on both sides, returns original bytes unchanged.
  static Future<Uint8List> compress(Uint8List imageBytes) async {
    final codec = await ui.instantiateImageCodec(imageBytes);
    final frame = await codec.getNextFrame();
    final image = frame.image;

    final (newW, newH) = _scaledDimensions(image.width, image.height, 1024);

    if (newW == image.width && newH == image.height) {
      return imageBytes;
    }

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(
      recorder,
      ui.Rect.fromLTWH(0, 0, newW.toDouble(), newH.toDouble()),
    );
    canvas.drawImageRect(
      image,
      ui.Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      ui.Rect.fromLTWH(0, 0, newW.toDouble(), newH.toDouble()),
      ui.Paint(),
    );
    final picture = recorder.endRecording();
    final scaledImage = await picture.toImage(newW, newH);
    final byteData =
        await scaledImage.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  static (int, int) _scaledDimensions(int w, int h, int maxPx) {
    if (w <= maxPx && h <= maxPx) return (w, h);
    final scale = maxPx / math.max(w, h);
    return ((w * scale).round(), (h * scale).round());
  }
}
