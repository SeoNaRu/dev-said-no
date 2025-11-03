import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

Future<List<Offset>> rasterizeTextToPoints({
  required String text,
  required TextStyle style,
  required double sampleStep,
  double oversample = 1.0,
}) async {
  final textPainter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();

  final width = (textPainter.width * oversample).ceil();
  final height = (textPainter.height * oversample).ceil();

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()));
  canvas.drawColor(Colors.black, BlendMode.src);
  canvas.scale(oversample);
  textPainter.paint(canvas, Offset.zero);
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  if (data == null) return const [];
  final bytes = data.buffer.asUint8List();

  final points = <Offset>[];
  final step = sampleStep.toInt().clamp(1, 20);
  for (int y = 0; y < height; y += step) {
    for (int x = 0; x < width; x += step) {
      final idx = (y * width + x) * 4;
      final r = bytes[idx];
      final g = bytes[idx + 1];
      final b = bytes[idx + 2];
      final a = bytes[idx + 3];
      if (a > 10 && (r + g + b) > 30) {
        points.add(Offset(x.toDouble() / oversample, y.toDouble() / oversample));
      }
    }
  }
  return points;
}


