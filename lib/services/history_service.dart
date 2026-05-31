import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import '../models/history_model.dart';

class HistoryService {
  static const String _key = 'beef_history';

  // Simpan history
  Future<void> saveHistory(HistoryModel history) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getHistory();
    list.insert(0, history); // terbaru di atas
    final encoded = list.map((h) => jsonEncode(h.toJson())).toList();
    await prefs.setStringList(_key, encoded);
  }

  // Ambil semua history
  Future<List<HistoryModel>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];
    return list.map((s) => HistoryModel.fromJson(jsonDecode(s))).toList();
  }

  // Hapus satu history
  Future<void> deleteHistory(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getHistory();
    list.removeWhere((h) => h.id == id);
    final encoded = list.map((h) => jsonEncode(h.toJson())).toList();
    await prefs.setStringList(_key, encoded);
  }

  // Hapus semua history
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  // Salin gambar ke storage permanen
  Future<String> saveImage(String sourcePath) async {
    final dir = await getApplicationDocumentsDirectory();
    final fileName = 'beef_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final destPath = '${dir.path}/$fileName';
    await File(sourcePath).copy(destPath);
    return destPath;
  }
}