import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/coffee_menu.dart';
import '../db/database_helper.dart';
import 'add_coffee_screen.dart';
import 'checkout_screen.dart';

class DetailCoffeeScreen extends StatefulWidget {
  final CoffeeMenu coffee;
  const DetailCoffeeScreen({super.key, required this.coffee});

  @override
  State<DetailCoffeeScreen> createState() => _DetailCoffeeScreenState();
}

class _DetailCoffeeScreenState extends State<DetailCoffeeScreen> {
  final _dbHelper = DatabaseHelper();
  late CoffeeMenu _coffee;
  bool _isFavorite = false;

  String _selectedSize = 'M';
  final List<String> _sizes = ['S', 'M', 'L'];
  final Map<String, String> _sizeLabels = {
    'S': 'Kecil',
    'M': 'Sedang',
    'L': 'Besar'
  };

  @override
  void initState() {
    super.initState();
    _coffee = widget.coffee;
    _checkFavoriteStatus();
  }

  void _checkFavoriteStatus() {
    setState(() {
      _isFavorite = _coffee.isFavorite == 1;
    });
  }

  void _toggleFavorite() async {
    await _dbHelper.toggleFavorite(_coffee.id!, _coffee.isFavorite);
    _refreshCurrentCoffee();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(
              _isFavorite ? "Dihapus dari Favorit 💔" : "Masuk Favorit ❤️"),
          duration: const Duration(seconds: 1)),
    );
  }

  Future<void> _refreshCurrentCoffee() async {
    final updatedData = await _dbHelper.getCoffeeById(_coffee.id!);
    if (updatedData != null) {
      setState(() {
        _coffee = updatedData;
        _checkFavoriteStatus();
      });
    }
  }

  void _deleteCoffee() async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Menu Ini?"),
        content: Text("Menu '${_coffee.name}' akan dihapus permanen."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Batal", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Hapus", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _dbHelper.deleteCoffee(_coffee.id!);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Menu berhasil dihapus!"),
          backgroundColor: Colors.red));
    }
  }

  // --- LOGIKA MENU TITIK 3 ---
  void _onMenuSelected(String value) async {
    if (value == 'edit') {
      final result = await Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => AddCoffeeScreen(coffee: _coffee)));
      if (result == true) _refreshCurrentCoffee();
    } else if (value == 'delete') {
      _deleteCoffee();
    }
  }

  void _goToCheckout() {
    int finalPrice = _coffee.price;
    if (_selectedSize == 'S') finalPrice -= 5000;
    if (_selectedSize == 'L') finalPrice += 5000;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutScreen(
          coffee: _coffee,
          size: _selectedSize,
          itemPrice: finalPrice,
        ),
      ),
    );
  }

  String _formatRupiah(int price) {
    String priceStr = price.toString();
    String result = '';
    int count = 0;
    for (int i = priceStr.length - 1; i >= 0; i--) {
      count++;
      result = priceStr[i] + result;
      if (count == 3 && i > 0) {
        result = '.$result';
        count = 0;
      }
    }
    return 'Rp $result';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 350.0, // Sedikit lebih tinggi biar gambar puas
            pinned: true,
            backgroundColor: Colors.white,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.black, size: 20),
                    onPressed: () => Navigator.pop(context)),
              ),
            ),
            actions: [
              // TOMBOL FAVORIT
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    icon: Icon(
                        _isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: _isFavorite ? Colors.red : Colors.black),
                    onPressed: _toggleFavorite,
                  ),
                ),
              ),
              // TOMBOL TITIK 3 (MENU EDIT & DELETE)
              Padding(
                padding: const EdgeInsets.only(right: 12.0, left: 4.0),
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.black),
                    onSelected: _onMenuSelected,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    itemBuilder: (BuildContext context) =>
                        <PopupMenuEntry<String>>[
                      const PopupMenuItem<String>(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, color: Colors.blue, size: 20),
                            SizedBox(width: 10),
                            Text('Edit Menu'),
                          ],
                        ),
                      ),
                      const PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red, size: 20),
                            SizedBox(width: 10),
                            Text('Hapus Menu',
                                style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _coffee.imageUrl.isNotEmpty
                  ? (_coffee.imageUrl.startsWith('http')
                      ? CachedNetworkImage(
                          imageUrl: _coffee.imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (c, u) =>
                              Container(color: Colors.grey[200]),
                          errorWidget: (c, u, e) => const Center(
                              child:
                                  Icon(Icons.broken_image, color: Colors.grey)))
                      : Image.file(File(_coffee.imageUrl), fit: BoxFit.cover))
                  : Container(color: const Color(0xFFC67C4E)),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(20),
              child: Container(
                height: 20,
                width: double.infinity,
                decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(30))),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                          child: Text(_coffee.name,
                              style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF2F2D2C)))),
                      const Row(children: [
                        Icon(Icons.star_rounded, color: Colors.amber, size: 28),
                        SizedBox(width: 4),
                        Text("4.8",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 18))
                      ]),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(_formatRupiah(_coffee.price),
                      style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFC67C4E))),
                  const SizedBox(height: 25),

                  // GARIS PEMBATAS
                  Divider(thickness: 1, color: Colors.grey[200]),
                  const SizedBox(height: 20),

                  const Text("Deskripsi",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2F2D2C))),
                  const SizedBox(height: 10),
                  Text(
                      _coffee.description.isEmpty
                          ? "Tidak ada deskripsi tersedia."
                          : _coffee.description,
                      style: TextStyle(
                          color: Colors.grey[600], height: 1.6, fontSize: 15),
                      textAlign: TextAlign.justify),
                  const SizedBox(height: 25),
                  const Text("Pilih Ukuran",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2F2D2C))),
                  const SizedBox(height: 15),
                  _buildSizeSelector(),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        child: SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton.icon(
            onPressed: _goToCheckout,
            icon: const Icon(Icons.shopping_cart_checkout_rounded,
                color: Colors.white),
            label: const Text("Beli Sekarang",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC67C4E),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 2),
          ),
        ),
      ),
    );
  }

  Widget _buildSizeSelector() {
    return Row(
      children: _sizes.map((size) {
        bool isSelected = _selectedSize == size;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _selectedSize = size),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10),
              height: 70,
              decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFC67C4E) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: isSelected
                          ? const Color(0xFFC67C4E)
                          : Colors.grey.shade300,
                      width: 2)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(size,
                      style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.bold,
                          fontSize: 18)),
                  const SizedBox(height: 2),
                  Text(_sizeLabels[size]!,
                      style: TextStyle(
                          color: isSelected ? Colors.white70 : Colors.grey,
                          fontSize: 11)),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
