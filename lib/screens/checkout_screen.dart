import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../models/coffee_menu.dart';
import '../models/history_order.dart';
import '../db/database_helper.dart';
import 'home_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final CoffeeMenu coffee;
  final String size;
  final int itemPrice;

  const CheckoutScreen({
    super.key,
    required this.coffee,
    required this.size,
    required this.itemPrice,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _dbHelper = DatabaseHelper();
  final TextEditingController _detailAlamatController = TextEditingController();
  final TextEditingController _pesanController = TextEditingController();

  // KOORDINAT TOKO (Simpang Lima Semarang sebagai titik pusat)
  final double _shopLat = -6.990398;
  final double _shopLong = 110.422910;

  // STATE ALAMAT
  bool _showAddressForm = false;
  bool _isAddressSelected = false;

  // STATE WILAYAH
  String _selectedNegara = "Indonesia";
  String? _selectedProvinsi;
  String? _selectedKota;
  String? _selectedKecamatan;

  // --- DATA DUMMY WILAYAH LENGKAP (UPDATE DEMO) ---
  final List<String> _provinsiList = [
    "Jawa Tengah",
    "Jawa Barat",
    "DKI Jakarta",
    "DI Yogyakarta",
    "Jawa Timur",
    "Bali"
  ];

  final Map<String, List<String>> _kotaMap = {
    "Jawa Tengah": [
      "Semarang",
      "Surakarta (Solo)",
      "Batang",
      "Pekalongan",
      "Magelang",
      "Kendal",
      "Salatiga"
    ],
    "Jawa Barat": ["Bandung", "Bogor", "Bekasi", "Depok", "Cimahi"],
    "DKI Jakarta": [
      "Jakarta Selatan",
      "Jakarta Pusat",
      "Jakarta Barat",
      "Jakarta Timur",
      "Jakarta Utara"
    ],
    "DI Yogyakarta": ["Yogyakarta", "Sleman", "Bantul", "Kulon Progo"],
    "Jawa Timur": ["Surabaya", "Malang", "Sidoarjo", "Banyuwangi"],
    "Bali": ["Denpasar", "Badung", "Gianyar"],
  };

  final Map<String, List<String>> _kecamatanMap = {
    // SEMARANG (LENGKAP BUAT DEMO)
    "Semarang": [
      "Semarang Timur", // <--- INI YG KAMU REQUEST
      "Semarang Tengah",
      "Semarang Selatan",
      "Semarang Barat",
      "Semarang Utara",
      "Pedurungan",
      "Banyumanik",
      "Tembalang",
      "Genuk",
      "Gayamsari",
      "Gajahmungkur",
      "Candisari",
      "Ngaliyan",
      "Mijen"
    ],
    // DAERAH LAIN SEKITAR SEMARANG
    "Batang": [
      "Batang",
      "Warungasem",
      "Wonotunggal",
      "Bandar",
      "Blado",
      "Reban",
      "Bawang",
      "Limpung",
      "Gringsing"
    ],
    "Pekalongan": [
      "Pekalongan Barat",
      "Pekalongan Timur",
      "Pekalongan Selatan",
      "Pekalongan Utara"
    ],
    "Kendal": ["Kendal", "Kaliwungu", "Boja", "Limbangan"],
    "Surakarta (Solo)": [
      "Banjarsari",
      "Jebres",
      "Laweyan",
      "Pasar Kliwon",
      "Serengan"
    ],

    // CONTOH LUAR JATENG (BIAR KELIHATAN PRO)
    "Jakarta Selatan": [
      "Tebet",
      "Kebayoran Baru",
      "Cilandak",
      "Pasar Minggu",
      "Jagakarsa"
    ],
    "Jakarta Pusat": ["Menteng", "Tanah Abang", "Gambir", "Senen"],
    "Bandung": ["Coblong", "Cicendo", "Buahbatu", "Andir", "Sumur Bandung"],
    "Surabaya": ["Gubeng", "Wonokromo", "Tegalsari", "Genteng"],
    "Yogyakarta": ["Gondokusuman", "Danurejan", "Malioboro", "Kotagede"],
    "Sleman": ["Depok", "Mlati", "Gamping", "Ngaglik"],
    "Denpasar": ["Denpasar Selatan", "Denpasar Barat", "Denpasar Timur"],
  };

  // PEMBAYARAN & BIAYA
  String _selectedPayment = "QRIS";
  int _shippingCost = 0;
  int _appFee = 2000;
  bool _isLoading = false;
  bool _isGettingLocation = false;
  String _distanceInfo = "-";

  @override
  void dispose() {
    _detailAlamatController.dispose();
    _pesanController.dispose();
    super.dispose();
  }

  int get _totalPayment => widget.itemPrice + _shippingCost + _appFee;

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

  // --- GPS LOGIC ---
  Future<void> _getCurrentLocation() async {
    setState(() => _isGettingLocation = true);
    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      double distanceInMeters = Geolocator.distanceBetween(
          _shopLat, _shopLong, position.latitude, position.longitude);
      double distanceInKm = distanceInMeters / 1000;
      int calculatedOngkir = (distanceInKm * 2000).round();
      if (calculatedOngkir < 5000) calculatedOngkir = 5000;

      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        setState(() {
          // Otomatis isi detail jalan dari GPS
          _detailAlamatController.text =
              "${place.street}, ${place.subLocality}";

          // BONUS: Logic simpel buat nebak Provinsi/Kota (Gak 100% akurat tanpa API, tapi cukup buat demo)
          if (place.administrativeArea == "Jawa Tengah") {
            _selectedProvinsi = "Jawa Tengah";
            // Cek apakah kota ada di daftar kita
            if (place.subAdministrativeArea != null &&
                _kotaMap["Jawa Tengah"]!
                    .contains(place.subAdministrativeArea)) {
              _selectedKota = place.subAdministrativeArea;
            } else {
              _selectedKota =
                  "Semarang"; // Default ke Semarang kalau GPS di Jateng
            }
          }

          _distanceInfo = "${distanceInKm.toStringAsFixed(1)} km";
          _shippingCost = calculatedOngkir;
          _isAddressSelected = true;
          _showAddressForm = false;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Error GPS: $e"), backgroundColor: Colors.red));
    } finally {
      setState(() => _isGettingLocation = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text("Checkout",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          children: [
            _buildAddressSection(),
            _buildProductSection(),
            _buildShippingAndMessageSection(),
            _buildPaymentMethodSection(),
            _buildCostSummarySection(),
          ],
        ),
      ),
      bottomSheet: _buildBottomBar(),
    );
  }

  // --- WIDGET SECTIONS ---

  Widget _buildAddressSection() {
    return Container(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 4,
            child: Row(
              children: List.generate(
                  20,
                  (index) => Expanded(
                        child: Container(
                            color: index % 2 == 0
                                ? const Color(0xFFC67C4E)
                                : Colors.blue.withOpacity(0.5)),
                      )),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: _showAddressForm
                ? _buildAddressFormInput()
                : InkWell(
                    onTap: () => setState(() => _showAddressForm = true),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on_outlined,
                            color: Color(0xFFC67C4E)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Alamat Pengiriman",
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 5),
                              if (!_isAddressSelected)
                                const Text(
                                    "Belum ada alamat. Klik untuk tambah.",
                                    style: TextStyle(color: Colors.red))
                              else ...[
                                const Text("Irwan (0812-XXXX-XXXX)",
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold)),
                                Text("${_detailAlamatController.text}",
                                    style: const TextStyle(fontSize: 13)),
                                Text(
                                    "${_selectedKecamatan}, ${_selectedKota}, ${_selectedProvinsi}",
                                    style: const TextStyle(fontSize: 13)),
                              ]
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios,
                            size: 14, color: Colors.grey),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressFormInput() {
    return Column(
      children: [
        _buildDropdown(
            "Provinsi",
            _selectedProvinsi,
            _provinsiList,
            (v) => setState(() {
                  _selectedProvinsi = v;
                  _selectedKota = null;
                })),
        _buildDropdown(
            "Kota",
            _selectedKota,
            _selectedProvinsi == null ? [] : _kotaMap[_selectedProvinsi!] ?? [],
            (v) => setState(() {
                  _selectedKota = v;
                  _selectedKecamatan = null;
                })),
        _buildDropdown(
            "Kecamatan",
            _selectedKecamatan,
            _selectedKota == null ? [] : _kecamatanMap[_selectedKota!] ?? [],
            (v) => setState(() => _selectedKecamatan = v)),
        TextField(
            controller: _detailAlamatController,
            decoration: const InputDecoration(
                labelText: "Nama Jalan, Gedung, No. Rumah", isDense: true)),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _isGettingLocation ? null : _getCurrentLocation,
                icon: const Icon(Icons.my_location, size: 16),
                label: Text(_isGettingLocation ? "Mencari..." : "GPS"),
                style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFC67C4E),
                    side: const BorderSide(color: Color(0xFFC67C4E))),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  if (_detailAlamatController.text.isNotEmpty) {
                    setState(() {
                      _isAddressSelected = true;
                      _showAddressForm = false;
                      if (_shippingCost == 0) _shippingCost = 12000;
                    });
                  }
                },
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC67C4E)),
                child:
                    const Text("Simpan", style: TextStyle(color: Colors.white)),
              ),
            )
          ],
        )
      ],
    );
  }

  Widget _buildProductSection() {
    return Container(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.storefront, size: 18),
              SizedBox(width: 5),
              Text("Vibe Coffee Official",
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: SizedBox(
                  width: 70,
                  height: 70,
                  child: widget.coffee.imageUrl.startsWith('http')
                      ? CachedNetworkImage(
                          imageUrl: widget.coffee.imageUrl, fit: BoxFit.cover)
                      : Image.file(File(widget.coffee.imageUrl),
                          fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.coffee.name,
                        style: const TextStyle(fontSize: 15),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(4)),
                      child: Text("Variasi: Size ${widget.size}",
                          style:
                              TextStyle(color: Colors.grey[600], fontSize: 12)),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_formatRupiah(widget.itemPrice),
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        const Text("x1", style: TextStyle(color: Colors.grey)),
                      ],
                    )
                  ],
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildShippingAndMessageSection() {
    return Container(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text("Opsi Pengiriman",
                style: TextStyle(color: Color(0xFFC67C4E), fontSize: 13)),
            subtitle: Text("Reguler (${_distanceInfo})",
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            trailing: Text(_formatRupiah(_shippingCost),
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                const Text("Pesan:", style: TextStyle(fontSize: 14)),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _pesanController,
                    textAlign: TextAlign.end,
                    decoration: const InputDecoration(
                      hintText: "Silakan tinggalkan pesan...",
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                    style: const TextStyle(fontSize: 13),
                  ),
                )
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Total Pesanan (1 Produk):",
                    style: TextStyle(fontSize: 14)),
                Text(_formatRupiah(widget.itemPrice + _shippingCost),
                    style: const TextStyle(
                        color: Color(0xFFC67C4E),
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodSection() {
    return Container(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: const Text("Metode Pembayaran", style: TextStyle(fontSize: 14)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_selectedPayment,
                style: const TextStyle(
                    color: Color(0xFFC67C4E), fontWeight: FontWeight.bold)),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ],
        ),
        onTap: () {
          setState(() {
            _selectedPayment =
                _selectedPayment == "QRIS" ? "Tunai / COD" : "QRIS";
          });
        },
      ),
    );
  }

  Widget _buildCostSummarySection() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Rincian Pembayaran",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          _buildSummaryRow("Subtotal untuk Produk", widget.itemPrice),
          _buildSummaryRow("Subtotal Pengiriman", _shippingCost),
          _buildSummaryRow("Biaya Layanan", _appFee),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Total Pembayaran",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text(_formatRupiah(_totalPayment),
                  style: const TextStyle(
                      color: Color(0xFFC67C4E),
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  // --- BOTTOM BAR ---
  Widget _buildBottomBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5))
        ],
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      child: SizedBox(
        height: 60,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text("Total Pembayaran", style: TextStyle(fontSize: 12)),
                Text(_formatRupiah(_totalPayment),
                    style: const TextStyle(
                        color: Color(0xFFC67C4E),
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(width: 15),
            InkWell(
              onTap: (_isAddressSelected && !_isLoading) ? _confirmOrder : null,
              child: Container(
                width: 130,
                height: double.infinity,
                color: (_isAddressSelected && !_isLoading)
                    ? const Color(0xFFC67C4E)
                    : Colors.grey,
                alignment: Alignment.center,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Text("Buat Pesanan",
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- HELPERS ---
  Widget _buildDropdown(String label, String? value, List<String> items,
      ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      items: items
          .map((e) => DropdownMenuItem(
              value: e, child: Text(e, style: const TextStyle(fontSize: 13))))
          .toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
          labelText: label,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 8)),
    );
  }

  Widget _buildSummaryRow(String label, int value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
        Text(_formatRupiah(value), style: const TextStyle(fontSize: 13))
      ]),
    );
  }

  void _confirmOrder() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2));

    // Simpan ke Database
    await _dbHelper.insertOrder(HistoryOrder(
      coffeeName: "${widget.coffee.name} (${widget.size})",
      price: _totalPayment,
      imageUrl: widget.coffee.imageUrl,
      date: DateTime.now().toString().substring(0, 16),
      status: "Diproses",
    ));

    if (!mounted) return;

    // --- FITUR BARU: SUCCESS MODAL SEBELUM KE HOME ---
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(30),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle,
                  color: Color(0xFFC67C4E), size: 80),
              const SizedBox(height: 20),
              const Text("Pembayaran Berhasil!",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text("Pesananmu sedang disiapkan barista kami.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const HomeScreen()),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC67C4E),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10))),
                  child: const Text("Kembali ke Beranda",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        );
      },
    );
  }
}
