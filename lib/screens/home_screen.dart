import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/detector_service.dart';
import '../services/history_service.dart';
import '../models/history_model.dart';
import 'result_screen.dart';
import 'history_screen.dart';
import 'guide_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DetectorService _detector = DetectorService();
  final HistoryService _historyService = HistoryService();
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _detector.loadModel();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 90,
      );
      if (picked == null) return;

      setState(() => _isLoading = true);

      final result = await _detector.detect(File(picked.path));

      // Simpan gambar permanen & history
      final savedPath = await _historyService.saveImage(picked.path);
      if (result != null) {
        final history = HistoryModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          imagePath: savedPath,
          label: result.label,
          confidence: result.confidence,
          timestamp: DateTime.now(),
        );
        await _historyService.saveHistory(history);
      }

      if (!mounted) return;
      setState(() => _isLoading = false);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            imageFile: File(savedPath),
            result: result,
          ),
        ),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Widget _buildHomeContent() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 160,
              height: 160,
              decoration: const BoxDecoration(
                color: Color(0xFFFFEBEE),
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Image.asset(
                  'assets/beef_icon.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Deteksi Kesegaran\nDaging Sapi',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF212121),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Ambil foto atau pilih dari galeri\nuntuk mendeteksi kesegaran daging',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Color(0xFF757575)),
            ),
            const SizedBox(height: 48),
            _buildButton(
              icon: Icons.camera_alt_rounded,
              label: 'Ambil Foto',
              color: const Color(0xFFB71C1C),
              onTap: () => _pickImage(ImageSource.camera),
            ),
            const SizedBox(height: 16),
            _buildButton(
              icon: Icons.photo_library_rounded,
              label: 'Pilih dari Galeri',
              color: const Color(0xFF37474F),
              onTap: () => _pickImage(ImageSource.gallery),
            ),
            if (_isLoading) ...[
              const SizedBox(height: 32),
              const CircularProgressIndicator(color: Color(0xFFB71C1C)),
              const SizedBox(height: 12),
              const Text('Menganalisis gambar...'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : onTap,
        icon: Icon(icon, color: Colors.white),
        label: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomeContent(),
      const HistoryScreen(),
      const GuideScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFB71C1C),
        title: Text(
          ['Beef Freshness', 'Riwayat', 'Panduan'][_selectedIndex],
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        selectedItemColor: const Color(0xFFB71C1C),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_rounded),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_rounded),
            label: 'Panduan',
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _detector.dispose();
    super.dispose();
  }
}