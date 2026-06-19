// lib/screens/result_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import '../data/disease_info.dart';

class ResultScreen extends StatelessWidget {
  final Map<String, dynamic> result;
  final File imageFile;

  const ResultScreen({Key? key, required this.result, required this.imageFile})
      : super(key: key);

  // ==========================================
  // GET STATUS COLOR
  // ==========================================
  Color _getStatusColor() {
    String confidenceLevel = result['confidenceLevel'] ?? 'LOW';
    switch (confidenceLevel) {
      case 'HIGH':
        return Colors.green;
      case 'MEDIUM':
        return Colors.orange;
      case 'LOW':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // ==========================================
  // GET STATUS ICON
  // ==========================================
  IconData _getStatusIcon() {
    String confidenceLevel = result['confidenceLevel'] ?? 'LOW';
    switch (confidenceLevel) {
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
    // Handle error status
    if (result['status'] == 'error') {
      return _buildErrorScreen(context);
    }

    Color statusColor = _getStatusColor();

    return Scaffold(
      appBar: AppBar(
        title: const Text('SIPADI - Hasil Deteksi'),
        backgroundColor: statusColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image Preview
            _buildImageSection(),

            // Main Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Result Card
                  _buildResultCard(context, statusColor),

                  // Alternatives (if MEDIUM confidence)
                  if (result['showAlternatives'] == true) ...[
                    const SizedBox(height: 16),
                    _buildAlternativesCard(),
                  ],

                  // Suggestions (if actionRequired)
                  if (result['actionRequired'] == true) ...[
                    const SizedBox(height: 16),
                    _buildSuggestionsCard(),
                  ],

                  // Metadata
                  const SizedBox(height: 16),
                  _buildMetadataCard(),

                  // Disease Information (if confident enough)
                  if (result['predictedClass'] != null &&
                      result['confidenceLevel'] != 'LOW') ...[
                    const SizedBox(height: 16),
                    _buildDiseaseInfoCard(),
                  ],

                  // Action Buttons
                  const SizedBox(height: 20),
                  _buildActionButtons(context),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // ERROR SCREEN
  // ==========================================
  Widget _buildErrorScreen(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Error'), backgroundColor: Colors.red),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 80, color: Colors.red),
              const SizedBox(height: 20),
              Text(
                result['message'] ?? 'Terjadi kesalahan',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Kembali'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // IMAGE SECTION
  // ==========================================
  Widget _buildImageSection() {
    return Container(
      height: 300,
      decoration: BoxDecoration(
        image: DecorationImage(image: FileImage(imageFile), fit: BoxFit.cover),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.black.withAlpha(179)],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // RESULT CARD
  // ==========================================
  Widget _buildResultCard(BuildContext context, Color statusColor) {
    IconData statusIcon = _getStatusIcon();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Status Icon
            Icon(statusIcon, size: 64, color: statusColor),
            const SizedBox(height: 12),

            // Title
            Text(
              result['title'] ?? 'Hasil',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),

            const SizedBox(height: 8),

            // Confidence Badge
            _buildConfidenceBadge(statusColor),

            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),

            // Main Result (Predicted Class)
            if (result['predictedClass'] != null) ...[
              _buildMainResult(),
              const SizedBox(height: 16),
            ],

            // Message
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                result['message'] ?? '',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // CONFIDENCE BADGE
  // ==========================================
  Widget _buildConfidenceBadge(Color color) {
    String level = result['confidenceLevel'] ?? 'UNKNOWN';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(51),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(width: 6),
          Text(
            'Confidence: $level',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // MAIN RESULT (PREDICTED CLASS)
  // ==========================================
  Widget _buildMainResult() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200, width: 2),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 8),
              Text(
                'Hasil Deteksi',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.blue.shade900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Disease Name
          Text(
            result['predictedClass'] ?? 'Unknown',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade900,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 8),

          // Confidence Score
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.bar_chart, size: 20, color: Colors.blue.shade700),
              const SizedBox(width: 6),
              Text(
                'Confidence: ${result['confidencePercentage'] ?? '0%'}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.blue.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ALTERNATIVES CARD
  // ==========================================
  Widget _buildAlternativesCard() {
    List alternatives = result['alternatives'] ?? [];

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
                const SizedBox(width: 8),
                Text(
                  'Kemungkinan Lain',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...alternatives.asMap().entries.map((entry) {
              int index = entry.key;
              Map<String, dynamic> alt = entry.value;

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    // Rank Badge
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.orange.shade300,
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange.shade900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Disease Name
                    Expanded(
                      child: Text(
                        alt['label'] ?? 'Unknown',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    // Percentage
                    Text(
                      alt['percentage'] ?? '0%',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange.shade700,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // SUGGESTIONS CARD
  // ==========================================
  Widget _buildSuggestionsCard() {
    List suggestions = result['suggestions'] ?? [];

    if (suggestions.isEmpty) return const SizedBox.shrink();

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
                Text(
                  'Saran',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...suggestions
                .map(
                  (suggestion) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Colors.black,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            suggestion,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade700,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // METADATA CARD
  // ==========================================
  Widget _buildMetadataCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Informasi Teknis',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 12),
            _buildMetadataRow(
              Icons.speed,
              'Waktu Inferensi',
              '${result['inferenceTime'] ?? 0} ms',
            ),
            const SizedBox(height: 8),
            _buildMetadataRow(
              Icons.access_time,
              'Timestamp',
              _formatTimestamp(result['timestamp']),
            ),
            const SizedBox(height: 8),
            _buildMetadataRow(
                Icons.model_training, 'Model', 'Fine-Tuned EfficientNet-B0'),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // METADATA ROW
  // ==========================================
  Widget _buildMetadataRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade800,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // FORMAT TIMESTAMP
  // ==========================================
  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'N/A';
    try {
      DateTime dt = DateTime.parse(timestamp);
      return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'N/A';
    }
  }

  // ==========================================
  // ACTION BUTTONS
  // ==========================================
  Widget _buildActionButtons(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.home, size: 24),
        label: const Text(
          'Kembali ke Beranda',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // DISEASE INFORMATION CARD - NEW!
  // ==========================================
  Widget _buildDiseaseInfoCard() {
    String predictedClass = result['predictedClass'];
    DiseaseInfo? diseaseInfo = getDiseaseInfo(predictedClass);

    // Jika tidak ada info atau daun sehat, tidak perlu tampilkan
    if (diseaseInfo == null || predictedClass == 'Daun Padi Sehat') {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.medical_services,
                  color: Colors.red.shade700,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Informasi Penyakit',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade900,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),

            // Description
            _buildInfoSection(
              title: 'Deskripsi',
              content: diseaseInfo.description,
              color: Colors.blue,
            ),

            const SizedBox(height: 16),

            // Symptoms
            _buildInfoSection(
              title: 'Gejala & Ciri-ciri',
              items: diseaseInfo.symptoms,
              color: Colors.orange,
            ),

            const SizedBox(height: 16),

            // Treatments - HIGHLIGHTED
            _buildTreatmentSection(diseaseInfo.treatments),

            const SizedBox(height: 16),

            // Preventions
            _buildInfoSection(
              title: 'Pencegahan',
              items: diseaseInfo.preventions,
              color: Colors.green,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // INFO SECTION (for Description, Symptoms, Preventions)
  // ==========================================
  // Helper method to darken a color
  Color _darkenColor(Color color, double amount) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }

  Widget _buildInfoSection({
    required String title,
    String? content,
    List<String>? items,
    required Color color,
  }) {
    // Create darker shades for text
    final Color colorDarker = _darkenColor(color, 0.35);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(77)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: colorDarker,
            ),
          ),
          const SizedBox(height: 8),

          // Content (jika ada)
          if (content != null)
            Text(
              content,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade800,
                height: 1.5,
              ),
            ),

          // Items list (jika ada)
          if (items != null) ...[
            const SizedBox(height: 4),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 6),
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: colorDarker,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade800,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // TREATMENT SECTION - HIGHLIGHTED VERSION
  // ==========================================
  Widget _buildTreatmentSection(List<String> treatments) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.red.shade50, Colors.red.shade100],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade300, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withAlpha(25),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cara Penanganan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.red.shade900,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: treatments.asMap().entries.map((entry) {
                int index = entry.key;
                String treatment = entry.value;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Number Badge
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.red.shade700,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Treatment text
                      Expanded(
                        child: Text(
                          treatment,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade900,
                            height: 1.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
