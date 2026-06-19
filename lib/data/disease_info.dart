// lib/data/disease_info.dart

/// ============================================================================
/// DATABASE INFORMASI PENYAKIT DAUN PADI
/// ============================================================================

class DiseaseInfo {
  final String name;
  final String description;
  final List<String> symptoms;
  final List<String> treatments;
  final List<String> preventions;

  DiseaseInfo({
    required this.name,
    required this.description,
    required this.symptoms,
    required this.treatments,
    required this.preventions,
  });
}

/// ============================================================================
/// DATA PENYAKIT PADI
/// ============================================================================
final Map<String, DiseaseInfo> diseaseDatabase = {
  // ==========================================================================
  // 1. BACTERIAL LEAF BLIGHT (Hawar Daun Bakteri)
  // ==========================================================================
  'Hawar Daun Bakteri': DiseaseInfo(
    name: 'Hawar Daun Bakteri',
    description:
        'Hawar Daun Bakteri adalah penyakit yang disebabkan oleh bakteri. '
        'Penyakit ini menyerang daun padi dan bisa membuat hasil panen turun '
        'sampai 70% kalau tidak segera ditangani. Penyakit ini mudah menyebar '
        'lewat air, hujan, dan angin, terutama saat musim hujan.',
    symptoms: [
      'Muncul garis-garis basah di ujung atau pinggir daun',
      'Warna daun berubah dari hijau menjadi kuning, lalu oranye',
      'Di pagi hari, terlihat tetesan cairan putih susu di daun yang sakit',
      'Daun mengkerut, layu, dan mati dari ujung ke pangkal',
      'Ada bekas luka berbentuk huruf V dari ujung daun',
      'Pada bibit muda, bisa menyebabkan tanaman layu total dan mati',
      'Daun menjadi cokelat dan jumlah anakan berkurang',
    ],
    treatments: [
      'Potong dan bakar bagian daun yang sudah terinfeksi',
      'Semprot dengan obat pembasmi bakteri yang mengandung tembaga',
      'Gunakan antibiotik khusus tanaman seperti Streptomycin',
      'Rendam benih dengan larutan pemutih sebelum ditanam',
      'Kurangi tinggi air di sawah saat penyakit menyerang',
      'Kurangi penggunaan pupuk urea karena bisa memperparah penyakit',
      'Perbaiki saluran air agar sawah tidak terlalu becek',
    ],
    preventions: [
      'Gunakan bibit padi jenis yang tahan terhadap penyakit ini',
      'Pilih bibit yang sehat dan bersertifikat resmi',
      'Atur jarak tanam yang cukup (25-30 cm) agar ada sirkulasi udara',
      'Jangan terlalu banyak memberi pupuk urea',
      'Atur pengairan dengan baik, jangan sampai tergenang berlebihan',
      'Bakar jerami dan sisa tanaman setelah panen',
      'Ganti jenis tanaman selama 1-2 musim (rotasi tanaman)',
      'Jangan potong ujung bibit saat tanam karena bisa jadi jalan masuk bakteri',
    ],
  ),

  // ==========================================================================
  // 2. BROWN SPOT (Bercak Cokelat)
  // ==========================================================================
  'Bercak Cokelat': DiseaseInfo(
    name: 'Bercak Cokelat',
    description: 'Bercak Cokelat adalah penyakit yang disebabkan oleh jamur. '
        'Biasanya menyerang tanaman padi yang kekurangan nutrisi atau pupuk. '
        'Penyakit ini bisa menyerang dari fase bibit sampai berbuah, '
        'membuat gabah menjadi hampa dan hasil panen menurun.',
    symptoms: [
      'Muncul bercak-bercak cokelat berbentuk bulat atau lonjong di daun',
      'Bagian tengah bercak berwarna abu-abu keputihan',
      'Ada lingkaran kuning di sekitar bercak',
      'Bercak-bercak bisa menyatu menjadi lebih besar',
      'Daun menguning, mengering, dan akhirnya rontok',
      'Pada bibit, daun bisa melengkung dan tumbuh tidak normal',
      'Gabah padi yang terinfeksi berwarna cokelat kehitaman dan hampa',
      'Sawah yang parah terlihat seperti terbakar dari jauh',
    ],
    treatments: [
      'Semprot dengan obat jamur (fungisida) seperti Mancozeb atau Tricyclazole',
      'Ulangi penyemprotan setiap 7-14 hari tergantung tingkat keparahan',
      'Tambah pemberian pupuk NPK yang seimbang',
      'Berikan pupuk tambahan terutama Kalium (K) dan Silika',
      'Potong dan bakar daun yang sudah parah terinfeksi',
      'Perbaiki saluran air jika sawah terlalu becek',
      'Berikan kapur pada tanah untuk memperbaiki kondisi tanah',
    ],
    preventions: [
      'Gunakan benih yang berkualitas baik dan bersertifikat',
      'Rendam benih dengan obat jamur sebelum ditanam',
      'Rendam benih di air hangat (53-54°C) selama 10-12 menit',
      'Berikan pupuk yang cukup dan seimbang sesuai kebutuhan tanaman',
      'Tambahkan pupuk Silika untuk memperkuat daun',
      'Jaga kelembaban sawah, jangan terlalu basah',
      'Bersihkan gulma dan sisa tanaman yang terinfeksi',
      'Pilih jenis padi yang tahan terhadap bercak cokelat',
      'Hindari menanam padi terus-menerus di lahan kering',
    ],
  ),

  // ==========================================================================
  // 3. HEALTHY RICE LEAF (Daun Sehat)
  // ==========================================================================
  'Daun Padi Sehat': DiseaseInfo(
    name: 'Daun Padi Sehat',
    description: 'Selamat! Daun padi Anda dalam kondisi sehat dan normal. '
        'Tidak ada tanda-tanda penyakit atau serangan hama yang terdeteksi. '
        'Pertahankan kondisi ini dengan terus merawat tanaman secara rutin '
        'dan memantau perkembangannya secara berkala.',
    symptoms: [
      'Daun berwarna hijau segar dan merata tanpa bercak',
      'Tidak ada perubahan warna yang tidak normal',
      'Pertumbuhan daun normal, tegak, dan proporsional',
      'Tekstur daun halus, lentur, dan tidak kering',
      'Tidak ada tanda layu, menggulung, atau rusak',
      'Ujung daun tidak menguning atau mengering',
      'Tidak terlihat hama atau serangga di permukaan daun',
    ],
    treatments: [
      'Tidak perlu penanganan khusus karena tanaman sehat',
      'Lanjutkan perawatan rutin seperti biasa',
      'Pantau tanaman secara berkala untuk deteksi dini penyakit',
      'Pertahankan pemberian pupuk yang seimbang',
      'Pastikan pengairan tetap optimal dan teratur',
    ],
    preventions: [
      'Lanjutkan cara bertani yang sudah terbukti baik',
      'Berikan pupuk NPK sesuai kebutuhan tanaman',
      'Jaga kelembaban tanah yang pas (tidak terlalu basah/kering)',
      'Pantau tanaman minimal 2 kali seminggu',
      'Lakukan pencegahan hama dan penyakit sebelum terjadi',
      'Jaga kebersihan sawah dari gulma dan sisa tanaman',
      'Gunakan bibit unggul dan bersertifikat',
      'Atur jarak tanam yang ideal agar udara bisa bersirkulasi',
    ],
  ),

  // ==========================================================================
  // 4. LEAF BLAST (Blas Daun)
  // ==========================================================================
  'Blas Daun': DiseaseInfo(
    name: 'Blas Daun',
    description:
        'Blas Daun adalah penyakit paling berbahaya pada padi yang disebabkan oleh jamur. '
        'Penyakit ini bisa menyerang daun, leher malai, dan batang. '
        'Jika tidak ditangani, bisa menyebabkan kehilangan panen sampai 50% atau lebih, '
        'terutama saat tanaman sedang berbunga.',
    symptoms: [
      'Muncul bercak berbentuk wajik atau mata di daun',
      'Ukuran bercak sekitar 0.5-1.5 cm dengan bagian tengah abu-abu',
      'Pinggiran bercak berwarna cokelat kemerahan yang jelas',
      'Bercak-bercak bisa menyatu dan menutupi seluruh permukaan daun',
      'Daun menjadi kering, menggulung, dan mati',
      'Pada serangan parah, tanaman muda bisa mati total seperti terbakar',
      'Leher malai berwarna cokelat dan patah, gabah menjadi hampa',
      'Ruas batang menghitam dan mudah patah',
    ],
    treatments: [
      'Semprot dengan obat jamur seperti Tricyclazole atau Isoprothiolane',
      'Untuk kasus parah, gunakan Azoxystrobin',
      'Rendam benih dengan obat jamur sebelum tanam',
      'Semprot pada pagi atau sore hari agar obat terserap maksimal',
      'Ulangi penyemprotan setiap 7-10 hari sampai terkendali',
      'Waktu penting: saat malai mulai keluar dan bunga mekar',
      'Tambahkan pupuk Kalium untuk memperkuat tanaman',
      'Perbaiki saluran air dan jaga genangan air stabil',
      'Potong dan bakar daun/malai yang sudah parah',
    ],
    preventions: [
      'Gunakan jenis padi yang tahan terhadap penyakit blas',
      'Rendam benih dengan obat jamur sebelum ditanam',
      'Jangan terlalu banyak memberi pupuk urea',
      'Atur jarak tanam yang lebar (30x30 cm) agar udara lancar',
      'Jaga kelembaban tidak terlalu tinggi',
      'Jangan menanam terlalu terlambat dari jadwal',
      'Ganti jenis tanaman sesekali (rotasi)',
      'Bersihkan jerami dan gulma setelah panen',
      'Pantau tanaman terutama saat fase pertumbuhan dan berbunga',
      'Ganti jenis obat jamur sesekali agar tidak kebal',
    ],
  ),

  // ==========================================================================
  // 5. RICE HISPA (Hama Kumbang Hispa)
  // ==========================================================================
  'Hama Kumbang Hispa': DiseaseInfo(
    name: 'Hama Kumbang Hispa',
    description: 'Hama Kumbang Hispa adalah HAMA (serangga), bukan penyakit. '
        'Berupa kumbang kecil berwarna biru kehitaman dengan duri-duri di tubuhnya. '
        'Kumbang dewasa mengikis permukaan daun, sedangkan ulatnya menggerek di dalam daun. '
        'Serangan hama ini bisa menurunkan hasil panen karena daun rusak dan tidak bisa berfotosintesis.',
    symptoms: [
      'Muncul garis-garis putih memanjang sejajar tulang daun',
      'Permukaan daun seperti tergores atau terkelupas',
      'Ulat membuat terowongan di dalam daun berupa jalur putih bening',
      'Jalur putih terlihat mengkilap seperti perak',
      'Daun mengering, menguning, dan berwarna kecokelatan',
      'Pertumbuhan tanaman terhambat dan anakan berkurang',
      'Sawah yang parah terlihat seperti terbakar atau hangus',
      'Bisa terlihat kumbang kecil berduri berwarna biru-hitam di daun',
      'Tanaman muda lebih mudah rusak parah',
    ],
    treatments: [
      'Semprot dengan insektisida seperti Carbofuran atau Fipronil',
      'Gunakan insektisida sistemik seperti Imidacloprid',
      'Semprot pada pagi hari saat serangga aktif',
      'Ulangi penyemprotan setiap 10-14 hari jika masih banyak',
      'Tangkap kumbang dewasa dengan tangan atau jaring di pagi hari',
      'Gunakan lampu perangkap di malam hari untuk menangkap serangga',
      'Potong ujung daun yang ada ulatnya sebelum tanam',
      'Potong dan bakar daun yang sudah parah',
      'Seret tali yang dicelup minyak tanah melintasi sawah',
    ],
    preventions: [
      'Pilih jenis padi yang tidak disukai hama ini',
      'Jangan menanam terlalu rapat',
      'Jangan terlalu banyak memberi pupuk urea',
      'Bersihkan gulma, jerami, dan tunggul padi lama',
      'Tanam lebih awal untuk menghindari puncak populasi hama',
      'Gunakan lampu perangkap untuk memantau jumlah hama',
      'Tanam serempak dengan petani sekitar untuk memutus siklus hama',
      'Atur pengairan dengan baik dan teratur',
      'Manfaatkan musuh alami seperti laba-laba dan capung',
      'Pantau tanaman terutama saat masa pertumbuhan anakan',
    ],
  ),

  // ==========================================================================
  // 6. SHEATH BLIGHT (Hawar Pelepah)
  // ==========================================================================
  'Hawar Pelepah': DiseaseInfo(
    name: 'Hawar Pelepah',
    description:
        'Hawar Pelepah adalah penyakit yang disebabkan oleh jamur yang hidup di tanah. '
        'Jamur ini bisa bertahan lama di tanah dalam bentuk bulatan kecil (sklerotia). '
        'Penyakit ini menyerang pelepah daun dan batang, terutama saat cuaca lembab dan hangat. '
        'Bisa menyebabkan kehilangan panen sampai 50% pada kondisi yang parah.',
    symptoms: [
      'Muncul bercak lonjong berwarna hijau keabu-abuan berair di pelepah daun',
      'Bercak biasanya muncul di dekat permukaan air',
      'Bercak membesar dan berubah jadi abu-abu keputihan dengan pinggir cokelat',
      'Pola seperti kulit ular di daun yang terinfeksi',
      'Infeksi menyebar dari bawah ke atas mengikuti kelembaban',
      'Terlihat benang-benang jamur putih seperti sarang laba-laba di pelepah',
      'Terbentuk bulatan jamur kecil berwarna cokelat',
      'Daun dan pelepah bisa robek, patah, atau tanaman rebah',
      'Pada serangan parah, malai tidak keluar sempurna dan gabah hampa',
    ],
    treatments: [
      'Semprot dengan obat jamur seperti Validamycin atau Hexaconazole',
      'Gunakan kombinasi obat jamur untuk hasil lebih baik',
      'Semprot pada bagian pelepah dan batang (bukan hanya daun)',
      'Waktu penting: saat malai mulai terbentuk sampai keluar',
      'Ulangi penyemprotan setiap 10-14 hari sampai terkendali',
      'Kurangi tinggi air dan biarkan sawah agak kering',
      'Perbaiki saluran air untuk mengurangi kelembaban',
      'Tambahkan pupuk Kalium untuk memperkuat batang',
      'Potong dan bakar bagian tanaman yang terinfeksi',
      'Bisa juga gunakan agen hayati Trichoderma sebagai alternatif',
    ],
    preventions: [
      'Pilih jenis padi yang lebih tahan (padi hibrida biasanya lebih kuat)',
      'Atur jarak tanam yang tidak terlalu rapat (25-30 cm)',
      'Jangan menanam terlalu padat',
      'Jaga tinggi air di sawah tidak terlalu tinggi',
      'Jangan terlalu banyak memberi pupuk urea',
      'Keringkan sawah secara berkala untuk mengurangi kelembaban',
      'Bajak dalam di musim kemarau untuk mengubur jamur',
      'Bakar jerami dan sisa tanaman setelah panen',
      'Ganti jenis tanaman sesekali (hindari kedelai, jagung, tebu)',
      'Jangan biarkan air dari sawah yang sakit mengalir ke sawah sehat',
      'Pantau tanaman terutama saat berbunga sampai gabah mengisi',
    ],
  ),
};

/// ============================================================================
/// FUNGSI BANTUAN
/// ============================================================================

/// Mendapatkan informasi penyakit berdasarkan nama
DiseaseInfo? getDiseaseInfo(String diseaseName) {
  return diseaseDatabase[diseaseName];
}

/// Mendapatkan semua nama penyakit
List<String> getAllDiseaseNames() {
  return diseaseDatabase.keys.toList();
}
