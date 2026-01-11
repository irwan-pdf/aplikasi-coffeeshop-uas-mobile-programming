import 'dart:async';
import 'package:flutter/material.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double _opacity = 0.0;

  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 500), () {
      setState(() {
        _opacity = 1.0;
      });
    });

    Timer(const Duration(seconds: 4), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Background Putih Bersih
      body: Stack(
        children: [
          // 1. GAMBAR BACKGROUND (Yang Terang/Bright)
          SizedBox(
            height: double.infinity,
            width: double.infinity,
            child: Image.network(
              // Gambar Kopi Bright & Clean (Latte Art on Light Table)
              "https://images.unsplash.com/photo-1509042239860-f550ce710b93?q=80&w=1000&auto=format&fit=crop",
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(color: Colors.white);
              },
            ),
          ),

          // 2. WHITE OVERLAY (Biar teks makin kebaca & kesan bersih)
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withOpacity(0.3), // Atas agak transparan
                  Colors.white.withOpacity(0.9), // Bawah putih pekat
                  Colors.white, // Paling bawah putih total
                ],
                stops: const [
                  0.0,
                  0.6,
                  1.0
                ], // Gradasi mulai putih di tengah ke bawah
              ),
            ),
          ),

          // 3. KONTEN TENGAH
          Center(
            child: AnimatedOpacity(
              duration: const Duration(seconds: 2),
              opacity: _opacity,
              curve: Curves.easeOut,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 100), // Dorong agak ke bawah

                  // LOGO (Warna Coklat di atas Putih)
                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white, // Lingkaran Putih
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFC67C4E).withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        )
                      ],
                    ),
                    child: const Icon(
                      Icons.coffee_rounded,
                      size: 80,
                      color: Color(0xFFC67C4E), // Ikon Coklat
                    ),
                  ),

                  const SizedBox(height: 30),

                  // JUDUL APP (Warna Gelap)
                  const Text(
                    "Vibe Coffee",
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF2F2D2C), // Hitam Kopi
                      letterSpacing: 1.0,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // TAGLINE
                  Text(
                    "Start your day with a smile.",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600], // Abu-abu
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 4. FOOTER
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: AnimatedOpacity(
              duration: const Duration(seconds: 2),
              opacity: _opacity,
              child: Column(
                children: [
                  const Text(
                    "Created by Irwan",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey, // Abu-abu gelap
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Indikator Garis
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFC67C4E),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
