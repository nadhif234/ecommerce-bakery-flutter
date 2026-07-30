import 'dart:io'; // Impor pustaka file lokal
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'detail_produk_page.dart';

class ProdukPage extends StatelessWidget {
  const ProdukPage({super.key});

  // Fungsi pembantu untuk memuat gambar dari URL atau file lokal HP secara aman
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
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text("cari rotimu di RotiQU", style: TextStyle(color: Color(0xFF4E342E), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('products').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFC68B59)));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Tidak ada produk tersedia di server."));
          }

          final rawList = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            itemCount: rawList.length,
            itemBuilder: (context, index) {
              var doc = rawList[index];
              var prod = doc.data() as Map<String, dynamic>;

              String nama = prod['nama'] ?? 'Roti';
              int harga = prod['harga'] ?? 0;
              String deskripsi = prod['deskripsi'] ?? '';
              String gambar = prod['gambar'] ?? '';

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetailProdukPage(produk: {
                        'nama': nama,
                        'harga': harga,
                        'deskripsi': deskripsi,
                        'gambar': gambar,
                      }),
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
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
                        Container(
                          width: 95,
                          height: 95,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: _buildProductImage(gambar), // Pemanggilan pemuat gambar otomatis
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                nama,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF4E342E)),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                deskripsi,
                                style: const TextStyle(fontSize: 11, color: Colors.grey),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Rp $harga",
                                style: const TextStyle(color: Color(0xFFC68B59), fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => DetailProdukPage(produk: {
                                  'nama': nama,
                                  'harga': harga,
                                  'deskripsi': deskripsi,
                                  'gambar': gambar,
                                }),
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
          );
        },
      ),
    );
  }
}