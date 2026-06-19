// lib/services/classifier.dart

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

/// ============================================================================
/// RICE DISEASE CLASSIFIER - VERSI FINAL SKRIPSI
/// ============================================================================
/// Class untuk melakukan klasifikasi penyakit padi menggunakan TensorFlow Lite
/// Model: FineTuned_EfficientNetB0_b16_e50_lr0.001_Adam_opt_Adam.tflite
/// Input: 224x224x3 (RGB Image)
/// Output: 6 classes (Hawar Daun Bakteri, Bercak Cokelat, Daun Padi Sehat,
///         Blas Daun, Hama Kumbang Hispa, Hawar Pelepah)
/// ============================================================================

class RiceDiseaseClassifier {
  // ==========================================
  // PROPERTIES
  // ==========================================
  Interpreter? _interpreter;
  List<String>? _labels;
  bool _isLoaded = false;

  // ==========================================
  // CONFIGURATION - SESUAIKAN DENGAN MODEL ANDA
  // ==========================================
  static const String modelPath =
      'assets/model/FineTuned_EfficientNetB0_b16_e50_lr0.001_Adam_opt_Adam.tflite';
  static const String labelsPath = 'assets/model/labels.txt';
  static const int inputSize = 224; // ✅ EfficientNetB0 input size
  static const int numChannels = 3; // RGB

  // ==========================================
  // SINGLETON PATTERN
  // ==========================================
  static final RiceDiseaseClassifier _instance =
      RiceDiseaseClassifier._internal();

  factory RiceDiseaseClassifier() => _instance;

  RiceDiseaseClassifier._internal();

  // ==========================================
  // GETTER
  // ==========================================
  bool get isLoaded => _isLoaded;
  List<String>? get labels => _labels;

  /// ========================================================================
  /// LOAD MODEL DAN LABELS
  /// ========================================================================
  /// Method ini akan:
  /// 1. Load TFLite interpreter dari assets
  /// 2. Load labels dari file txt
  /// 3. Allocate tensors untuk inference
  /// ========================================================================
  Future<bool> loadModel() async {
    if (_isLoaded) {
      debugPrint('✅ Model sudah dimuat sebelumnya');
      return true;
    }

    try {
      debugPrint('🔄 Memuat TFLite model...');

      // Step 1: Load interpreter dari asset
      _interpreter = await Interpreter.fromAsset(modelPath);

      // Step 2: Allocate tensors
      _interpreter?.allocateTensors();

      // Step 3: Load labels
      _labels = await _loadLabels();

      // Step 4: Verify
      if (_interpreter != null && _labels != null && _labels!.isNotEmpty) {
        _isLoaded = true;

        // Print informasi model untuk debugging
        debugPrint('✅ Model berhasil dimuat!');
        debugPrint('📊 Input shape: ${_interpreter!.getInputTensor(0).shape}');
        debugPrint(
            '📊 Output shape: ${_interpreter!.getOutputTensor(0).shape}');
        debugPrint('🏷️  Total labels: ${_labels!.length}');
        debugPrint('📋 Labels: $_labels');

        return true;
      } else {
        debugPrint('❌ Model atau labels gagal dimuat');
        return false;
      }
    } catch (e) {
      debugPrint('❌ Error saat memuat model: $e');
      _isLoaded = false;
      return false;
    }
  }

  /// ========================================================================
  /// LOAD LABELS FROM FILE
  /// ========================================================================
  /// Membaca file labels.txt dan convert ke List<String>
  /// ========================================================================
  Future<List<String>> _loadLabels() async {
    try {
      final labelsData = await rootBundle.loadString(labelsPath);
      List<String> labelsList = labelsData
          .split('\n')
          .where((label) => label.trim().isNotEmpty)
          .map((label) => label.trim())
          .toList();

      debugPrint('✅ Labels berhasil dimuat: ${labelsList.length} classes');
      return labelsList;
    } catch (e) {
      debugPrint('❌ Error memuat labels: $e');
      return [];
    }
  }

