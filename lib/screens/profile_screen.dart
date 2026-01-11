import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // DATA DEFAULT
  final String _defaultName = "Irwansyah Maulana";
  final String _defaultNPM = "23670065";
  final String _defaultProdi = "Informatika";
  final String _defaultKelas = "3A";
  final String _defaultEmail = "irwansyahmaulana543@gmail.com";

  // Controller
  late TextEditingController _nameController;
  late TextEditingController _npmController;
  late TextEditingController _prodiController;
  late TextEditingController _kelasController;
  late TextEditingController _emailController;

  String _imagePath = "";
  bool _isEditing = false;
  bool _isLoadingData = true; // Loading state biar gak kedip

  @override
  void initState() {
    super.initState();
    // Inisialisasi controller
    _nameController = TextEditingController(text: _defaultName);
    _npmController = TextEditingController(text: _defaultNPM);
    _prodiController = TextEditingController(text: _defaultProdi);
    _kelasController = TextEditingController(text: _defaultKelas);
    _emailController = TextEditingController(text: _defaultEmail);

    _loadProfileData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _npmController.dispose();
    _prodiController.dispose();
    _kelasController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  // 1. LOAD DATA
  void _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      _imagePath = prefs.getString('profileImage') ?? "";

      // Load Data Teks
      String savedName = prefs.getString('pName') ?? _defaultName;
      _nameController.text = savedName.isEmpty ? _defaultName : savedName;

      String savedNPM = prefs.getString('pNPM') ?? _defaultNPM;
      _npmController.text = savedNPM.isEmpty ? _defaultNPM : savedNPM;

      String savedProdi = prefs.getString('pProdi') ?? _defaultProdi;
      _prodiController.text = savedProdi.isEmpty ? _defaultProdi : savedProdi;

      String savedKelas = prefs.getString('pKelas') ?? _defaultKelas;
      _kelasController.text = savedKelas.isEmpty ? _defaultKelas : savedKelas;

      String savedEmail = prefs.getString('pEmail') ?? _defaultEmail;
      _emailController.text = savedEmail.isEmpty ? _defaultEmail : savedEmail;

      _isLoadingData = false; // Data siap
    });
  }

  // 2. SIMPAN DATA
  void _saveProfileData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('pName', _nameController.text);
    await prefs.setString('pNPM', _npmController.text);
    await prefs.setString('pProdi', _prodiController.text);
    await prefs.setString('pKelas', _kelasController.text);
    await prefs.setString('pEmail', _emailController.text);

    if (_imagePath.isNotEmpty) {
      await prefs.setString('profileImage', _imagePath);
    }
    await prefs.setString('profileName', _nameController.text);

    setState(() {
      _isEditing = false;
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Data berhasil disimpan! 👌")),
    );
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _imagePath = image.path;
      });
    }
  }

  void _logout(BuildContext context) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi Logout"),
        content: const Text("Yakin mau keluar?"),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text("Keluar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLogin', false);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingData) {
      return const Scaffold(
        backgroundColor: Color(0xFFF9F9F9),
        body:
            Center(child: CircularProgressIndicator(color: Color(0xFFC67C4E))),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: const Text("Profil Mahasiswa",
            style: TextStyle(
                color: Color(0xFF2F2D2C),
                fontWeight: FontWeight.bold,
                fontSize: 18)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
                _isEditing ? Icons.save_rounded : Icons.edit_note_rounded,
                color: const Color(0xFFC67C4E),
                size: 28),
            onPressed: () {
              if (_isEditing)
                _saveProfileData();
              else
                setState(() => _isEditing = true);
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 20),

            // --- FOTO PROFIL (ASSET UTAMA) ---
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5))
                      ],
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: const Color(0xFFC67C4E), width: 2),
                        image: _imagePath.isNotEmpty
                            ? DecorationImage(
                                image: FileImage(
                                    File(_imagePath)), // Kalau user ganti foto
                                fit: BoxFit.cover)
                            : const DecorationImage(
                                image: AssetImage(
                                    "assets/profile.jpg"), // DEFAULT DARI ASSET
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),
                  ),
                  if (_isEditing)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Color(0xFFC67C4E),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.camera_alt,
                              color: Colors.white, size: 16),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // --- NAMA UTAMA ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: _isEditing
                  ? TextField(
                      controller: _nameController,
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(
                        hintText: "Nama Lengkap",
                        isDense: true,
                        focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Color(0xFFC67C4E))),
                      ),
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2F2D2C)),
                    )
                  : Text(
                      _nameController.text,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF2F2D2C)),
                      textAlign: TextAlign.center,
                    ),
            ),
            const SizedBox(height: 5),
            const Text("Universitas PGRI Semarang",
                style: TextStyle(color: Colors.grey, fontSize: 13)),

            const SizedBox(height: 25),

            // --- DATA LENGKAP ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Data Akademik",
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey)),
                      if (_isEditing)
                        const Text("Mode Edit ✏️",
                            style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFFC67C4E),
                                fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _buildEditableCard(
                      Icons.badge_rounded, "NPM", _npmController),
                  _buildEditableCard(Icons.computer_rounded, "Program Studi",
                      _prodiController),
                  _buildEditableCard(
                      Icons.class_rounded, "Kelas", _kelasController),
                  _buildEditableCard(
                      Icons.email_rounded, "Email", _emailController),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // --- TOMBOL LOGOUT ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
              child: SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton.icon(
                  onPressed: () => _logout(context),
                  icon: const Icon(Icons.logout_rounded,
                      color: Colors.white, size: 20),
                  label: const Text("Keluar Akun",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFED5151),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 3,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
            Center(
                child: Text("Vibe Coffee App v1.0",
                    style: TextStyle(color: Colors.grey[400], fontSize: 11))),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildEditableCard(
      IconData icon, String label, TextEditingController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 3))
        ],
        border: _isEditing
            ? Border.all(color: const Color(0xFFC67C4E).withOpacity(0.5))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFC67C4E).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFFC67C4E), size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label,
                    style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 10,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                _isEditing
                    ? SizedBox(
                        height: 25,
                        child: TextField(
                          controller: controller,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Color(0xFF2F2D2C)),
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                            border: InputBorder.none,
                          ),
                        ),
                      )
                    : Text(controller.text,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Color(0xFF2F2D2C))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
