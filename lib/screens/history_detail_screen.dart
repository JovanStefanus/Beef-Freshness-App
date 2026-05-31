import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/history_model.dart';
import '../services/history_service.dart';
import '../services/detector_service.dart';

class HistoryDetailScreen extends StatelessWidget {
  final HistoryModel history;

  const HistoryDetailScreen({super.key, required this.history});

  Color _getColor(String label) {
    switch (label.toLowerCase()) {
      case 'fresh':      return const Color(0xFF2E7D32);
      case 'half-fresh': return const Color(0xFFF57F17);
      case 'spoiled':    return const Color(0xFFC62828);
      default:           return Colors.grey;
    }
  }

  String _getEmoji(String label) {
    switch (label.toLowerCase()) {
      case 'fresh':      return '✅';
      case 'half-fresh': return '⚠️';
      case 'spoiled':    return '❌';
      default:           return '❓';
    }
  }

  Map<String, String> _getInfo(String label) {
    switch (label.toLowerCase()) {
      case 'fresh':
        return {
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
              '• Bekukan di freezer (-18°C) untuk penyimpanan lebih lama\n'
              '• Cuci tangan dan peralatan masak setelah menangani daging mentah',
        };
      case 'half-fresh':
        return {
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
              '• Jika ragu, lebih baik tidak dikonsumsi',
        };
      case 'spoiled':
        return {
          'description':
              'Daging dalam kondisi BUSUK dan TIDAK LAYAK dikonsumsi. '
              'Bakteri patogen telah berkembang biak secara masif. '
              'Mengonsumsi daging busuk dapat menyebabkan keracunan makanan '
              'serius yang membutuhkan penanganan medis.',
          'signs':
              '• Warna berubah menjadi abu-abu, kehijauan, atau sangat gelap\n'
              '• Tekstur sangat lembek, berlendir, dan mudah hancur\n'
              '• Permukaan berlendir dan licin\n'
              '• Bau sangat menyengat dan tidak sedap\n'
              '• Mungkin terlihat jamur atau perubahan warna tidak normal',
          'advice':
              '• JANGAN dikonsumsi dalam kondisi apapun\n'
              '• JANGAN memasak untuk "menyelamatkan" daging\n'
              '• Buang segera dengan membungkus rapat\n'
              '• Cuci tangan dengan sabun setelah memegang daging ini\n'
              '• Bersihkan semua peralatan yang terkena daging ini',
        };
      default:
        return {
          'description': 'Tidak dapat menentukan kondisi daging.',
          'signs': '-',
          'advice': 'Coba foto ulang dengan pencahayaan lebih baik.',
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor(history.label);
    final dateStr = DateFormat('EEEE, dd MMMM yyyy – HH:mm').format(history.timestamp);
    final info = _getInfo(history.label);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFB71C1C),
        title: const Text(
          'Detail Riwayat',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.white),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Hapus Riwayat'),
                  content: const Text('Yakin ingin menghapus riwayat ini?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Batal'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Hapus', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await HistoryService().deleteHistory(history.id);
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tanggal
            Row(
              children: [
                const Icon(Icons.access_time, size: 16, color: Color(0xFF9E9E9E)),
                const SizedBox(width: 6),
                Text(
                  dateStr,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Gambar
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: File(history.imagePath).existsSync()
                  ? Image.file(
                      File(history.imagePath),
                      width: double.infinity,
                      height: 280,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: double.infinity,
                      height: 200,
                      color: Colors.grey[200],
                      child: const Icon(Icons.image_not_supported, size: 60, color: Colors.grey),
                    ),
            ),
            const SizedBox(height: 20),

            // Status utama
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color, width: 2),
              ),
              child: Column(
                children: [
                  Text(_getEmoji(history.label), style: const TextStyle(fontSize: 52)),
                  const SizedBox(height: 8),
                  Text(
                    history.label,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: history.confidence,
                      minHeight: 10,
                      backgroundColor: color.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Keyakinan: ${(history.confidence * 100).toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 14,
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Kondisi Daging
            _buildInfoCard(
              icon: Icons.info_outline_rounded,
              title: 'Kondisi Daging',
              content: info['description']!,
              color: color,
            ),
            const SizedBox(height: 12),

            // Ciri-ciri
            _buildInfoCard(
              icon: Icons.search_rounded,
              title: 'Ciri-ciri yang Terdeteksi',
              content: info['signs']!,
              color: color,
            ),
            const SizedBox(height: 12),

            // Saran
            _buildInfoCard(
              icon: Icons.lightbulb_outline_rounded,
              title: 'Saran & Tindakan',
              content: info['advice']!,
              color: color,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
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
}