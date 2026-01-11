import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../db/database_helper.dart';
import '../models/history_order.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _dbHelper = DatabaseHelper();
  List<HistoryOrder> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  void _loadOrders() async {
    final data = await _dbHelper.getOrders();
    setState(() {
      _orders = data.reversed.toList(); // Yang baru di atas
      _isLoading = false;
    });
  }

  void _deleteHistory(int id) async {
    await _dbHelper.deleteOrder(id);
    _loadOrders();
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
      backgroundColor: const Color(0xFFF8F8F8), // Abu-abu sangat muda (Clean)

      // APP BAR STANDARD TAPI BERSIH
      appBar: AppBar(
        title: const Text(
          "Riwayat Pesanan",
          style: TextStyle(
              color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0.5, // Garis bayangan tipis banget di bawah header
        automaticallyImplyLeading: false,
      ),

      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFC67C4E)))
          : _orders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 60, color: Colors.grey[300]),
                      const SizedBox(height: 15),
                      Text("Belum ada pesanan",
                          style: TextStyle(color: Colors.grey[500])),
                    ],
                  ),
                )
              : ListView.separated(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  itemCount: _orders.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 15),
                  itemBuilder: (context, index) {
                    final order = _orders[index];
                    return _buildSimpleCard(order);
                  },
                ),
    );
  }

  Widget _buildSimpleCard(HistoryOrder order) {
    return Dismissible(
      key: Key(order.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        decoration: BoxDecoration(
          color: Colors.red[50],
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline, color: Colors.red, size: 26),
      ),
      onDismissed: (direction) {
        _deleteHistory(order.id!);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Dihapus"), duration: Duration(seconds: 1)),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          // Shadow tipis biar ga flat banget, tapi ga lebay
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: Row(
          children: [
            // 1. GAMBAR (Kotak Rounded)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 70,
                height: 70,
                child: order.imageUrl.startsWith('http')
                    ? CachedNetworkImage(
                        imageUrl: order.imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (c, u) =>
                            Container(color: Colors.grey[100]),
                        errorWidget: (c, u, e) => Container(
                            color: Colors.grey[100],
                            child: const Icon(Icons.broken_image,
                                color: Colors.grey, size: 20)),
                      )
                    : Image.file(
                        File(order.imageUrl),
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Container(
                            color: Colors.grey[100],
                            child: const Icon(Icons.broken_image,
                                color: Colors.grey, size: 20)),
                      ),
              ),
            ),

            const SizedBox(width: 15),

            // 2. TEXT INFO (Tengah)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.coffeeName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    order.date,
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _formatRupiah(order.price),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFC67C4E), // Warna Brand
                    ),
                  ),
                ],
              ),
            ),

            // 3. STATUS (Kanan)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                order.status, // "Menunggu"
                style: TextStyle(
                  color: Colors.orange.shade800,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
