// lib/services/history_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// ============================================================================
/// HISTORY SERVICE - Menyimpan riwayat deteksi penyakit padi
/// ============================================================================

class HistoryItem {
  final String id;
  final String predictedClass;
  final String confidencePercentage;
  final String confidenceLevel;
  final String imagePath;
  final String timestamp;
  final int inferenceTime;
  final String imageSource; // 'camera' atau 'gallery'

  HistoryItem({
    required this.id,
    required this.predictedClass,
    required this.confidencePercentage,
    required this.confidenceLevel,
    required this.imagePath,
    required this.timestamp,
    required this.inferenceTime,
    required this.imageSource,
  });

  /// Convert to JSON Map
  Map<String, dynamic> toJson() => {
        'id': id,
        'predictedClass': predictedClass,
        'confidencePercentage': confidencePercentage,
        'confidenceLevel': confidenceLevel,
        'imagePath': imagePath,
        'timestamp': timestamp,
        'inferenceTime': inferenceTime,
        'imageSource': imageSource,
      };

  /// Create from JSON Map
  factory HistoryItem.fromJson(Map<String, dynamic> json) => HistoryItem(
        id: json['id'] ?? '',
        predictedClass: json['predictedClass'] ?? 'Unknown',
        confidencePercentage: json['confidencePercentage'] ?? '0%',
        confidenceLevel: json['confidenceLevel'] ?? 'LOW',
        imagePath: json['imagePath'] ?? '',
        timestamp: json['timestamp'] ?? '',
        inferenceTime: json['inferenceTime'] ?? 0,
        imageSource: json['imageSource'] ?? 'gallery',
      );

  /// Format timestamp untuk ditampilkan
  String get formattedTimestamp {
    try {
      DateTime dt = DateTime.parse(timestamp);
      String day = dt.day.toString().padLeft(2, '0');
      String month = dt.month.toString().padLeft(2, '0');
      String year = dt.year.toString();
      String hour = dt.hour.toString().padLeft(2, '0');
      String minute = dt.minute.toString().padLeft(2, '0');
      return '$day/$month/$year $hour:$minute';
    } catch (e) {
      return 'N/A';
    }
  }

  /// Label sumber gambar
  String get imageSourceLabel =>
      imageSource == 'camera' ? 'Ambil Foto' : 'Pilih dari Galeri';

  /// Icon sumber gambar
  String get imageSourceIcon =>
      imageSource == 'camera' ? '📷' : '🖼️';

  /// Cek apakah gambar masih ada di storage
  bool get imageExists => File(imagePath).existsSync();
}

class HistoryService {
  // ==========================================
  // SINGLETON
  // ==========================================
  static final HistoryService _instance = HistoryService._internal();
  factory HistoryService() => _instance;
  HistoryService._internal();

  static const String _fileName = 'detection_history.json';

