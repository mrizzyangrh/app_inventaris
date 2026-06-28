// lib/main.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'screens/splash_screen.dart';

void main() async {
  // Wajib untuk inisialisasi Hive sebelum aplikasi berjalan
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  
  // Membuka box (tabel database) bernama 'inventarisBox'
  await Hive.openBox('inventarisBox');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Inventaris App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      // Mengarahkan tampilan pertama ke Splash Screen
      home: const SplashScreen(),
    );
  }
}