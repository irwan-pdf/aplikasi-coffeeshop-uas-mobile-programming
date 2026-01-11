import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../db/database_helper.dart';
import '../models/coffee_menu.dart';
import 'add_coffee_screen.dart';
import 'detail_coffee_screen.dart';
import 'profile_screen.dart';
import 'history_screen.dart';
import 'favorite_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  Key _homeKey = UniqueKey();

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      if (index == 0) {
        _refreshHome();
      }
    });
  }

  void _refreshHome() {
    setState(() {
      _homeKey = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomeContent(key: _homeKey),
      const HistoryScreen(),
      const FavoriteScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: pages[_selectedIndex],
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              backgroundColor: const Color(0xFFC67C4E),
              elevation: 10,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18)),
              child: const Icon(Icons.add, color: Colors.white, size: 28),
              onPressed: () async {
                await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const AddCoffeeScreen()));
                _refreshHome();
              },
            )
          : null,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30), topRight: Radius.circular(30)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, -5)),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30), topRight: Radius.circular(30)),
          child: BottomNavigationBar(
            items: const <BottomNavigationBarItem>[
              BottomNavigationBarItem(
                  icon: Icon(Icons.home_rounded), label: 'Beranda'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.receipt_long_rounded), label: 'Riwayat'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.favorite_rounded), label: 'Favorit'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.person_rounded), label: 'Profil'),
            ],
            currentIndex: _selectedIndex,
            selectedItemColor: const Color(0xFFC67C4E),
            unselectedItemColor: Colors.grey[400],
            showSelectedLabels: true,
            showUnselectedLabels: true,
            selectedLabelStyle:
                const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            elevation: 0,
            onTap: _onItemTapped,
          ),
        ),
      ),
    );
  }
}

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});
  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  final _dbHelper = DatabaseHelper();
  List<CoffeeMenu> _allCoffees = [];
  List<CoffeeMenu> _filteredCoffees = [];
  bool _isLoading = true;
  String _username = "Irwan";

  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = "Semua";

  final List<Map<String, dynamic>> _categories = [
    {"name": "Semua", "icon": Icons.grid_view_rounded},
    {"name": "Cappuccino", "icon": Icons.coffee_rounded},
    {"name": "Latte", "icon": Icons.local_cafe_rounded},
    {"name": "Americano", "icon": Icons.opacity_rounded},
    {"name": "Cold Brew", "icon": Icons.ac_unit_rounded},
  ];

  final PageController _pageController = PageController(viewportFraction: 0.85);

  @override
  void initState() {
    super.initState();
    _loadUserName();
    _initData();
  }

  void _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _username = prefs.getString('profileName') ?? "Irwan";
      });
    }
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

  // --- LOGIKA DARURAT: HARDCODE FIRST ---
  void _initData() async {
    // 1. SIAPKAN DATA CADANGAN (HARDCODE DI SINI BIAR PASTI MUNCUL)
    List<CoffeeMenu> backupData = [
      CoffeeMenu(
          name: "Vanilla Latte",
          description: "Latte lembut dengan sirup vanilla asli.",
          price: 38000,
          imageUrl:
              "https://wholefully.com/wp-content/uploads/2022/08/vanilla-latte-cinnamon.jpg"),
      CoffeeMenu(
          name: "Americano",
          description: "Kopi hitam segar penyemangat hari.",
          price: 25000,
          imageUrl:
              "https://www.acouplecooks.com/wp-content/uploads/2020/10/How-to-make-an-Americano-004.jpg"),
      CoffeeMenu(
          name: "Caramel Macchiato",
          description: "Manisnya karamel berpadu dengan kopi.",
          price: 42000,
          imageUrl:
              "https://www.theendlessmeal.com/wp-content/uploads/2025/03/Caramel-Macchiato-Recipe-2.jpg"),
      CoffeeMenu(
          name: "Caffe Mocha",
          description: "Perpaduan cokelat pekat dan espresso.",
          price: 45000,
          imageUrl:
              "https://images.pexels.com/photos/302899/pexels-photo-302899.jpeg?auto=compress&cs=tinysrgb&w=600"),
      CoffeeMenu(
          name: "Cappuccino",
          description: "Espresso, susu panas, dan foam tebal.",
          price: 35000,
          imageUrl:
              "https://images.pexels.com/photos/312418/pexels-photo-312418.jpeg?auto=compress&cs=tinysrgb&w=600"),
      CoffeeMenu(
          name: "Cold Brew",
          description: "Kopi seduh dingin yang segar.",
          price: 30000,
          imageUrl:
              "https://images.unsplash.com/photo-1517701550927-30cf4ba1dba5?w=600"),
      CoffeeMenu(
          name: "Hazelnut Frappe",
          description: "Minuman blend rasa kacang hazelnut.",
          price: 45000,
          imageUrl:
              "https://images.pexels.com/photos/3727250/pexels-photo-3727250.jpeg?auto=compress&cs=tinysrgb&w=600"),
      CoffeeMenu(
          name: "Espresso",
          description: "Satu shot kopi murni penuh energi.",
          price: 20000,
          imageUrl:
              "https://images.pexels.com/photos/414630/pexels-photo-414630.jpeg?auto=compress&cs=tinysrgb&w=600"),
    ];

    try {
      // 2. CEK DATABASE
      var data = await _dbHelper.getCoffees();

      // 3. KALAU DATABASE KOSONG, LANGSUNG PAKAI DATA CADANGAN (JANGAN NUNGGU SEEDING)
      if (data.isEmpty) {
        data = backupData;

        // Simpan ke DB diem-diem buat next time (Gak perlu await biar UI gak nunggu)
        for (var coffee in backupData) {
          _dbHelper.insertCoffee(coffee);
        }
      }

      // 4. TAMPILKAN SEGERA
      if (mounted) {
        setState(() {
          _allCoffees = data;
          _filteredCoffees = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      // 5. KALAU ERROR PUN, PAKAI DATA CADANGAN
      if (mounted) {
        setState(() {
          _allCoffees = backupData;
          _filteredCoffees = backupData;
          _isLoading = false;
        });
      }
    }
  }

  void _runFilter() {
    List<CoffeeMenu> results = [];
    if (_selectedCategory == "Semua") {
      results = _allCoffees;
    } else {
      results = _allCoffees
          .where((coffee) => coffee.name
              .toLowerCase()
              .contains(_selectedCategory.toLowerCase()))
          .toList();
    }
    if (_searchController.text.isNotEmpty) {
      results = results
          .where((coffee) => coffee.name
              .toLowerCase()
              .contains(_searchController.text.toLowerCase()))
          .toList();
    }
    setState(() {
      _filteredCoffees = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // APP BAR
        SliverAppBar(
          expandedHeight: 220.0,
          floating: false,
          pinned: true,
          backgroundColor: const Color(0xFFF9F9F9),
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              padding: const EdgeInsets.fromLTRB(25, 60, 25, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF131313), Color(0xFF313131)],
                ),
                borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(35),
                    bottomRight: Radius.circular(35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Selamat Sore, $_username 👋",
                              style: TextStyle(
                                  fontSize: 14, color: Colors.grey[400])),
                          const SizedBox(height: 4),
                          const Text("Butuh Kopi Apa\nHari Ini?",
                              style: TextStyle(
                                  fontSize: 22,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  height: 1.2)),
                        ],
                      ),
                      Container(
                        height: 50,
                        width: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.white24, width: 2),
                          image: const DecorationImage(
                            image: AssetImage("assets/profile.jpg"),
                            fit: BoxFit.cover,
                          ),
                        ),
                        child: const Icon(Icons.person, color: Colors.white),
                      )
                    ],
                  ),
                  const SizedBox(height: 25),
                  Container(
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16)),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => _runFilter(),
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search,
                            color: Color(0xFFC67C4E), size: 26),
                        hintText: "Cari kopi favoritmu...",
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        border: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // PROMO BANNER
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 20),
            child: SizedBox(
              height: 160,
              child: PageView(
                controller: _pageController,
                padEnds: false,
                children: [
                  _buildPromoCard(
                      "https://images.pexels.com/photos/2074130/pexels-photo-2074130.jpeg?auto=compress&cs=tinysrgb&w=600",
                      "Promo Spesial",
                      "Beli 1 Gratis 1",
                      const Color(0xFFC67C4E)),
                  _buildPromoCard(
                      "https://images.pexels.com/photos/1193335/pexels-photo-1193335.jpeg?auto=compress&cs=tinysrgb&w=600",
                      "Flash Sale",
                      "Diskon 50% Hari Ini",
                      Colors.redAccent),
                  _buildPromoCard(
                      "https://images.pexels.com/photos/2067628/pexels-photo-2067628.jpeg?auto=compress&cs=tinysrgb&w=600",
                      "Member Only",
                      "Gratis Ongkir",
                      Colors.blueAccent),
                ],
              ),
            ),
          ),
        ),

        // KATEGORI
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(25, 25, 25, 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: _categories.map((category) {
                  bool isActive = _selectedCategory == category['name'];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = category['name'];
                        _runFilter();
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color:
                            isActive ? const Color(0xFFC67C4E) : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: isActive
                            ? [
                                BoxShadow(
                                    color: const Color(0xFFC67C4E)
                                        .withOpacity(0.4),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4))
                              ]
                            : [
                                BoxShadow(
                                    color: Colors.grey.withOpacity(0.05),
                                    blurRadius: 5)
                              ],
                      ),
                      child: Row(
                        children: [
                          Icon(category['icon'],
                              size: 18,
                              color: isActive ? Colors.white : Colors.black87),
                          const SizedBox(width: 8),
                          Text(category['name'],
                              style: TextStyle(
                                  color:
                                      isActive ? Colors.white : Colors.black87,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),

        // REKOMENDASI TERBAIK
        if (_selectedCategory == "Semua" &&
            _searchController.text.isEmpty &&
            !_isLoading)
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(25, 10, 25, 10),
                  child: Text("Rekomendasi Terbaik 🔥",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2F2D2C))),
                ),
                SizedBox(
                  height: 240,
                  child: ListView.builder(
                    padding: const EdgeInsets.only(left: 25),
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: _filteredCoffees.length > 5
                        ? 5
                        : _filteredCoffees.length,
                    itemBuilder: (context, index) {
                      final coffee = _filteredCoffees[index];
                      return GestureDetector(
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    DetailCoffeeScreen(coffee: coffee))),
                        child: Container(
                          width: 160,
                          margin: const EdgeInsets.only(right: 15, bottom: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5))
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 3,
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(20)),
                                  child: coffee.imageUrl.startsWith('http')
                                      ? CachedNetworkImage(
                                          imageUrl: coffee.imageUrl,
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          // Pake placeholder simpel biar ga crash
                                          placeholder: (context, url) =>
                                              Container(
                                                  color: Colors.grey[200]),
                                          errorWidget: (context, url, error) =>
                                              const Icon(Icons.broken_image,
                                                  color: Colors.grey),
                                        )
                                      : Image.file(File(coffee.imageUrl),
                                          fit: BoxFit.cover,
                                          width: double.infinity),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(coffee.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14)),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(_formatRupiah(coffee.price),
                                              style: const TextStyle(
                                                  color: Color(0xFFC67C4E),
                                                  fontWeight: FontWeight.bold)),
                                          const Icon(Icons.add_circle,
                                              color: Color(0xFFC67C4E),
                                              size: 24)
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

        // GRID MENU UTAMA
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(25, 20, 25, 10),
          sliver: SliverToBoxAdapter(
            child: Text("Menu Kopi",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2F2D2C))),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 5),
          sliver: _isLoading
              ? const SliverToBoxAdapter(
                  child: Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFFC67C4E))))
              : _filteredCoffees.isEmpty
                  ? const SliverToBoxAdapter(
                      child: Center(
                          child: Padding(
                              padding: EdgeInsets.all(50.0),
                              child: Text("Kopi tidak ditemukan 🥺",
                                  style: TextStyle(color: Colors.grey)))))
                  : SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.70,
                        crossAxisSpacing: 18,
                        mainAxisSpacing: 18,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final coffee = _filteredCoffees[index];
                          return GestureDetector(
                            onTap: () async {
                              await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          DetailCoffeeScreen(coffee: coffee)));
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                      color: Colors.grey.withOpacity(0.08),
                                      blurRadius: 15,
                                      offset: const Offset(0, 5),
                                      spreadRadius: 2)
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Container(
                                      margin: const EdgeInsets.all(6),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(18),
                                        child: Stack(
                                          children: [
                                            SizedBox(
                                              width: double.infinity,
                                              height: double.infinity,
                                              child: coffee.imageUrl
                                                      .startsWith('http')
                                                  ? CachedNetworkImage(
                                                      imageUrl: coffee.imageUrl,
                                                      fit: BoxFit.cover,
                                                      // Hapus memCacheWidth biar resolusi asli
                                                      placeholder: (c, u) =>
                                                          Container(
                                                              color: Colors
                                                                  .grey[200]),
                                                      errorWidget: (c, u, e) =>
                                                          Container(
                                                              color: Colors
                                                                  .grey[100],
                                                              child: const Icon(
                                                                  Icons.coffee,
                                                                  color: Colors
                                                                      .grey)),
                                                    )
                                                  : Image.file(
                                                      File(coffee.imageUrl),
                                                      fit: BoxFit.cover),
                                            ),
                                            Positioned(
                                              top: 8,
                                              left: 8,
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 4),
                                                decoration: BoxDecoration(
                                                    color: Colors.black
                                                        .withOpacity(0.6),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10)),
                                                child: const Row(children: [
                                                  Icon(Icons.star,
                                                      color: Colors.amber,
                                                      size: 10),
                                                  Text(" 4.8",
                                                      style: TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.bold))
                                                ]),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                          12, 0, 12, 12),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          Text(coffee.name,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 16,
                                                  color: Color(0xFF2F2D2C)),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis),
                                          Text(coffee.description,
                                              style: TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.grey[500]),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(_formatRupiah(coffee.price),
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      fontSize: 15,
                                                      color:
                                                          Color(0xFF2F2D2C))),
                                              Container(
                                                height: 32,
                                                width: 32,
                                                decoration: BoxDecoration(
                                                    color:
                                                        const Color(0xFFC67C4E),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10)),
                                                child: const Icon(Icons.add,
                                                    color: Colors.white,
                                                    size: 18),
                                              )
                                            ],
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                        childCount: _filteredCoffees.length,
                      ),
                    ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 80)),
      ],
    );
  }

  Widget _buildPromoCard(
      String imgUrl, String badge, String title, Color badgeColor) {
    return Container(
      margin: const EdgeInsets.only(left: 25, right: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: DecorationImage(
            image: NetworkImage(imgUrl),
            fit: BoxFit.cover,
            colorFilter:
                const ColorFilter.mode(Colors.black38, BlendMode.darken)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5))
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(badge,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 8),
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        height: 1.1)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