  /// ========================================================================
  /// IMAGE PREPROCESSING
  /// ========================================================================
  /// Mengubah gambar input menjadi format yang sesuai dengan model:
  /// 1. Decode image file
  /// 2. Resize ke 224x224
  /// 3. Normalize pixel values (0-1)
  /// 4. Reshape ke [1, 224, 224, 3]
  /// ========================================================================
  List<List<List<List<double>>>> _preprocessImage(File imageFile) {
    debugPrint('🔄 Preprocessing image...');

    // Step 1: Read dan decode image
    img.Image? image = img.decodeImage(imageFile.readAsBytesSync());

    if (image == null) {
      throw Exception('❌ Gagal decode image');
    }

    // Step 2: Resize ke inputSize (224x224)
    img.Image resizedImage = img.copyResize(
      image,
      width: inputSize,
      height: inputSize,
    );

    debugPrint('✅ Image resized ke ${inputSize}x$inputSize');

    // Step 3: Normalize dan reshape
    // Format output: [1][224][224][3] - batch, height, width, channels
    var input = List.generate(
      1,
      (batch) => List.generate(
        inputSize,
        (y) => List.generate(inputSize, (x) {
          var pixel = resizedImage.getPixel(x, y);

          // ✅ Normalization: pixel / 255.0 untuk range [0, 1]
          // Sesuaikan dengan preprocessing saat training
          return [
            pixel.r / 255.0, // Red channel
            pixel.g / 255.0, // Green channel
            pixel.b / 255.0, // Blue channel
          ];
        }),
      ),
    );

    debugPrint('✅ Preprocessing selesai');
    return input;
  }

  /// ========================================================================
  /// CLASSIFY IMAGE - METHOD UTAMA
  /// ========================================================================
  /// Method utama untuk klasifikasi gambar
  ///
  /// Input: File gambar (jpg/png)
  /// Output: Map berisi:
  ///   - status: 'success' atau 'error'
  ///   - predictedClass: Nama penyakit yang terdeteksi
  ///   - confidence: Confidence score (0-100%)
  ///   - confidenceLevel: 'HIGH', 'MEDIUM', atau 'LOW'
  ///   - allPredictions: List semua prediksi dengan probabilitas
  ///   - inferenceTime: Waktu inference dalam milliseconds
  ///   - message: Pesan untuk user
  ///   - suggestions: Saran jika confidence rendah
  /// ========================================================================
  Future<Map<String, dynamic>> classifyImage(File imageFile) async {
    // Validasi: Pastikan model sudah dimuat
    if (!_isLoaded || _interpreter == null || _labels == null) {
      return {
        'status': 'error',
        'message': 'Model belum dimuat. Silakan tunggu...',
      };
    }

    try {
      debugPrint('🔄 Memulai klasifikasi...');

      // Step 1: Preprocessing
      var input = _preprocessImage(imageFile);

      // Step 2: Prepare output buffer
      // Format: [1][6] - batch, num_classes
      var outputBuffer = List.filled(1 * _labels!.length, 0.0);
      var output = ListExtension(outputBuffer).reshape([1, _labels!.length]);

      // Step 3: Run inference dengan timing
      final startTime = DateTime.now();
      _interpreter!.run(input, output);
      final inferenceTime = DateTime.now().difference(startTime);

      debugPrint('✅ Inference selesai dalam ${inferenceTime.inMilliseconds}ms');

      // Step 4: Process output
      List<double> probabilities = List<double>.from(output[0]);

      // Step 5: Buat list predictions dengan semua kelas
      List<Map<String, dynamic>> allPredictions = [];
      for (int i = 0; i < probabilities.length; i++) {
        allPredictions.add({
          'label': _labels![i],
          'confidence': probabilities[i],
          'percentage': '${(probabilities[i] * 100).toStringAsFixed(1)}%',
        });
      }

      // Step 6: Sort berdasarkan confidence (tertinggi dulu)
      allPredictions.sort(
        (a, b) =>
            (b['confidence'] as double).compareTo(a['confidence'] as double),
      );

      // Step 7: Get top prediction
      var topPrediction = allPredictions[0];
      String predictedClass = topPrediction['label'];
      double confidence = topPrediction['confidence'];

      debugPrint(
        '🎯 Prediksi: $predictedClass (${(confidence * 100).toStringAsFixed(1)}%)',
      );

      // Step 8: Build result dengan adaptive threshold
      return _buildResult(
        predictedClass,
        confidence,
        allPredictions,
        inferenceTime.inMilliseconds,
      );
    } catch (e) {
      debugPrint('❌ Error saat klasifikasi: $e');
      return {
        'status': 'error',
        'message': 'Terjadi kesalahan saat memproses gambar: $e',
      };
    }
  }

