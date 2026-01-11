import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Import wajib
import 'screens/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Vibe Coffee', // Nama App Keren
      theme: ThemeData(
        useMaterial3: true,

        // --- MAGIC FONT (POPPINS) ---
        // Satu baris ini mengubah font seluruh aplikasi jadi estetik
        textTheme: GoogleFonts.poppinsTextTheme(),
        // ----------------------------

        scaffoldBackgroundColor:
            const Color(0xFFF9F9F9), // Abu sangat muda (Clean)
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFC67C4E), // Warna Tembaga Utama
          primary: const Color(0xFFC67C4E),
          secondary: const Color(0xFFEDD6C8), // Krem muda
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent, // AppBar transparan biar modern
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: Colors.black),
          titleTextStyle: TextStyle(
              color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
