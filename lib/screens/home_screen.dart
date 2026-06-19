// lib/screens/home_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/classifier.dart';
import '../services/history_service.dart';
import 'result_screen.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ==========================================
  // PROPERTIES
  // ==========================================
  final RiceDiseaseClassifier _classifier = RiceDiseaseClassifier();
  final ImagePicker _imagePicker = ImagePicker();
  final HistoryService _historyService = HistoryService();

  bool _isModelLoading = true;
  bool _isProcessing = false;
  File? _selectedImage;
  String? _loadingMessage;
  String _imageSource = 'gallery'; // Track sumber foto

  // ==========================================
  // LIFECYCLE METHODS
  // ==========================================
  @override
  void initState() {
    super.initState();
    _initializeModel();
  }

  @override
  void dispose() {
    _classifier.dispose();
    super.dispose();
  }

  // ==========================================
  // INITIALIZE MODEL
  // ==========================================
  Future<void> _initializeModel() async {
    setState(() {
      _isModelLoading = true;
      _loadingMessage = 'Memuat model TFLite...';
    });

    try {
      bool success = await _classifier.loadModel();

      if (success) {
        setState(() => _loadingMessage = null);
      } else {
        _showSnackBar('❌ Gagal memuat model', Colors.red);
        setState(
          () => _loadingMessage = 'Gagal memuat model. Coba restart aplikasi.',
        );
      }
    } catch (e) {
      _showSnackBar('❌ Error: $e', Colors.red);
      setState(() => _loadingMessage = 'Error: $e');
    } finally {
      setState(() => _isModelLoading = false);
    }
  }

  // ==========================================
  // REQUEST PERMISSIONS
  // ==========================================
  Future<bool> _requestPermissions() async {
    PermissionStatus cameraStatus = await Permission.camera.request();

    if (!cameraStatus.isGranted) {
      _showSnackBar('⚠️ Izin kamera diperlukan', Colors.orange);
      return false;
    }

    return true;
  }

  // ==========================================
  // PICK IMAGE FROM CAMERA
  // ==========================================
  Future<void> _pickImageFromCamera() async {
    bool hasPermission = await _requestPermissions();
    if (!hasPermission) return;

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _imageSource = 'camera';
        });
        await _processImage();
      }
    } catch (e) {
      _showSnackBar('❌ Error mengambil foto: $e', Colors.red);
    }
  }

  // ==========================================
  // PICK IMAGE FROM GALLERY
  // ==========================================
  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _imageSource = 'gallery';
        });
        await _processImage();
      }
    } catch (e) {
      _showSnackBar('❌ Error memilih gambar: $e', Colors.red);
    }
  }

  // ==========================================
  // PROCESS IMAGE WITH CLASSIFIER
  // ==========================================
  Future<void> _processImage() async {
    if (_selectedImage == null) return;

    setState(() => _isProcessing = true);

    try {
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('🔄 Memproses gambar...'),
                ],
              ),
            ),
          ),
        ),
      );

      // Run classification
      Map<String, dynamic> result = await _classifier.classifyImage(
        _selectedImage!,
      );

      // Close loading dialog
      if (mounted) Navigator.pop(context);

      // Simpan ke riwayat jika berhasil
      if (result['status'] == 'success') {
        await _historyService.saveHistoryItem(
          result: result,
          imagePath: _selectedImage!.path,
          imageSource: _imageSource,
        );
      }

      // Navigate to result screen
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ResultScreen(result: result, imageFile: _selectedImage!),
          ),
        ).then((_) {
          // Reset image saat kembali dari result screen
          if (mounted) {
            setState(() {
              _selectedImage = null;
            });
          }
        });
      }
    } catch (e) {
      // Close loading dialog
      if (mounted) Navigator.pop(context);

      _showSnackBar('❌ Error: $e', Colors.red);
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  // ==========================================
  // NAVIGATE TO HISTORY SCREEN
  // ==========================================
  void _openHistoryScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const HistoryScreen(),
      ),
    );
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
  // BUILD UI
  // ==========================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SIPADI'),
        centerTitle: true,
        elevation: 0,
      ),
      body: _isModelLoading ? _buildLoadingWidget() : _buildMainContent(),
    );
  }

  // ==========================================
  // LOADING WIDGET
  // ==========================================
  Widget _buildLoadingWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 20),
          Text(
            _loadingMessage ?? '🔄 Memuat model...',
            style: const TextStyle(fontSize: 16),
            textAlign: TextAlign.center,
          ),
          if (_loadingMessage != null &&
              _loadingMessage!.contains('Error')) ...[
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _initializeModel,
              child: const Text('Coba Lagi'),
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // MAIN CONTENT
  // ==========================================
  Widget _buildMainContent() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Card
            _buildHeaderCard(),
            const SizedBox(height: 24),

            // Image Preview (if selected)
            if (_selectedImage != null) ...[
              _buildImagePreview(),
              const SizedBox(height: 20),
            ],

            // Action Buttons
            _buildActionButtons(),

            const SizedBox(height: 30),

            // Instructions Card
            _buildInstructionsCard(),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // HEADER CARD
  // ==========================================
  Widget _buildHeaderCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade700, Colors.green.shade500],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(24),
        child: const Column(
          children: [
            Icon(Icons.grass, size: 64, color: Colors.white),
            SizedBox(height: 12),
            Text(
              'SIPADI',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Sistem Identifikasi Penyakit Daun Padi',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // IMAGE PREVIEW
  // ==========================================
  Widget _buildImagePreview() {
    return Card(
      elevation: 4,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Image.file(
            _selectedImage!,
            height: 300,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.green.shade50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.check_circle,
                  color: Colors.green.shade700,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Gambar siap diproses',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ACTION BUTTONS
  // ==========================================
  Widget _buildActionButtons() {
    return Column(
      children: [
        // Camera Button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton.icon(
            onPressed: _isProcessing ? null : _pickImageFromCamera,
            icon: const Icon(Icons.camera_alt, size: 28),
            label: const Text(
              'Ambil Foto',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Gallery Button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: OutlinedButton.icon(
            onPressed: _isProcessing ? null : _pickImageFromGallery,
            icon: const Icon(Icons.photo_library, size: 28),
            label: const Text(
              'Pilih dari Galeri',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // History Button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: OutlinedButton.icon(
            onPressed: _openHistoryScreen,
            icon: Icon(Icons.history, size: 28, color: Colors.green.shade700),
            label: Text(
              'Riwayat Deteksi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green.shade700,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.green.shade700, width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // INSTRUCTIONS CARD
  // ==========================================
  Widget _buildInstructionsCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                Text(
                  'Tips Pengambilan Foto',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...[
              'Pastikan foto adalah daun padi (bukan objek lain)',
              'Fokuskan pada daun yang menunjukkan gejala penyakit',
              'Ambil foto dengan pencahayaan yang cukup & natural (outdoor)',
              'Jarak ideal: 10-20 cm dari objek',
              'Hindari foto yang blur atau terlalu gelap',
              'Gunakan latar belakang yang kontras',
            ].map(
              (tip) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontSize: 16)),
                    Expanded(
                      child: Text(
                        tip,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
