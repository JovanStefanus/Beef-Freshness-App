import 'package:flutter/material.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          _buildIntro(),
          const SizedBox(height: 20),
          _buildCategory(
            emoji: '✅',
            title: 'Daging Segar',
            color: const Color(0xFF2E7D32),
            items: [
              _GuideItem(icon: Icons.color_lens_outlined, title: 'Warna',
                  desc: 'Merah cerah dan merata. Warna ini berasal dari mioglobin yang masih aktif bereaksi dengan oksigen, menandakan daging baru dipotong dan belum teroksidasi berlebihan.'),
              _GuideItem(icon: Icons.touch_app_outlined, title: 'Tekstur',
                  desc: 'Padat, kenyal, dan elastis. Jika ditekan dengan jari, daging kembali ke bentuk semula dengan cepat. Ini tanda serat otot masih utuh dan belum mengalami degradasi protein.'),
              _GuideItem(icon: Icons.water_drop_outlined, title: 'Kelembaban',
                  desc: 'Permukaan sedikit lembab secara alami, bukan berlendir. Cairan yang keluar (drip) jernih dan sedikit, bukan keruh atau berwarna.'),
              _GuideItem(icon: Icons.air_outlined, title: 'Aroma',
                  desc: 'Aroma khas daging segar yang netral. Tidak ada bau asam, busuk, atau menyengat. Bau sedikit "metalik" pada daging merah adalah normal.'),
              _GuideItem(icon: Icons.opacity_outlined, title: 'Lemak',
                  desc: 'Lemak berwarna putih krem hingga kuning pucat dan memiliki tekstur padat. Lemak yang sehat tidak berbau tengik.'),
            ],
          ),
          const SizedBox(height: 16),
          _buildCategory(
            emoji: '⚠️',
            title: 'Daging Kurang Segar',
            color: const Color(0xFFF57F17),
            items: [
              _GuideItem(icon: Icons.color_lens_outlined, title: 'Warna',
                  desc: 'Berubah menjadi merah kecoklatan, merah gelap, atau abu-abu di beberapa bagian. Perubahan warna ini akibat oksidasi mioglobin menjadi metmioglobin yang tidak dapat mengikat oksigen.'),
              _GuideItem(icon: Icons.touch_app_outlined, title: 'Tekstur',
                  desc: 'Mulai melunak dan kurang elastis. Jika ditekan, butuh waktu lebih lama untuk kembali ke bentuk semula atau bahkan tidak kembali sama sekali.'),
              _GuideItem(icon: Icons.water_drop_outlined, title: 'Kelembaban',
                  desc: 'Permukaan mulai terasa sedikit lengket atau licin. Cairan yang keluar lebih banyak dan mulai terlihat keruh.'),
              _GuideItem(icon: Icons.air_outlined, title: 'Aroma',
                  desc: 'Mulai tercium bau asam ringan atau bau yang sedikit berbeda dari daging segar. Ini tanda aktivitas bakteri sudah dimulai.'),
              _GuideItem(icon: Icons.opacity_outlined, title: 'Lemak',
                  desc: 'Lemak mulai terlihat kekuningan lebih pekat dan bisa sedikit berbau tengik jika dicium dari dekat.'),
            ],
          ),
          const SizedBox(height: 16),
          _buildCategory(
            emoji: '❌',
            title: 'Daging Busuk',
            color: const Color(0xFFC62828),
            items: [
              _GuideItem(icon: Icons.color_lens_outlined, title: 'Warna',
                  desc: 'Berubah drastis menjadi abu-abu gelap, kehijauan, atau hitam. Warna abnormal ini adalah tanda bakteri pembusuk telah merusak struktur protein dan pigmen daging secara masif.'),
              _GuideItem(icon: Icons.touch_app_outlined, title: 'Tekstur',
                  desc: 'Sangat lembek, berlendir, dan mudah hancur. Serat daging telah rusak total akibat enzim bakterial yang memecah protein.'),
              _GuideItem(icon: Icons.water_drop_outlined, title: 'Kelembaban',
                  desc: 'Permukaan sangat berlendir dan licin. Cairan yang keluar berwarna keruh, kekuningan, atau kemerahan, dan berbau tidak sedap.'),
              _GuideItem(icon: Icons.air_outlined, title: 'Aroma',
                  desc: 'Bau sangat menyengat, busuk, dan tidak tertahankan. Aroma ini berasal dari gas H₂S, amonia, dan senyawa organik lain yang dihasilkan oleh bakteri pembusuk.'),
              _GuideItem(icon: Icons.opacity_outlined, title: 'Lemak',
                  desc: 'Lemak berwarna kuning tua atau kehijauan, sangat berbau tengik, dan mungkin terlihat berjamur.'),
            ],
          ),
          const SizedBox(height: 16),
          _buildTipsCard(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildIntro() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEF9A9A)),
      ),
      child: const Row(
        children: [
          Text('🥩', style: TextStyle(fontSize: 36)),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Panduan Ciri-Ciri Daging Sapi',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFFB71C1C),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Pelajari cara membedakan daging segar, kurang segar, dan busuk secara visual untuk keamanan pangan Anda.',
                  style: TextStyle(fontSize: 13, color: Color(0xFF616161), height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategory({
    required String emoji,
    required String title,
    required Color color,
    required List<_GuideItem> items,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          // Items
          ...items.asMap().entries.map((entry) {
            final isLast = entry.key == items.length - 1;
            final item = entry.value;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(item.icon, color: color, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: color,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.desc,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF616161),
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Divider(height: 1, color: Colors.grey[100], indent: 14, endIndent: 14),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTipsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF90CAF9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.tips_and_updates_rounded, color: Color(0xFF1565C0)),
              SizedBox(width: 8),
              Text(
                'Tips Penyimpanan Daging',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Color(0xFF1565C0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...[
            '🌡️ Simpan di kulkas (0–4°C) maksimal 2 hari setelah pembelian',
            '❄️ Bekukan di freezer (-18°C) untuk penyimpanan hingga 6 bulan',
            '🛍️ Bungkus rapat dengan plastik wrap sebelum disimpan',
            '🚫 Jangan simpan daging yang sudah dicairkan (thawed) lalu dibekukan kembali',
            '🧊 Cairkan daging beku di kulkas, bukan di suhu ruang',
            '🛒 Beli daging di tempat terpercaya dengan rantai dingin yang terjaga',
          ].map((tip) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              tip,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF1565C0),
                height: 1.5,
              ),
            ),
          )),
        ],
      ),
    );
  }
}

class _GuideItem {
  final IconData icon;
  final String title;
  final String desc;
  const _GuideItem({required this.icon, required this.title, required this.desc});
}