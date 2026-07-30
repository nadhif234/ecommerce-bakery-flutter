import 'dart:io'; // Diperlukan untuk memuat gambar galeri lokal HP
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Autentikasi
import 'package:cloud_firestore/cloud_firestore.dart'; // Sinkronisasi database Firestore
import '../services/location_service.dart';
import 'detail_produk_page.dart';
import 'notifications_page.dart';
import 'cart_page.dart';
import 'login_page.dart';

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

  // STATE VARIABEL UNTUK PENYARINGAN (FILTER) DINAMIS
  String _searchQuery = "";
  String? _selectedCategory; // Menyimpan nama kategori yang sedang dipilih
  final TextEditingController _searchController = TextEditingController();

  // 1. DAFTAR BANNER DISKON DENGAN GAMBAR UTAMA ICONS8 COLOR
  final List<Map<String, dynamic>> _bannerList = const [
    {
      "diskon": "20%",
      "judul": "Beli Roti Tawar Spesial",
      "subjudul": "Roti empuk bergizi dipanggang hangat",
      "gambar": "https://img.icons8.com/color/256/bread.png",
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

  // 2. DAFTAR KATEGORI DENGAN GAMBAR KARTUN TRANSPARAN ICONS8 COLOR
  final List<Map<String, String>> _categories = const [
    {
      "nama": "Roti Tawar",
      "gambar": "https://img.icons8.com/color/256/bread.png",
    },
    {
      "nama": "Croissant",
      "gambar": "https://img.icons8.com/color/256/croissant.png",
    },
    {"nama": "Kue", "gambar": "https://img.icons8.com/color/256/cake.png"},
    {
      "nama": "Donat",
      "gambar": "https://img.icons8.com/color/256/doughnut.png",
    },
  ];

  @override
  void initState() {
    super.initState();
    _fetchGPS();
    _loadProfileData(); // Memuat data profil saat inisialisasi halaman
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Fungsi sinkronisasi profil pengguna dari database Firestore secara otomatis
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

  // Fungsi Pembantu Pemuat Gambar Roti Otomatis (Mendukung URL Internet & File Lokal Galeri HP)
  Widget _buildProductImage(String? path) {
    if (path == null || path.isEmpty) {
      return const Icon(Icons.bakery_dining, size: 50, color: Color(0xFFC68B59));
    }
    if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 50, color: Color(0xFFC68B59)),
      );
    }
    if (File(path).existsSync()) {
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 50, color: Color(0xFFC68B59)),
      );
    }
    return const Icon(Icons.bakery_dining, size: 50, color: Color(0xFFC68B59));
  }

  @override
  Widget build(BuildContext context) {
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
                              width: 120, // Membatasi lebar teks agar tidak menabrak ikon kanan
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

                    // Kanan Atas: Ikon Notifikasi & Keranjang Belanja Aktif (Bisa Diklik)
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.notifications_none_outlined, color: Colors.white, size: 26),
                          onPressed: () {
                            // Beralih ke halaman Notifikasi
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const NotificationsPage()),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 26),
                          onPressed: () {
                            final user = FirebaseAuth.instance.currentUser;
                            if (user == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Silakan login terlebih dahulu untuk membuka keranjang!')),
                              );
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginPage()));
                            } else {
                              // Beralih ke halaman Keranjang Belanja asli
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const CartPage()),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 15),

                // KOLOM PENCARIAN OVAL PREMIUM AKTIF
                TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value; // Memicu filter pencarian real-time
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
                                      const SizedBox(height: 6),
                                      Text(
                                        _gpsCoordinates.replaceAll("\n", " "),
                                        style: const TextStyle(
                                          fontSize: 8,
                                          color: Color(0xFF8D6E63),
                                          fontWeight: FontWeight.bold,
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

                    // Row Kategori dengan Ikon Ilustrasi Kartun Transparan ICONS8 COLOR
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

                    // MENGGUNAKAN STREAMBUILDER FIRESTORE (Penyaringan Terintegrasi Real-Time)
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('products').snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator(color: Color(0xFFC68B59)));
                        }
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const Center(child: Text("Tidak ada produk tersedia di server."));
                        }

                        // Mengonversi data stream dari Firestore menjadi Map
                        final rawList = snapshot.data!.docs;
                        final List<Map<String, dynamic>> convertedList = rawList.map((doc) {
                          var d = doc.data() as Map<String, dynamic>;
                          return {
                            "nama": d['nama'] ?? 'Roti',
                            "harga": d['harga'] ?? 0,
                            "deskripsi": d['deskripsi'] ?? '',
                            "gambar": d['gambar'] ?? "https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=400",
                            "label": d['label'] ?? "Freshly Baked",
                            "kategori": d['kategori'] ?? "Croissant",
                          };
                        }).toList();

                        // Menyaring produk lokal berdasarkan input ketikan & kategori pilihan secara dinamis
                        final listTampil = convertedList.where((prod) {
                          if (_selectedCategory != null && prod['kategori'] != _selectedCategory) {
                            return false;
                          }
                          if (_searchQuery.isNotEmpty && !prod['nama'].toLowerCase().contains(_searchQuery.toLowerCase())) {
                            return false;
                          }
                          return true;
                        }).toList();

                        if (listTampil.isEmpty) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 40.0),
                              child: Text(
                                "Roti yang Anda cari tidak ditemukan.",
                                style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                              ),
                            ),
                          );
                        }

                        return Padding(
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
                            itemCount: listTampil.length,
                            itemBuilder: (context, index) {
                              final prod = listTampil[index];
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
                                                child: _buildProductImage(prod['gambar']), // Pemuat gambar otomatis pintar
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
                        );
                      },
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