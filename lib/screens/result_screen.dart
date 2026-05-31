import 'dart:io';
import 'package:flutter/material.dart';
import '../services/detector_service.dart';

class ResultScreen extends StatelessWidget {
  final File imageFile;
  final DetectionResult? result;

  const ResultScreen({
    super.key,
    required this.imageFile,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFB71C1C),
        title: const Text(
          'Hasil Deteksi',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(
                imageFile,
                width: double.infinity,
                height: 280,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 24),
            result == null ? _buildNoDetection() : _buildResult(result!),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                label: const Text(
                  'Deteksi Gambar Lain',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB71C1C),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResult(DetectionResult result) {
    final info = _getInfo(result.label);
    return Column(
      children: [
        // Status utama
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: result.color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: result.color, width: 2),
          ),
          child: Column(
            children: [
              Text(info['emoji']!, style: const TextStyle(fontSize: 52)),
              const SizedBox(height: 8),
              Text(
                result.label,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: result.color,
                ),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: result.confidence,
                  minHeight: 10,
                  backgroundColor: result.color.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(result.color),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Keyakinan: ${(result.confidence * 100).toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 14,
                  color: result.color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Deskripsi & alasan
        _buildInfoCard(
          icon: Icons.info_outline_rounded,
          title: 'Kondisi Daging',
          content: info['description']!,
          color: result.color,
        ),
        const SizedBox(height: 12),

        // Ciri-ciri
        _buildInfoCard(
          icon: Icons.search_rounded,
          title: 'Ciri-ciri yang Terdeteksi',
          content: info['signs']!,
          color: result.color,
        ),
        const SizedBox(height: 12),

        // Saran
        _buildInfoCard(
          icon: Icons.lightbulb_outline_rounded,
          title: 'Saran & Tindakan',
          content: info['advice']!,
          color: result.color,
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF424242),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoDetection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFEEEEEE),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        children: [
          Text('🤔', style: TextStyle(fontSize: 52)),
          SizedBox(height: 12),
          Text(
            'Tidak Terdeteksi',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Daging tidak terdeteksi pada gambar ini.\n\n'
            '• Pastikan daging terlihat jelas dan tidak terpotong\n'
            '• Gunakan pencahayaan yang cukup\n'
            '• Hindari gambar yang buram atau terlalu jauh\n'
            '• Coba ambil foto dari jarak 20-30 cm',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF757575), height: 1.6),
          ),
        ],
      ),
    );
  }

  Map<String, String> _getInfo(String label) {
    switch (label.toLowerCase()) {
      case 'fresh':
        return {
          'emoji': '✅',
          'description':
              'Daging dalam kondisi SEGAR dan layak dikonsumsi. '
              'Daging segar memiliki warna merah cerah alami yang menandakan '
              'kandungan mioglobin masih baik. Tekstur padat dan elastis '
              'menunjukkan bahwa serat otot masih utuh dan belum mengalami '
              'degradasi.',
          'signs':
              '• Warna merah cerah dan merata\n'
              '• Tekstur padat dan elastis saat ditekan\n'
              '• Permukaan sedikit lembab namun tidak berlendir\n'
              '• Tidak ada perubahan warna kehijauan atau kecoklatan\n'
              '• Aroma segar khas daging',
          'advice':
              '• Daging aman untuk langsung diolah dan dikonsumsi\n'
              '• Simpan di kulkas (0–4°C) jika tidak langsung dimasak\n'
              '• Konsumsi dalam 1–2 hari jika disimpan di kulkas\n'
              '• Bekukan di freezer (-18°C) jika ingin disimpan lebih lama (hingga 6 bulan)\n'
              '• Cuci tangan dan peralatan masak setelah menangani daging mentah',
        };
      case 'half-fresh':
        return {
          'emoji': '⚠️',
          'description':
              'Daging dalam kondisi KURANG SEGAR dan kualitasnya mulai '
              'menurun. Proses oksidasi dan aktivitas bakteri telah dimulai '
              'menyebabkan perubahan warna dan tekstur. Daging masih bisa '
              'dikonsumsi namun harus segera diolah dengan pemasakan '
              'yang matang sempurna.',
          'signs':
              '• Warna mulai berubah menjadi merah kecoklatan atau pudar\n'
              '• Tekstur mulai melunak dan kurang elastis\n'
              '• Permukaan mungkin sedikit lengket\n'
              '• Aroma mulai sedikit berubah dari aroma segar normal\n'
              '• Mungkin ada bintik-bintik kecoklatan di beberapa area',
          'advice':
              '• Segera olah dan masak hingga matang sempurna (>75°C)\n'
              '• JANGAN dikonsumsi mentah atau setengah matang\n'
              '• Tidak disarankan untuk disimpan kembali di kulkas\n'
              '• Cuci bersih daging sebelum dimasak\n'
              '• Jika ragu, lebih baik tidak dikonsumsi untuk menghindari risiko keracunan\n'
              '• Pertimbangkan untuk tidak memberikan kepada anak-anak, lansia, atau orang dengan imun lemah',
        };
      case 'spoiled':
        return {
          'emoji': '❌',
          'description':
              'Daging dalam kondisi BUSUK dan TIDAK LAYAK dikonsumsi. '
              'Bakteri patogen seperti Salmonella, E. coli, dan Listeria '
              'telah berkembang biak secara masif. Mengonsumsi daging busuk '
              'dapat menyebabkan keracunan makanan serius yang membutuhkan '
              'penanganan medis.',
          'signs':
              '• Warna berubah menjadi abu-abu, kehijauan, atau sangat gelap\n'
              '• Tekstur sangat lembek, berlendir, dan mudah hancur\n'
              '• Permukaan berlendir dan licin\n'
              '• Bau sangat menyengat dan tidak sedap\n'
              '• Mungkin terlihat jamur atau perubahan warna yang tidak normal',
          'advice':
              '• JANGAN dikonsumsi dalam kondisi apapun\n'
              '• JANGAN mencoba memasak untuk "menyelamatkan" daging — racun bakteri tidak hilang dengan pemasakan\n'
              '• Buang segera dengan membungkus rapat agar tidak mencemari lingkungan\n'
              '• Cuci tangan dengan sabun setelah memegang daging busuk\n'
              '• Bersihkan dan disinfeksi semua peralatan dan permukaan yang terkena daging ini\n'
              '• Jika sudah terlanjur dikonsumsi dan muncul gejala mual/muntah, segera ke dokter',
        };
      default:
        return {
          'emoji': '❓',
          'description': 'Tidak dapat menentukan kondisi daging.',
          'signs': '-',
          'advice': 'Coba foto ulang dengan pencahayaan lebih baik.',
        };
    }
  }
}