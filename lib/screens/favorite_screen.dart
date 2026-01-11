import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../db/database_helper.dart';
import '../models/coffee_menu.dart';
import 'detail_coffee_screen.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  final _dbHelper = DatabaseHelper();
  List<CoffeeMenu> _favorites = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  // Ambil Data KHUSUS yang isFavorite = 1
  void _loadFavorites() async {
    final data = await _dbHelper.getFavoriteCoffees();
    setState(() {
      _favorites = data;
      _isLoading = false;
    });
  }

  // Helper Format Rupiah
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
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: const Text("Favorit Saya ❤️",
            style: TextStyle(
                fontWeight: FontWeight.bold, color: Color(0xFF2F2D2C))),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading:
            false, // Hilangkan tombol back (karena di navbar)
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFC67C4E)))
          : _favorites.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.favorite_border,
                          size: 80, color: Colors.grey[300]),
                      const SizedBox(height: 10),
                      Text("Belum ada kopi favorit.",
                          style: TextStyle(color: Colors.grey[500])),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                  ),
                  itemCount: _favorites.length,
                  itemBuilder: (context, index) {
                    final coffee = _favorites[index];
                    return GestureDetector(
                      onTap: () async {
                        // Masuk ke detail
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  DetailCoffeeScreen(coffee: coffee)),
                        );
                        // Pas balik, refresh lagi (kali aja di-unlike dari dalam)
                        _loadFavorites();
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 5))
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // GAMBAR
                            Expanded(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(15)),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: coffee.imageUrl.startsWith('http')
                                      ? CachedNetworkImage(
                                          imageUrl: coffee.imageUrl,
                                          fit: BoxFit.cover,
                                          placeholder: (c, u) => Container(
                                              color: Colors.grey[100]),
                                          errorWidget: (c, u, e) => const Icon(
                                              Icons.broken_image,
                                              color: Colors.grey),
                                        )
                                      : Image.file(
                                          File(coffee.imageUrl),
                                          fit: BoxFit.cover,
                                          errorBuilder: (c, e, s) => Container(
                                              color: Colors.grey[100]),
                                        ),
                                ),
                              ),
                            ),
                            // TEKS
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(coffee.name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 4),
                                  Text(_formatRupiah(coffee.price),
                                      style: const TextStyle(
                                          color: Color(0xFFC67C4E),
                                          fontWeight: FontWeight.bold)),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
