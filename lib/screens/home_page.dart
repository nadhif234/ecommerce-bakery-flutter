import 'dart:io'; // Diperlukan untuk memuat gambar profil lokal
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Autentikasi
import 'package:cloud_firestore/cloud_firestore.dart'; // Sinkronisasi Profil Firestore
import '../services/location_service.dart';
import 'detail_produk_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _gpsCoordinates = "Membaca GPS...";
  int _currentBannerIndex = 0; // Mengelola indeks geser banner diskon

  // Sesi Profil Pengguna Aktif
  String _profileName = "Pelanggan";
  String? _profileImagePath;

  // ==========================================
  // TAMBAHAN: VARIABEL LOGIKA PENYARINGAN (FILTER)
  // ==========================================
  String _searchQuery = "";
  String? _selectedCategory; // Menyimpan kategori yang sedang aktif
  final TextEditingController _searchController = TextEditingController();

  // 1. DAFTAR BANNER DISKON (Sesuai Persis Tautan Gambar Anda)
  final List<Map<String, dynamic>> _bannerList = const [
    {
      "diskon": "20%",
      "judul": "Beli Roti Tawar Spesial",
      "subjudul": "Roti empuk bergizi dipanggang hangat",
      "gambar": "https://img.icons8.com/emoji/256/bread-emoji.png",
    },
    {
      "diskon": "15%",
      "judul": "Croissant Klasik Gurih",
      "subjudul": "Renyah berlapis mentega perancis asli",
      "gambar": "https://img.icons8.com/color/256/croissant.png",
    },
    {
      "diskon": "30%",
      "judul": "Aneka Kue Momen Indah",
      "subjudul": "Kue lezat manis di setiap acara",
      "gambar": "https://img.icons8.com/color/256/cake.png",
    },
  ];

  // 2. DAFTAR KATEGORI (Sesuai Persis Tautan Gambar Anda)
  final List<Map<String, String>> _categories = const [
    {
      "nama": "Roti Tawar",
      "gambar": "https://img.icons8.com/emoji/256/bread-emoji.png",
    },
    {
      "nama": "Croissant",
      "gambar": "https://img.icons8.com/emoji/256/croissant-emoji.png",
    },
    {"nama": "Kue", "gambar": "https://img.icons8.com/color/256/cake.png"},
    {
      "nama": "Donat",
      "gambar": "https://img.icons8.com/color/256/doughnut.png",
    },
  ];

  // Daftar Produk Utama (Ditambahkan tag 'kategori' agar filter bisa mendeteksi produk)
  final List<Map<String, dynamic>> _produkList = const [
    {
      "nama": "Croissant Cokelat Keju",
      "harga": 18000,
      "deskripsi": "Croissant renyah berlapis cokelat Belgia hangat.",
      "gambar":
          "https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=400",
      "label": "Freshly Baked",
      "kategori": "Croissant" // Tambahan
    },
    {
      "nama": "Roti Tawar Gandum",
      "harga": 15000,
      "deskripsi": "Roti gandum utuh organik kaya serat sehat.",
      "gambar":
          "https://images.unsplash.com/photo-1509440159596-0249088772ff?w=400",
      "label": "Premium Quality",
      "kategori": "Roti Tawar" // Tambahan
    },
    {
      "nama": "Kue Tiramisu Klasik",
      "harga": 35000,
      "deskripsi": "Kue tiramisu lembut dengan aroma espresso asli.",
      "gambar":
          "https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=400",
      "label": "Freshly Baked",
      "kategori": "Kue" // Tambahan
    },
    {
      "nama": "Donat Gula Lembut",
      "harga": 10000,
      "deskripsi": "Donat kentang empuk bertabur gula salju manis.",
      "gambar":
          "https://images.unsplash.com/photo-1551024601-bec78aea704b?w=400",
      "label": "Best Seller",
      "kategori": "Donat" // Tambahan
    },
  ];

  // ==========================================
  // TAMBAHAN: LOGIKA GETTER PENYARINGAN PRODUK
  // ==========================================
  List<Map<String, dynamic>> get _filteredProducts {
    return _produkList.where((prod) {
      if (_selectedCategory != null && prod['kategori'] != _selectedCategory) {
        return false;
      }
      if (_searchQuery.isNotEmpty &&
          !prod['nama'].toLowerCase().contains(_searchQuery.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _fetchGPS();
    _loadProfileData(); // Memuat data profil saat inisialisasi halaman
  }

  // ==========================================
  // TAMBAHAN: DISPOSE CONTROLLER
  // ==========================================
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Fungsi sinkronisasi profil pengguna dari database Firestore
  Future<void> _loadProfileData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        if (doc.exists && mounted) {
          final data = doc.data() as Map<String, dynamic>;
          setState(() {
            _profileName = data['nama'] ?? 'Pelanggan';
            _profileImagePath = data['profile_image_path'];
          });
        }
      } catch (e) {
        // Abaikan jika ada gangguan jaringan
      }
    }
  }

  Future<void> _fetchGPS() async {
    try {
      Position position = await LocationService.getCurrentLocation();
      setState(() {
        _gpsCoordinates =
            "Lat: ${position.latitude.toStringAsFixed(4)} \nLong: ${position.longitude.toStringAsFixed(4)}";
      });
    } catch (e) {
      setState(() {
        _gpsCoordinates = "GPS Tidak Aktif";
      });
    }
  }

  // Widget pembantu untuk memuat gambar profil melingkar secara asinkron
  Widget _buildProfileAvatar(String? path) {
    if (path != null && path.isNotEmpty && File(path).existsSync()) {
      return CircleAvatar(radius: 18, backgroundImage: FileImage(File(path)));
    }
    return const CircleAvatar(
      radius: 18,
      backgroundColor: Color(0xFFC68B59),
      child: Icon(Icons.person, size: 18, color: Colors.white),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Memanggil produk yang telah disaring secara dinamis
    final listTampil = _filteredProducts; 

    return Scaffold(
      backgroundColor: const Color(0xFF4E342E), // Latar belakang cokelat pekat
      body: Column(
        children: [
          const SizedBox(height: 50),

          // HEADER BAR ATAS (Profil Terintegrasi Kiri & Notifikasi/Keranjang Kanan)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Kiri Atas: Foto Profil Melingkar & Nama Pengguna Aktif
                    Row(
                      children: [
                        _buildProfileAvatar(_profileImagePath),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Selamat Datang,",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                              ),
                            ),
                            SizedBox(
                              width:
                                  120, // Membatasi lebar teks agar tidak menabrak ikon kanan
                              child: Text(
                                _profileName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Kanan Atas: Ikon Notifikasi & Keranjang
                    const Row(
                      children: [
                        Icon(
                          Icons.notifications_none_outlined,
                          color: Colors.white,
                          size: 26,
                        ),
                        SizedBox(width: 16),
                        Icon(
                          Icons.shopping_cart_outlined,
                          color: Colors.white,
                          size: 26,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 15),

                // KOLOM PENCARIAN OVAL PREMIUM AKTIF DENGAN DETEKTOR KETIKAN
                TextField(
                  controller: _searchController, // TAMBAHAN
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value; // TAMBAHAN: Memicu filter pencarian real-time
                    });
                  },
                  style: const TextStyle(
                    color: Color(0xFF4E342E),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    hintText: "Cari Roti, Kue, & Promo",
                    hintStyle: const TextStyle(
                      color: Color(0xFF8D6E63),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFF8D6E63),
                      size: 22,
                    ),
                    suffixIcon: const Icon(
                      Icons.camera_alt_outlined,
                      color: Color(0xFF8D6E63),
                      size: 22,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFFFF8F0),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 0,
                      horizontal: 16,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(23),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // BODI UTAMA MELENGKUNG (Krem Lembut)
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFFFF8F0),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 20, bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // BANNER DISKON SCROLLABLE HORIZONTAL (PageView Slider)
                    SizedBox(
                      height: 160,
                      child: PageView.builder(
                        itemCount: _bannerList.length,
                        onPageChanged: (index) {
                          setState(() {
                            _currentBannerIndex = index;
                          });
                        },
                        itemBuilder: (context, index) {
                          final banner = _bannerList[index];
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 18),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFCE5CD),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFEAD2B6),
                                width: 1.2,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "DISKON ${banner['diskon']}",
                                        style: const TextStyle(
                                          color: Color(0xFFC68B59),
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        banner['judul'],
                                        style: const TextStyle(
                                          color: Color(0xFF4E342E),
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        banner['subjudul'],
                                        style: const TextStyle(
                                          color: Color(0xFF8D6E63),
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Foto Roti Kartun Transparan ICONS8 COLOR
                                Container(
                                  width: 90,
                                  height: 90,
                                  padding: const EdgeInsets.all(4),
                                  child: Image.network(
                                    banner['gambar'],
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Indikator Titik Dinamis (Carousel Dots)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _bannerList.length,
                        (index) => Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.symmetric(horizontal: 2.0),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _currentBannerIndex == index
                                ? const Color(0xFFC68B59)
                                : Colors.grey[300],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),

                    // BAGIAN CATEGORY SCROLL
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 18.0),
                      child: Text(
                        "Category Scroll",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4E342E),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Row Kategori dengan Selektor State Dinamis
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: _categories.map((cat) {
                          return _buildCategoryItem(
                            cat['nama']!,
                            cat['gambar']!,
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 25),

                    // BAGIAN PRODUCT GRID
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 18.0),
                      child: Text(
                        "Product Grid",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4E342E),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Grid View Kartu Produk yang Menyaring Dinamis (listTampil)
                    listTampil.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 40.0),
                              child: Text(
                                "Roti yang Anda cari tidak ditemukan.",
                                style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                              ),
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18.0),
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    childAspectRatio: 0.74,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 14,
                                  ),
                              itemCount: listTampil.length, // TAMBAHAN
                              itemBuilder: (context, index) {
                                final prod = listTampil[index]; // TAMBAHAN
                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            DetailProdukPage(produk: prod),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(18),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(
                                            0xFF4E342E,
                                          ).withValues(alpha: 0.05),
                                          blurRadius: 12,
                                          spreadRadius: 1,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Stack(
                                              children: [
                                                Container(
                                                  width: double.infinity,
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(14),
                                                  ),
                                                  clipBehavior: Clip.antiAlias,
                                                  child: Image.network(
                                                    prod['gambar'],
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                                Positioned(
                                                  top: 8,
                                                  left: 8,
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 10,
                                                          vertical: 5,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                        0xFF4E342E,
                                                      ).withValues(alpha: 0.85),
                                                      borderRadius:
                                                          BorderRadius.circular(20),
                                                    ),
                                                    child: Text(
                                                      prod['label'],
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 8,
                                                        fontWeight: FontWeight.bold,
                                                        letterSpacing: 0.5,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            prod['nama'],
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                              color: Color(0xFF4E342E),
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          const Row(
                                            children: [
                                              Icon(
                                                Icons.star,
                                                color: Colors.amber,
                                                size: 14,
                                              ),
                                              SizedBox(width: 4),
                                              Text(
                                                "4.0",
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.grey,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                "Rp ${prod['harga']}",
                                                style: const TextStyle(
                                                  color: Color(0xFFC68B59),
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13,
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                          DetailProdukPage(
                                                            produk: prod,
                                                          ),
                                                    ),
                                                  );
                                                },
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: const Color(
                                                          0xFFC68B59,
                                                        ).withValues(alpha: 0.3),
                                                        blurRadius: 6,
                                                        spreadRadius: 1,
                                                        offset: const Offset(0, 3),
                                                      ),
                                                    ],
                                                  ),
                                                  child: const CircleAvatar(
                                                    radius: 14,
                                                    backgroundColor: Color(
                                                      0xFFC68B59,
                                                    ),
                                                    child: Icon(
                                                      Icons.add,
                                                      size: 14,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget Kategori Menggunakan Gambar Kartun ICONS8 COLOR dengan Selektor State Dinamis
  Widget _buildCategoryItem(String name, String imageUrl) {
    bool isSelected = _selectedCategory == name; // Memeriksa apakah kategori ini sedang aktif

    return GestureDetector(
      onTap: () {
        setState(() {
          if (_selectedCategory == name) {
            _selectedCategory = null; // Mematikan filter jika diklik sekali lagi
          } else {
            _selectedCategory = name; // Mengaktifkan filter kategori yang dipilih
          }
        });
      },
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              // Jika aktif, background menjadi emas menyala, jika tidak tetap krem
              color: isSelected ? const Color(0xFFC68B59) : const Color(0xFFFBEEDB),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? const Color(0xFFC68B59) : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Image.network(
              imageUrl,
              fit: BoxFit.contain,
              // Mengganti warna gambar kartun menjadi putih jika terpilih agar kontras
              color: isSelected ? Colors.white : null, 
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: TextStyle(
              fontSize: 11,
              // Mengubah warna teks menjadi emas jika terpilih
              color: isSelected ? const Color(0xFFC68B59) : const Color(0xFF4E342E), 
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}