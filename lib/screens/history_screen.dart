// lib/screens/history_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import '../services/history_service.dart';
import 'result_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  // ==========================================
  // PROPERTIES
  // ==========================================
  final HistoryService _historyService = HistoryService();
  List<HistoryItem> _historyItems = [];
  bool _isLoading = true;

  // ==========================================
  // LIFECYCLE
  // ==========================================
  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  // ==========================================
  // LOAD HISTORY
  // ==========================================
  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    try {
      final history = await _historyService.loadHistory();
      if (mounted) {
        setState(() {
          _historyItems = history;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // ==========================================
  // DELETE SINGLE ITEM
  // ==========================================
  Future<void> _deleteHistoryItem(HistoryItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Riwayat'),
        content: Text('Hapus riwayat deteksi "${item.predictedClass}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _historyService.deleteItem(item.id);
      await _loadHistory();
      if (mounted) {
        _showSnackBar('✅ Riwayat berhasil dihapus', Colors.green);
      }
    }
  }

  // ==========================================
  // CLEAR ALL HISTORY
  // ==========================================
  Future<void> _clearAllHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Semua Riwayat'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus semua riwayat deteksi? '
          'Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus Semua'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _historyService.clearAll();
      await _loadHistory();
      if (mounted) {
        _showSnackBar('✅ Semua riwayat berhasil dihapus', Colors.green);
      }
    }
  }

  // ==========================================
  // VIEW HISTORY ITEM → RESULT SCREEN
  // ==========================================
  void _viewHistoryItem(HistoryItem item) {
    final imageFile = File(item.imagePath);

    if (!imageFile.existsSync()) {
      _showSnackBar('⚠️ Gambar tidak ditemukan', Colors.orange);
      return;
    }

    final result = <String, dynamic>{
      'status': 'success',
      'predictedClass': item.predictedClass,
      'confidencePercentage': item.confidencePercentage,
      'confidenceLevel': item.confidenceLevel,
      'inferenceTime': item.inferenceTime,
      'timestamp': item.timestamp,
      'title': _getTitleFromHistory(item),
      'message': _getMessageFromHistory(item),
      'showAlternatives': false,
      'actionRequired': item.confidenceLevel != 'HIGH',
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ResultScreen(
          result: result,
          imageFile: imageFile,
        ),
      ),
    );
  }

  String _getTitleFromHistory(HistoryItem item) {
    if (item.confidenceLevel == 'HIGH') {
      return item.predictedClass == 'Daun Padi Sehat'
          ? 'Daun Sehat'
          : 'Terdeteksi';
    } else if (item.confidenceLevel == 'MEDIUM') {
      return item.predictedClass == 'Daun Padi Sehat'
          ? 'Kemungkinan Sehat'
          : 'Kemungkinan';
    }
    return 'Tidak Dapat Mendeteksi';
  }

  String _getMessageFromHistory(HistoryItem item) {
    if (item.confidenceLevel == 'HIGH') {
      if (item.predictedClass == 'Daun Padi Sehat') {
        return 'Daun padi dalam kondisi sehat dan tidak menunjukkan gejala penyakit.';
      }
      return 'Daun padi kemungkinan besar terkena penyakit ${item.predictedClass}.';
    } else if (item.confidenceLevel == 'MEDIUM') {
      return 'Model mendeteksi kemungkinan ${item.predictedClass}, namun tingkat keyakinan tidak terlalu tinggi.';
    }
    return 'Model tidak dapat mengenali penyakit daun padi dengan jelas.';
  }

  // ==========================================
  // SHOW SNACKBAR
  // ==========================================
  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ==========================================
  // CONFIDENCE HELPERS
  // ==========================================
  Color _getConfidenceColor(String level) {
    switch (level) {
      case 'HIGH':
        return Colors.green.shade700;
      case 'MEDIUM':
        return Colors.orange.shade700;
      case 'LOW':
        return Colors.red.shade600;
      default:
        return Colors.grey;
    }
  }

  IconData _getConfidenceIcon(String level) {
    switch (level) {
      case 'HIGH':
        return Icons.check_circle;
      case 'MEDIUM':
        return Icons.warning_amber;
      case 'LOW':
        return Icons.error_outline;
      default:
        return Icons.help_outline;
    }
  }

  // ==========================================
  // BUILD UI
  // ==========================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Deteksi'),
        centerTitle: true,
        elevation: 0,
        actions: [
          if (_historyItems.isNotEmpty)
            IconButton(
              onPressed: _clearAllHistory,
              icon: const Icon(Icons.delete_sweep),
              tooltip: 'Hapus Semua',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _historyItems.isEmpty
              ? _buildEmptyState()
              : _buildHistoryList(),
    );
  }

  // ==========================================
  // EMPTY STATE
  // ==========================================
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history_toggle_off,
              size: 80,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 20),
            Text(
              'Belum Ada Riwayat',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Mulai deteksi penyakit daun padi\ndengan mengambil atau memilih foto',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Kembali ke Beranda'),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // HISTORY LIST
  // ==========================================
  Widget _buildHistoryList() {
    return Column(
      children: [
        // Info jumlah
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          color: Colors.green.shade50,
          child: Text(
            'Total: ${_historyItems.length} riwayat deteksi',
            style: TextStyle(
              fontSize: 13,
              color: Colors.green.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        // List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _historyItems.length,
            itemBuilder: (context, index) {
              return _buildHistoryCard(_historyItems[index]);
            },
          ),
        ),
      ],
    );
  }

  // ==========================================
  // SINGLE HISTORY CARD
  // ==========================================
  Widget _buildHistoryCard(HistoryItem item) {
    final Color levelColor = _getConfidenceColor(item.confidenceLevel);
    final IconData levelIcon = _getConfidenceIcon(item.confidenceLevel);
    final bool hasImage = item.imageExists;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: () => _viewHistoryItem(item),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Thumbnail gambar
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: hasImage
                    ? Image.file(
                        File(item.imagePath),
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _buildPlaceholderThumbnail(),
                      )
                    : _buildPlaceholderThumbnail(),
              ),
              const SizedBox(width: 14),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nama penyakit
                    Text(
                      item.predictedClass,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),

                    // Confidence badge
                    Row(
                      children: [
                        Icon(levelIcon, size: 14, color: levelColor),
                        const SizedBox(width: 4),
                        Text(
                          item.confidencePercentage,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: levelColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: levelColor.withAlpha(30),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            item.confidenceLevel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: levelColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),

                    // Sumber foto + Timestamp
                    Row(
                      children: [
                        // Sumber foto
                        Icon(
                          item.imageSource == 'camera'
                              ? Icons.camera_alt
                              : Icons.photo_library,
                          size: 12,
                          color: Colors.blue.shade400,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          item.imageSourceLabel,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.blue.shade400,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Timestamp
                        Icon(
                          Icons.access_time,
                          size: 12,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            item.formattedTimestamp,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Delete button
              IconButton(
                onPressed: () => _deleteHistoryItem(item),
                icon: Icon(
                  Icons.delete_outline,
                  size: 22,
                  color: Colors.red.shade300,
                ),
                tooltip: 'Hapus',
                splashRadius: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // PLACEHOLDER THUMBNAIL
  // ==========================================
  Widget _buildPlaceholderThumbnail() {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        Icons.image_not_supported_outlined,
        color: Colors.grey.shade400,
        size: 30,
      ),
    );
  }
}
