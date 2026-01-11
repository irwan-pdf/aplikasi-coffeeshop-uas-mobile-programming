import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../db/database_helper.dart';
import '../models/coffee_menu.dart';

class AddCoffeeScreen extends StatefulWidget {
  final CoffeeMenu? coffee;
  const AddCoffeeScreen({super.key, this.coffee});

  @override
  State<AddCoffeeScreen> createState() => _AddCoffeeScreenState();
}

class _AddCoffeeScreenState extends State<AddCoffeeScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();

  String? _selectedImagePath;
  final DatabaseHelper _dbHelper = DatabaseHelper();
  bool _isSaving = false; // Biar tombol ga bisa diklik 2x

  @override
  void initState() {
    super.initState();
    // Mode Edit: Isi form dengan data lama
    if (widget.coffee != null) {
      _nameController.text = widget.coffee!.name;
      _descController.text = widget.coffee!.description;
      _priceController.text = widget.coffee!.price.toString();
      _selectedImagePath = widget.coffee!.imageUrl;
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _selectedImagePath = pickedFile.path;
      });
    }
  }

  void _saveCoffee() async {
    if (_formKey.currentState!.validate()) {
      // 1. Cek Gambar
      if (_selectedImagePath == null || _selectedImagePath!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Gambar wajib dipilih!"),
              backgroundColor: Colors.red),
        );
        return;
      }

      // 2. Mulai Loading (Biar user tau lagi proses)
      setState(() {
        _isSaving = true;
      });

      try {
        // Trik: Hapus titik/koma kalau user iseng ngetik "45.000"
        String cleanPrice =
            _priceController.text.replaceAll('.', '').replaceAll(',', '');

        final coffee = CoffeeMenu(
          id: widget.coffee?.id, // ID lama wajib dibawa pas Edit!
          name: _nameController.text,
          description: _descController.text,
          price: int.parse(cleanPrice),
          imageUrl: _selectedImagePath!,
        );

        if (widget.coffee == null) {
          // INSERT
          await _dbHelper.insertCoffee(coffee);
        } else {
          // UPDATE
          await _dbHelper.updateCoffee(coffee);
        }

        // 3. Selesai & Kembali
        if (!mounted) return;
        Navigator.pop(context, true); // Kirim sinyal sukses
      } catch (e) {
        // 4. Kalau Error, Jangan Freeze! Tampilkan Pesan.
        setState(() {
          _isSaving = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text("Gagal menyimpan: $e"),
              backgroundColor: Colors.red),
        );
        print("Error saving coffee: $e"); // Cek error di terminal debug
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.coffee == null ? 'Tambah Menu' : 'Edit Menu'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // AREA GAMBAR
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: double.infinity,
                    height: 200,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.shade300),
                      image: _getImageProvider(),
                    ),
                    child: _selectedImagePath == null
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo,
                                  size: 50, color: Colors.grey),
                              SizedBox(height: 10),
                              Text("Tap to upload image",
                                  style: TextStyle(color: Colors.grey)),
                            ],
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // INPUT DATA
              const Text("Nama Kopi",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              _buildTextField(
                  _nameController, "Ex: Caramel Macchiato", Icons.coffee),

              const SizedBox(height: 20),
              const Text("Harga (Rp)",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              _buildTextField(_priceController, "Ex: 25000 (Tanpa Titik)",
                  Icons.attach_money,
                  isNumber: true),

              const SizedBox(height: 20),
              const Text("Deskripsi",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              _buildTextField(
                  _descController, "Ex: Manis dan creamy...", Icons.description,
                  maxLines: 3),

              const SizedBox(height: 40),

              // TOMBOL SIMPAN
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isSaving
                      ? null
                      : _saveCoffee, // Disable kalau lagi loading
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC67C4E),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15)),
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(
                          color: Colors.white) // Loading Muter
                      : const Text("SIMPAN MENU",
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  DecorationImage? _getImageProvider() {
    if (_selectedImagePath != null && _selectedImagePath!.isNotEmpty) {
      if (_selectedImagePath!.startsWith('http')) {
        return DecorationImage(
            image: NetworkImage(_selectedImagePath!), fit: BoxFit.cover);
      } else {
        return DecorationImage(
            image: FileImage(File(_selectedImagePath!)), fit: BoxFit.cover);
      }
    }
    return null;
  }

  Widget _buildTextField(
      TextEditingController controller, String hint, IconData icon,
      {bool isNumber = false, int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400),
        prefixIcon: Icon(icon, color: const Color(0xFFC67C4E)),
        filled: true,
        fillColor: const Color(0xFFFAFAFA),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.grey.shade200)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Color(0xFFC67C4E))),
      ),
      validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
    );
  }
}
