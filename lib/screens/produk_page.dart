import 'package:flutter/material.dart';
import 'detail_produk_page.dart';

class ProdukPage extends StatelessWidget {
  const ProdukPage({super.key});

  final List<Map<String, dynamic>> _allProducts = const [
    {
      "nama": "Croissant Cokelat Keju",
      "harga": 18000,
      "deskripsi": "Croissant renyah berlapis cokelat Belgia hangat.",
      "gambar": "https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=400",
      "label": "Freshly Baked"
    },
    {
      "nama": "Roti Tawar Gandum",
      "harga": 15000,
      "deskripsi": "Roti gandum utuh organik kaya serat sehat.",
      "gambar": "https://images.unsplash.com/photo-1509440159596-0249088772ff?w=400",
      "label": "Premium Quality"
    },
    {
      "nama": "Kue Tiramisu Klasik",
      "harga": 35000,
      "deskripsi": "Kue tiramisu lembut dengan aroma espresso asli.",
      "gambar": "https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=400",
      "label": "Freshly Baked"
    },
    {
      "nama": "Donat Gula Lembut",
      "harga": 10000,
      "deskripsi": "Donat kentang empuk bertabur gula salju manis.",
      "gambar": "https://images.unsplash.com/photo-1551024601-bec78aea704b?w=400",
      "label": "Best Seller"
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text("Katalog Roti Kakak", style: TextStyle(color: Color(0xFF4E342E), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        itemCount: _allProducts.length,
        itemBuilder: (context, index) {
          final prod = _allProducts[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailProdukPage(produk: prod),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  // Bayangan Halus Bernuansa Cokelat Hangat
                  BoxShadow(
                    color: const Color(0xFF4E342E).withValues(alpha: 0.04),
                    blurRadius: 10,
                    spreadRadius: 1,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    // Gambar Roti Bulat Mulus
                    Container(
                      width: 95,
                      height: 95,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.network(prod['gambar'], fit: BoxFit.cover),
                    ),
                    const SizedBox(width: 16),
                    // Detail Roti Rapi & Terstruktur
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            prod['nama'],
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF4E342E)),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            prod['deskripsi'],
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "Rp ${prod['harga']}",
                            style: const TextStyle(color: Color(0xFFC68B59), fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Tombol Tambah Mengambang Emas (Floating Add Button)
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetailProdukPage(produk: prod),
                          ),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFC68B59).withValues(alpha: 0.25),
                              blurRadius: 6,
                              spreadRadius: 1,
                              offset: const Offset(0, 3),
                            )
                          ],
                        ),
                        child: const CircleAvatar(
                          radius: 16,
                          backgroundColor: Color(0xFFC68B59),
                          child: Icon(Icons.add, size: 16, color: Colors.white),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}