  /// GET FILE PATH
  Future<File> _getHistoryFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_fileName');
  }

  /// LOAD HISTORY
  Future<List<HistoryItem>> loadHistory() async {
    try {
      final file = await _getHistoryFile();

      if (!await file.exists()) {
        debugPrint('📋 File riwayat belum ada, return list kosong');
        return [];
      }

      final String contents = await file.readAsString();
      if (contents.isEmpty) return [];

      final List<dynamic> jsonList = jsonDecode(contents);
      List<HistoryItem> history =
          jsonList.map((json) => HistoryItem.fromJson(json)).toList();

      // Sort terbaru dulu
      history.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      debugPrint('✅ Riwayat berhasil dimuat: ${history.length} item');
      return history;
    } catch (e) {
      debugPrint('❌ Error memuat riwayat: $e');
      return [];
    }
  }

  /// SAVE HISTORY ITEM
  Future<bool> saveHistoryItem({
    required Map<String, dynamic> result,
    required String imagePath,
    required String imageSource,
  }) async {
    try {
      final id = DateTime.now().millisecondsSinceEpoch.toString();

      // Salin gambar ke direktori aplikasi agar tidak hilang
      final savedImagePath = await _copyImageToAppDir(imagePath, id);

      final savedItem = HistoryItem(
        id: id,
        predictedClass: result['predictedClass'] ?? 'Unknown',
        confidencePercentage: result['confidencePercentage'] ?? '0%',
        confidenceLevel: result['confidenceLevel'] ?? 'LOW',
        imagePath: savedImagePath,
        timestamp: result['timestamp'] ?? DateTime.now().toIso8601String(),
        inferenceTime: result['inferenceTime'] ?? 0,
        imageSource: imageSource,
      );

      // Load existing history
      List<HistoryItem> history = await loadHistory();

      // Tambahkan item baru di awal
      history.insert(0, savedItem);

      // Batasi maksimal 50 riwayat
      if (history.length > 50) {
        for (int i = 50; i < history.length; i++) {
          _deleteImageFile(history[i].imagePath);
        }
        history = history.sublist(0, 50);
      }

      await _saveToFile(history);

      debugPrint('✅ Riwayat berhasil disimpan: ${savedItem.predictedClass}');
      return true;
    } catch (e) {
      debugPrint('❌ Error menyimpan riwayat: $e');
      return false;
    }
  }

  /// COPY IMAGE TO APP DIRECTORY
  Future<String> _copyImageToAppDir(String originalPath, String id) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final historyImgDir = Directory('${directory.path}/history_images');
      if (!await historyImgDir.exists()) {
        await historyImgDir.create(recursive: true);
      }

      final String extension = originalPath.split('.').last;
      final String newPath = '${historyImgDir.path}/$id.$extension';

      final File originalFile = File(originalPath);
      if (await originalFile.exists()) {
        await originalFile.copy(newPath);
        debugPrint('✅ Gambar disalin ke: $newPath');
        return newPath;
      }

      return originalPath;
    } catch (e) {
      debugPrint('⚠️ Gagal menyalin gambar: $e');
      return originalPath;
    }
  }

  /// DELETE IMAGE FILE
  void _deleteImageFile(String path) {
    try {
      final file = File(path);
      if (file.existsSync()) {
        file.deleteSync();
        debugPrint('🗑️ Gambar dihapus: $path');
      }
    } catch (e) {
      debugPrint('⚠️ Gagal hapus gambar: $e');
    }
  }

  /// SAVE TO FILE
  Future<void> _saveToFile(List<HistoryItem> history) async {
    final file = await _getHistoryFile();
    final jsonList = history.map((item) => item.toJson()).toList();
    await file.writeAsString(jsonEncode(jsonList));
    debugPrint('💾 Riwayat disimpan ke file: ${history.length} item');
  }

  /// DELETE SINGLE ITEM
  Future<bool> deleteItem(String id) async {
    try {
      List<HistoryItem> history = await loadHistory();
      final item = history.firstWhere(
        (h) => h.id == id,
        orElse: () => HistoryItem(
          id: '', predictedClass: '', confidencePercentage: '',
          confidenceLevel: '', imagePath: '', timestamp: '',
          inferenceTime: 0, imageSource: '',
        ),
      );

      if (item.id.isNotEmpty) {
        _deleteImageFile(item.imagePath);
      }

      history.removeWhere((h) => h.id == id);
      await _saveToFile(history);

      debugPrint('✅ Riwayat dihapus: $id');
      return true;
    } catch (e) {
      debugPrint('❌ Error menghapus riwayat: $e');
      return false;
    }
  }

  /// CLEAR ALL
  Future<bool> clearAll() async {
    try {
      List<HistoryItem> history = await loadHistory();
      for (var item in history) {
        _deleteImageFile(item.imagePath);
      }

      final directory = await getApplicationDocumentsDirectory();
      final historyImgDir = Directory('${directory.path}/history_images');
      if (await historyImgDir.exists()) {
        await historyImgDir.delete(recursive: true);
      }

      final file = await _getHistoryFile();
      if (await file.exists()) {
        await file.delete();
      }

      debugPrint('🗑️ Semua riwayat dihapus');
      return true;
    } catch (e) {
      debugPrint('❌ Error menghapus semua riwayat: $e');
      return false;
    }
  }
}
