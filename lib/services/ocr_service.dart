// ─────────────────────────────────────────────────────────────────────────────
// ocr_service.dart – Runs Google ML Kit Text Recognition on camera frames.
//
// Usage:
//   1. Call `initialize()` once.
//   2. Feed CameraImage frames via `processFrame()`.
//   3. Dispose when done.
// ─────────────────────────────────────────────────────────────────────────────
import 'dart:typed_data';
import 'dart:ui' show Size;
import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:flutter/foundation.dart';
import '../utils/weight_parser.dart';

class OcrService {
  final TextRecognizer _recognizer = TextRecognizer();
  bool _isBusy = false;

  /// Process a camera frame and return the detected weight in kg, or null.
  Future<double?> processFrame(CameraImage image, CameraDescription camera,
      int sensorOrientation) async {
    if (_isBusy) return null;
    _isBusy = true;

    try {
      final inputImage = _convertCameraImage(image, camera, sensorOrientation);
      if (inputImage == null) return null;

      final recognised = await _recognizer.processImage(inputImage);
      final rawText = recognised.text;

      if (rawText.isEmpty) return null;

      // Parse weight from OCR text
      return WeightParser.parse(rawText);
    } catch (e) {
      debugPrint('OCR error: $e');
      return null;
    } finally {
      _isBusy = false;
    }
  }

  /// Process a still image file (e.g. for manual capture).
  Future<double?> processFile(String filePath) async {
    try {
      final inputImage = InputImage.fromFilePath(filePath);
      final recognised = await _recognizer.processImage(inputImage);
      return WeightParser.parse(recognised.text);
    } catch (e) {
      debugPrint('OCR file error: $e');
      return null;
    }
  }

  /// Convert CameraImage (YUV420 / BGRA) → InputImage for ML Kit.
  InputImage? _convertCameraImage(
      CameraImage image, CameraDescription camera, int sensorOrientation) {
    // Determine rotation
    final rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    if (rotation == null) return null;

    // Determine format
    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null) return null;

    // For NV21 / YUV420 on Android we only need the first plane's bytes.
    // For BGRA8888 on iOS we concatenate all planes.
    final planes = image.planes;
    final bytes = Uint8List.fromList(
      planes.fold<List<int>>(
          [], (prev, plane) => prev..addAll(plane.bytes)),
    );

    final imageSize = Size(
      image.width.toDouble(),
      image.height.toDouble(),
    );

    final metadata = InputImageMetadata(
      size: imageSize,
      rotation: rotation,
      format: format,
      bytesPerRow: planes.first.bytesPerRow,
    );

    return InputImage.fromBytes(bytes: bytes, metadata: metadata);
  }

  Future<void> dispose() async {
    await _recognizer.close();
  }
}
