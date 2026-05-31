import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class DetectionResult {
  final String label;
  final double confidence;
  final Color color;

  DetectionResult({
    required this.label,
    required this.confidence,
    required this.color,
  });
}

class DetectorService {
  static const int inputSize = 640;
  static const double confThreshold = 0.25;

  Interpreter? _interpreter;
  List<String> _labels = [];
  bool _isLoaded = false;

  Future<void> loadModel() async {
    if (_isLoaded) return;

    final labelData = await rootBundle.loadString('assets/labels.txt');
    _labels = labelData.trim().split('\n');
    print("Labels: $_labels");

    _interpreter = await Interpreter.fromAsset('assets/beef_freshness.tflite');
    print("Model loaded!");
    _isLoaded = true;
  }

  Future<DetectionResult?> detect(File imageFile) async {
    if (!_isLoaded) await loadModel();

    // Decode & resize gambar
    final bytes = await imageFile.readAsBytes();
    img.Image? image = img.decodeImage(bytes);
    if (image == null) return null;

    img.Image resized = img.copyResize(image, width: inputSize, height: inputSize);

    // Buat input [1, 640, 640, 3] sebagai Float32List
    final inputBytes = Float32List(1 * inputSize * inputSize * 3);
    int idx = 0;
    for (int y = 0; y < inputSize; y++) {
      for (int x = 0; x < inputSize; x++) {
        final pixel = resized.getPixel(x, y);
        inputBytes[idx++] = pixel.r / 255.0;
        inputBytes[idx++] = pixel.g / 255.0;
        inputBytes[idx++] = pixel.b / 255.0;
      }
    }

    // Reshape input ke [1, 640, 640, 3]
    final inputReshaped = inputBytes.reshape([1, inputSize, inputSize, 3]);

    // Output: [1, 7, 8400]
    // 7 = 4 bbox (cx,cy,w,h) + 3 class scores
    // 8400 = jumlah anchor
    final outputBuffer = Float32List(1 * 7 * 8400).reshape([1, 7, 8400]);

    _interpreter!.run(inputReshaped, outputBuffer);

    // Proses output
    // outputBuffer[0] = shape [7, 8400]
    // Row 0-3 = bbox coords
    // Row 4 = score class 0 (Fresh)
    // Row 5 = score class 1 (Half-Fresh)
    // Row 6 = score class 2 (Spoiled)
    double bestScore = 0.0;
    int bestClass = -1;

    for (int anchor = 0; anchor < 8400; anchor++) {
      for (int c = 0; c < _labels.length; c++) {
        // Akses langsung dari flat buffer: [batch, row, col]
        // index = batch*7*8400 + row*8400 + col
        final score = (outputBuffer as List)[0][4 + c][anchor];
        if (score > bestScore) {
          bestScore = score;
          bestClass = c;
        }
      }
    }

    print("Best: class=$bestClass (${bestClass >= 0 ? _labels[bestClass] : '-'}), score=$bestScore");

    if (bestScore < confThreshold || bestClass < 0) return null;

    return DetectionResult(
      label: _labels[bestClass],
      confidence: bestScore,
      color: _getColor(_labels[bestClass]),
    );
  }

  Color _getColor(String label) {
    switch (label.toLowerCase()) {
      case 'fresh':      return const Color(0xFF2E7D32);
      case 'half-fresh': return const Color(0xFFF57F17);
      case 'spoiled':    return const Color(0xFFC62828);
      default:           return const Color(0xFF424242);
    }
  }

  void dispose() {
    _interpreter?.close();
  }
}