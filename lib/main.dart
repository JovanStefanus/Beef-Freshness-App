import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';  // ← TAMBAH
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();         // ← TAMBAH
  await initializeDateFormatting('id', null);        // ← TAMBAH
  runApp(const BeefFreshnessApp());
}

class BeefFreshnessApp extends StatelessWidget {
  const BeefFreshnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Beef Freshness Detector',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB71C1C),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
    );
  }
}