  /// ========================================================================
  /// BUILD RESULT DENGAN ADAPTIVE THRESHOLD
  /// ========================================================================
  /// Menerapkan sistem threshold adaptif untuk memberikan feedback yang
  /// lebih informatif kepada user berdasarkan tingkat confidence
  /// ========================================================================
  Map<String, dynamic> _buildResult(
    String predictedClass,
    double confidence,
    List<Map<String, dynamic>> allPredictions,
    int inferenceTimeMs,
  ) {
    // ✅ THRESHOLD CONFIGURATION
    const double highThreshold = 0.70; // 70%
    const double mediumThreshold = 0.30; // 30%

    // Base result object
    Map<String, dynamic> result = {
      'status': 'success',
      'predictedClass': predictedClass,
      'confidence': confidence,
      'confidencePercentage': '${(confidence * 100).toStringAsFixed(1)}%',
      'allPredictions': allPredictions,
      'inferenceTime': inferenceTimeMs,
      'timestamp': DateTime.now().toIso8601String(),
    };

    // ==========================================
    // HIGH CONFIDENCE (≥ 70%)
    // ==========================================
    if (confidence >= highThreshold) {
      // Pesan khusus untuk Daun Padi Sehat
      String message;
      if (predictedClass == 'Daun Padi Sehat') {
        message = 'Model memiliki tingkat keyakinan tinggi terhadap hasil ini. '
            'Daun padi dalam kondisi sehat dan tidak menunjukkan gejala penyakit.';
      } else {
        message = 'Model memiliki tingkat keyakinan tinggi terhadap hasil ini. '
            'Daun padi kemungkinan besar terkena penyakit $predictedClass.';
      }

      result.addAll({
        'confidenceLevel': 'HIGH',
        'title':
            predictedClass == 'Daun Padi Sehat' ? 'Daun Sehat' : 'Terdeteksi',
        'message': message,
        'showAlternatives': false,
        'actionRequired': false,
        'color': 'green',
      });
    }
    // ==========================================
    // MEDIUM CONFIDENCE (30% - 69%)
    // ==========================================
    else if (confidence >= mediumThreshold) {
      // Pesan khusus untuk Daun Padi Sehat
      String message;
      if (predictedClass == 'Daun Padi Sehat') {
        message = 'Model mendeteksi kemungkinan daun padi dalam kondisi sehat, '
            'namun tingkat keyakinan tidak terlalu tinggi. '
            'Pertimbangkan kemungkinan lain di bawah ini.';
      } else {
        message = 'Model mendeteksi kemungkinan daun padi terkena penyakit $predictedClass, '
            'namun tingkat keyakinan tidak terlalu tinggi. '
            'Pertimbangkan kemungkinan lain di bawah ini.';
      }

      result.addAll({
        'confidenceLevel': 'MEDIUM',
        'title': predictedClass == 'Daun Padi Sehat'
            ? 'Kemungkinan Sehat'
            : 'Kemungkinan',
        'message': message,
        'alternatives': allPredictions.take(3).toList(),
        'showAlternatives': true,
        'actionRequired': true,
        'color': 'orange',
        'suggestions': [
          'Coba ambil foto dari sudut yang berbeda',
          'Pastikan pencahayaan cukup terang',
          'Fokus pada area gejala yang paling jelas',
        ],
      });
    }
    // ==========================================
    // LOW CONFIDENCE (< 30%)
    // ==========================================
    else {
      result.addAll({
        'confidenceLevel': 'LOW',
        'title': 'Tidak Dapat Mendeteksi',
        'message': 'Model tidak dapat mengenali penyakit daun padi dengan jelas. '
            'Gambar mungkin kurang berkualitas atau objek bukan daun padi yang sakit.',
        'showAlternatives': false,
        'actionRequired': true,
        'color': 'red',
        'suggestions': [
          'Ambil foto dengan kualitas lebih baik',
          'Gunakan pencahayaan natural yang cukup',
          'Pastikan fokus pada daun yang menunjukkan gejala',
          'Hindari foto yang blur atau terlalu gelap',
          'Jarak ideal pengambilan foto: 10-20 cm dari objek',
          'Gunakan latar belakang yang kontras (tidak terlalu ramai)',
        ],
      });
    }

    return result;
  }

  /// ========================================================================
  /// DISPOSE - CLEANUP
  /// ========================================================================
  /// Menutup interpreter dan free memory
  /// ========================================================================
  void dispose() {
    if (_isLoaded && _interpreter != null) {
      _interpreter!.close();
      _interpreter = null;
      _isLoaded = false;
      debugPrint('🗑️  Model interpreter ditutup');
    }
  }
}

/// ============================================================================
/// EXTENSION HELPER UNTUK RESHAPE LIST
/// ============================================================================
extension ListExtension on List {
  /// Reshape list menjadi dimensi tertentu
  /// Contoh: [1,2,3,4].reshape([2,2]) => [[1,2], [3,4]]
  List reshape(List<int> shape) {
    var totalSize = shape.reduce((a, b) => a * b);
    if (length != totalSize) {
      throw ArgumentError(
        'Cannot reshape list of size $length to shape $shape (total: $totalSize)',
      );
    }

    if (shape.length == 2) {
      return List.generate(
        shape[0],
        (i) => sublist(i * shape[1], (i + 1) * shape[1]),
      );
    }

    return this;
  }
}
