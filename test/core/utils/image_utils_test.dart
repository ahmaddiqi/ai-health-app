import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:ai_health_app/core/utils/image_utils.dart';

Future<Uint8List> _makeSyntheticPng(int w, int h) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder, ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()));
  final picture = recorder.endRecording();
  final image = await picture.toImage(w, h);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  return byteData!.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ImageUtils.compress', () {
    test('image <= 1024px on both sides returns original bytes', () async {
      final smallPng = await _makeSyntheticPng(1, 1);
      final result = await ImageUtils.compress(smallPng);
      expect(result, equals(smallPng));
    });

    test('100x200 image returns original bytes unchanged', () async {
      final png = await _makeSyntheticPng(100, 200);
      final result = await ImageUtils.compress(png);
      expect(result, equals(png));
    });

    test('2000x1000 image is scaled so longest edge <= 1024px', () async {
      final largePng = await _makeSyntheticPng(2000, 1000);
      final result = await ImageUtils.compress(largePng);

      final codec = await ui.instantiateImageCodec(result);
      final frame = await codec.getNextFrame();
      final img = frame.image;

      expect(img.width, lessThanOrEqualTo(1024));
      expect(img.height, lessThanOrEqualTo(1024));
      expect(img.width, 1024);
      expect(img.height, 512);
    });

    test('square 2048x2048 image is scaled to 1024x1024', () async {
      final largePng = await _makeSyntheticPng(2048, 2048);
      final result = await ImageUtils.compress(largePng);

      final codec = await ui.instantiateImageCodec(result);
      final frame = await codec.getNextFrame();
      final img = frame.image;

      expect(img.width, 1024);
      expect(img.height, 1024);
    });
  });
}
