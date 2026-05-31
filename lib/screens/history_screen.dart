import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/history_service.dart';
import '../models/history_model.dart';
import 'history_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final HistoryService _service = HistoryService();
  List<HistoryModel> _histories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final data = await _service.getHistory();
    setState(() {
      _histories = data;
      _isLoading = false;
    });
  }

  Future<void> _deleteHistory(String id) async {
    await _service.deleteHistory(id);
    _loadHistory();
  }

  Future<void> _clearAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Semua Riwayat'),
        content: const Text('Yakin ingin menghapus semua riwayat deteksi?'),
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
      await _service.clearAll();
      _loadHistory();
    }
  }

  Color _getLabelColor(String label) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFB71C1C)))
          : _histories.isEmpty
              ? _buildEmpty()
              : Column(
                  children: [
                    // Tombol hapus semua
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${_histories.length} hasil deteksi',
                            style: const TextStyle(
                              color: Color(0xFF757575),
                              fontSize: 13,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _clearAll,
                            icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                            label: const Text(
                              'Hapus Semua',
                              style: TextStyle(color: Colors.red, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _loadHistory,
                        color: const Color(0xFFB71C1C),
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _histories.length,
                          itemBuilder: (_, i) => _buildItem(_histories[i]),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildItem(HistoryModel h) {
    final color = _getLabelColor(h.label);
    final dateStr = DateFormat('dd MMM yyyy, HH:mm').format(h.timestamp);

    return Dismissible(
      key: Key(h.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => _deleteHistory(h.id),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => HistoryDetailScreen(history: h),
          ),
        ).then((_) => _loadHistory()),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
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
          child: Row(
            children: [
              // Thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: File(h.imagePath).existsSync()
                    ? Image.file(
                        File(h.imagePath),
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: 70,
                        height: 70,
                        color: Colors.grey[200],
                        child: const Icon(Icons.image_not_supported, color: Colors.grey),
                      ),
              ),
              const SizedBox(width: 14),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(_getEmoji(h.label), style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 6),
                        Text(
                          h.label,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Keyakinan: ${(h.confidence * 100).toStringAsFixed(1)}%',
                      style: const TextStyle(fontSize: 13, color: Color(0xFF757575)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dateStr,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_rounded, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text(
            'Belum ada riwayat deteksi',
            style: TextStyle(fontSize: 16, color: Color(0xFF9E9E9E)),
          ),
          const SizedBox(height: 8),
          const Text(
            'Mulai deteksi daging dari menu Beranda',
            style: TextStyle(fontSize: 13, color: Color(0xFFBDBDBD)),
          ),
        ],
      ),
    );
  }
}