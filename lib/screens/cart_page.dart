import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'checkout_page.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  Widget _buildProductImage(String? path) {
    if (path == null || path.isEmpty) {
      return const Icon(Icons.bakery_dining, size: 40, color: Color(0xFFC68B59));
    }
    if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 40, color: Color(0xFFC68B59)),
      );
    }
    if (File(path).existsSync()) {
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 40, color: Color(0xFFC68B59)),
      );
    }
    return const Icon(Icons.bakery_dining, size: 40, color: Color(0xFFC68B59));
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text("Keranjang Belanja", style: TextStyle(color: Color(0xFF4E342E), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4E342E)),
      ),
      body: user == null
          ? const Center(child: Text("Silakan login"))
          : StreamBuilder<QuerySnapshot>(
              // Mengalirkan data produk di keranjang secara real-time dari Firestore
              stream: FirebaseFirestore.instance.collection('users').doc(user.uid).collection('cart').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFFC68B59)));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shopping_cart_outlined, size: 70, color: Colors.grey),
                        SizedBox(height: 10),
                        Text("Keranjang belanja Anda masih kosong.", style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }

                final cartDocs = snapshot.data!.docs;

                // Menghitung grand total harga seluruh belanjaan secara otomatis
                int grandTotal = cartDocs.fold(0, (sum, doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return sum + ((data['total_harga'] ?? 0) as int);
                });

                return Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: cartDocs.length,
                        itemBuilder: (context, index) {
                          var doc = cartDocs[index];
                          var data = doc.data() as Map<String, dynamic>;

                          return Card(
                            color: Colors.white,
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: ListTile(
                              leading: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
                                clipBehavior: Clip.antiAlias,
                                child: _buildProductImage(data['gambar']),
                              ),
                              title: Text(data['nama'] ?? 'Roti', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4E342E))),
                              subtitle: Text("${data['jumlah']} pcs x Rp ${data['harga']}", style: const TextStyle(color: Colors.grey)),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text("Rp ${data['total_harga']}", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFC68B59))),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                                    onPressed: () async {
                                      // Hapus item dari keranjang Firestore
                                      await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('cart').doc(doc.id).delete();
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    
                    // PANEL TOTAL HARGA & CHECOUT DI BAGIAN BAWAH KERANJANG
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("TOTAL BELANJA", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4E342E))),
                              Text("Rp $grandTotal", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFC68B59), fontSize: 18)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              // Trik Cerdas: Meneruskan seluruh total belanjaan keranjang sebagai 1 item transaksi terpadu ke CheckoutPage
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CheckoutPage(
                                    produk: {
                                      'nama': 'Belanjaan Keranjang Roti',
                                      'harga': grandTotal,
                                      'gambar': 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=400',
                                    },
                                    jumlah: 1,
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFC68B59),
                              minimumSize: const Size.fromHeight(50),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text("Lanjutkan ke Pembayaran", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          )
                        ],
                      ),
                    )
                  ],
                );
              },
            ),
    );
  }
}