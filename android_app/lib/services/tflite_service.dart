
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class TFLiteService {
  Interpreter? _interpreter;
  List<String> _labels = [];

  /// Load YOLOv8 TFLite model and labels
  Future<void> loadModel() async {
    try {
      _interpreter =
      await Interpreter.fromAsset('assets/model/grapevine_model.tflite');
      _labels = await rootBundle
          .loadString('assets/model/labels.txt')
          .then((value) =>
          value
              .split('\n')
              .where((e) =>
          e
              .trim()
              .isNotEmpty)
              .toList());

      print('✅ YOLOv8 TFLite model loaded successfully');
    } catch (e) {
      print('❌ Error loading model: $e');
    }
  }

  /// Run inference on the given image
  Future<List<Map<String, dynamic>>> runInference(File imageFile) async {
    if (_interpreter == null) {
      print('⚠️ Model not loaded yet!');
      return [];
    }

    // Decode image
    final imageBytes = await imageFile.readAsBytes();
    final ori = img.decodeImage(imageBytes);
    if (ori == null) return [];

    // Resize to YOLO input
    final resized = img.copyResize(ori, width: 640, height: 640);

    // Prepare Float32 input
    final input = Float32List(1 * 640 * 640 * 3);
    int i = 0;
    for (int y = 0; y < 640; y++) {
      for (int x = 0; x < 640; x++) {
        final p = resized.getPixel(x, y);
        input[i++] = p.r / 255.0;
        input[i++] = p.g / 255.0;
        input[i++] = p.b / 255.0;
      }
    }

    // Output buffer [1,8,8400]
    final output = List.filled(1 * 8 * 8400, 0.0).reshape([1, 8, 8400]);

    // Run inference
    _interpreter!.run(input.reshape([1, 640, 640, 3]), output);

    // Transpose to [8400,8]
    final pred = List.generate(
        8400, (j) => List.generate(8, (i) => output[0][i][j]));

    List<Map<String, dynamic>> results = [];

    for (var det in pred) {
      // det = [x, y, w, h, score0, score1, score2, score3]
      final scores = det.sublist(4);
      double maxScore = scores.reduce((a, b) => a > b ? a : b);
      int cls = scores.indexOf(maxScore);

      if (maxScore > 0.25 && cls < _labels.length) {
        results.add({
          'label': _labels[cls],
          'confidence': maxScore,
        });
      }
    }

    print('✅ Detections found: ${results.length}');
    return results;
  }
}
