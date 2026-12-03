import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

/// On-phone face embedding: ML Kit finds the face, MobileFaceNet (Apache-2.0, sirius-ai/MobileFaceNet_TF,
/// converted to TFLite) turns a 112x112 crop into 128 numbers. The server compares them, so the
/// match threshold can be tuned without a new app release.
class FaceEmbedder {
  static const _size = 112;
  static Interpreter? _model;

  /// Null unless exactly one face is found and the model runs.
  static Future<List<double>?> embed(String path, Uint8List bytes) async {
    final d = FaceDetector(options: FaceDetectorOptions(performanceMode: FaceDetectorMode.accurate));
    final List<Face> faces;
    try {
      faces = await d.processImage(InputImage.fromFilePath(path));
    } finally {
      await d.close();
    }
    if (faces.length != 1) return null;
    final image = (await (await ui.instantiateImageCodec(bytes)).getNextFrame()).image;
    final box = faces.single.boundingBox;
    // shortcut: square crop with 10% margin, no eye alignment; tune once real selfie scores are in
    final side = math.max(box.width, box.height) * 1.1;
    final src = Rect.fromCenter(center: box.center, width: side, height: side);
    _model ??= await Interpreter.fromAsset('assets/models/mobilefacenet.tflite');
    // Front cameras may mirror the selfie, the profile photo is not: average the face and its mirror image.
    final a = _run(await _crop(image, src, mirror: false));
    final b = _run(await _crop(image, src, mirror: true));
    return [for (var i = 0; i < a.length; i++) a[i] + b[i]];
  }

  static Future<Float32List> _crop(ui.Image image, Rect src, {required bool mirror}) async {
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec);
    if (mirror) {
      canvas.translate(_size.toDouble(), 0);
      canvas.scale(-1, 1);
    }
    canvas.drawImageRect(image, src, Rect.fromLTWH(0, 0, _size.toDouble(), _size.toDouble()),
        Paint()..filterQuality = FilterQuality.medium);
    final crop = await rec.endRecording().toImage(_size, _size);
    final rgba = (await crop.toByteData(format: ui.ImageByteFormat.rawRgba))!.buffer.asUint8List();
    final out = Float32List(_size * _size * 3);
    for (var p = 0, o = 0; p < rgba.length; p += 4) {
      for (var c = 0; c < 3; c++) {
        out[o++] = (rgba[p + c] - 127.5) * 0.0078125; // the model's training normalisation
      }
    }
    return out;
  }

  static List<double> _run(Float32List input) {
    final out = [List<double>.filled(128, 0)];
    _model!.run(input.reshape([1, _size, _size, 3]), out);
    final norm = math.sqrt(out.single.fold<double>(0, (s, x) => s + x * x));
    return [for (final x in out.single) norm == 0 ? 0 : x / norm];
  }
}
