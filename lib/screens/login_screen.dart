import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart'; // 1. WAJIB IMPORT INI
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isObscure = true;

  // 2. TAMBAHAN: INIT STATE (Dijalankan pertama kali saat halaman dibuka)
  @override
  void initState() {
    super.initState();
    _cekIzinLokasi(); // Panggil fungsi izin di sini
  }

  // 3. TAMBAHAN: FUNGSI MEMANCING POP-UP IZIN
  Future<void> _cekIzinLokasi() async {
    // Cek status izin sekarang
    LocationPermission permission = await Geolocator.checkPermission();

    // Kalau belum dikasih izin (denied), minta izin (request)
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    // Kalau user nolak permanen, kita bisa cuekin dulu atau kasih notif (opsional)
  }

  void _login() async {
    setState(() => _isLoading = true);
    // Loading cepet aja 1.5 detik
    await Future.delayed(const Duration(milliseconds: 1500));

    String username = _usernameController.text.trim();
    String password = _passwordController.text.trim();

    if (username.toLowerCase() == 'irwan' && password == '123') {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profileName', "Irwan");
      await prefs.setBool('isLogin', true);

      if (!mounted) return;
      // Pake pushReplacement biar gak bisa back ke login
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Login Gagal! Cek Info Demo di atas."),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Ambil ukuran layar
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. BACKGROUND IMAGE (FIXED DI BELAKANG)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: size.height * 0.5, // Setengah layar atas
            child: Image.network(
              "https://images.unsplash.com/photo-1497935586351-b67a49e012bf?q=80&w=1000&auto=format&fit=crop",
              fit: BoxFit.cover,
            ),
          ),

          // 2. GRADIENT GELAP (Biar tulisan kebaca kalau ada)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: size.height * 0.5,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.5)],
                ),
              ),
            ),
          ),

          // 3. FORM LOGIN (SCROLLABLE - ANTI GARIS KUNING)
          SingleChildScrollView(
            child: Column(
              children: [
                // Spacer Transparan (Biar gambar di atas kelihatan)
                SizedBox(height: size.height * 0.35),

                // KARTU PUTIH (FORM)
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(30)),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black26,
                          blurRadius: 20,
                          offset: Offset(0, -5))
                    ],
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                  // Constraints ini bikin dia minimal menuhin layar bawah, tapi bisa memanjang (Scroll)
                  constraints: BoxConstraints(
                    minHeight: size.height * 0.65,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // HEADER TEKS
                      const Text(
                        "Halo, Selamat Datang!",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF2F2D2C),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Rasakan kenikmatan Kopi terbaik di setiap tegukan",
                        style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                      ),

                      const SizedBox(height: 30),

                      // INFO DEMO BOX
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF4E0),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: const Color(0xFFC67C4E).withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.key_rounded,
                                color: Color(0xFFC67C4E)),
                            const SizedBox(width: 15),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text("Akses Demo :",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: Color(0xFF2F2D2C))),
                                SizedBox(height: 2),
                                Text("User: irwan  |  Pass: 123",
                                    style: TextStyle(
                                        fontSize: 13, color: Colors.black54)),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      // INPUT USERNAME
                      TextField(
                        controller: _usernameController,
                        decoration: InputDecoration(
                          labelText: "Username",
                          prefixIcon: const Icon(Icons.person_outline,
                              color: Color(0xFFC67C4E)),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15)),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                                color: Color(0xFFC67C4E), width: 2),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // INPUT PASSWORD
                      TextField(
                        controller: _passwordController,
                        obscureText: _isObscure,
                        decoration: InputDecoration(
                          labelText: "Password",
                          prefixIcon: const Icon(Icons.lock_outline,
                              color: Color(0xFFC67C4E)),
                          suffixIcon: IconButton(
                            icon: Icon(
                                _isObscure
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.grey),
                            onPressed: () =>
                                setState(() => _isObscure = !_isObscure),
                          ),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15)),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                                color: Color(0xFFC67C4E), width: 2),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                      ),

                      const SizedBox(height: 40),

                      // TOMBOL LOGIN
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFC67C4E),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15)),
                            elevation: 5,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2.5))
                              : const Text(
                                  "Masuk Aplikasi",
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),

                      // Tambahan space bawah biar enak discroll
                      const SizedBox(height: 50),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
