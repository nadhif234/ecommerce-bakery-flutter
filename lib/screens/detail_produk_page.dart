import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'checkout_page.dart';
import 'login_page.dart';

class DetailProdukPage extends StatefulWidget {
  final Map<String, dynamic> produk;
  const DetailProdukPage({super.key, required this.produk});

  @override
  State<DetailProdukPage> createState() => _DetailProdukPageState();
}

class _DetailProdukPageState extends State<DetailProdukPage> {
  int _quantity = 1;
  bool _isDrafting = false;
  bool _isAddingToCart = false; // Indikator loading simpan keranjang

  void _tambahJumlah() {
    setState(() {
      _quantity++;
    });
  }

  void _kurangJumlah() {
    if (_quantity > 1) {
      setState(() {
        _quantity--;
      });
    }
  }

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

  // FUNGSI KERANJANG: Menyimpan draf pesanan roti beserta jumlahnya ke Firestore sub-koleksi 'cart'
  Future<void> _masukkanKeranjang() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _bawaKeLogin();
      return;
    }

    setState(() => _isAddingToCart = true);
    try {
      int totalHarga = widget.produk['harga'] * _quantity;

      // Menyimpan barang ke sub-koleksi keranjang Firestore milik UID ini
      await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('cart').doc(widget.produk['nama']).set({
        'nama': widget.produk['nama'],
        'harga': widget.produk['harga'],
        'gambar': widget.produk['gambar'],
        'jumlah': _quantity,
        'total_harga': totalHarga,
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Roti berhasil ditambahkan ke keranjang belanja!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memasukkan keranjang: $e')),
      );
    } finally {
      if (mounted) setState(() => _isAddingToCart = false);
    }
  }

  void _bawaKeLogin() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Silakan login terlebih dahulu untuk melakukan pemesanan!')),
    );
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    ).then((_) {
      setState(() {});
    });
  }

  Future<void> _toggleFavorite(String uid, bool isFav) async {
    final docRef = FirebaseFirestore.instance.collection('users').doc(uid).collection('favorites').doc(widget.produk['nama']);
    if (isFav) {
      await docRef.delete();
    } else {
      await docRef.set(widget.produk);
    }
  }

  Future<void> _buatDrafPesanan() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      _bawaKeLogin();
      return;
    }

    setState(() {
      _isDrafting = true;
    });

    try {
      int totalHarga = widget.produk['harga'] * _quantity;

      DocumentReference docRef = await FirebaseFirestore.instance.collection('orders').add({
        'user_id': user.uid,
        'nama_pelanggan': '',
        'telepon': '',
        'alamat': '',
        'nama_produk': widget.produk['nama'],
        'harga_produk': widget.produk['harga'],
        'gambar_produk': widget.produk['gambar'],
        'jumlah': _quantity,
        'total_harga': totalHarga,
        'latitude': null,
        'longitude': null,
        'metode_pembayaran': 'E-Wallet',
        'detail_pembayaran': 'E-Wallet (OVO)',
        'rekening_pembayaran': '-',
        'status_pembayaran': 'Proses',
        'tanggal_pesan': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CheckoutPage(
            produk: widget.produk,
            jumlah: _quantity,
            orderId: docRef.id,
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuat draf transaksi: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDrafting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4E342E)),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 250,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _buildProductImage(widget.produk['gambar']),
                ),
                if (user != null)
                  Positioned(
                    top: 15,
                    right: 15,
                    child: StreamBuilder<DocumentSnapshot>(
                      stream: FirebaseFirestore.instance.collection('users').doc(user.uid).collection('favorites').doc(widget.produk['nama']).snapshots(),
                      builder: (context, snapshot) {
                        bool isFav = snapshot.hasData && snapshot.data!.exists;
                        return GestureDetector(
                          onTap: () => _toggleFavorite(user.uid, isFav),
                          child: CircleAvatar(
                            backgroundColor: Colors.white,
                            radius: 20,
                            child: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              color: isFav ? Colors.red : Colors.grey,
                              size: 22,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.produk['nama'],
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF4E342E)),
                        ),
                      ),
                      const Row(
                        children: [
                          Icon(Icons.star, color: Colors.amber, size: 20),
                          SizedBox(width: 4),
                          Text("4.0", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                        ],
                      )
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Rp ${widget.produk['harga']}",
                    style: const TextStyle(fontSize: 18, color: Color(0xFFC68B59), fontWeight: FontWeight.bold),
                  ),
                  const Divider(height: 30, color: Colors.brown),
                  const Text(
                    "Deskripsi Roti",
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF4E342E)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.produk['deskripsi'] ?? 'Roti segar dipanggang dengan bahan-bahan pilihan berkualitas tinggi.',
                    style: const TextStyle(fontSize: 13, color: Color(0xFF8D6E63), height: 1.4),
                  ),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Jumlah Pesanan",
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF4E342E)),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFFCE5CD),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: _kurangJumlah,
                              icon: const Icon(Icons.remove, color: Color(0xFF4E342E)),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16.0),
                              child: Text(
                                "$_quantity",
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF4E342E)),
                              ),
                            ),
                            IconButton(
                              onPressed: _tambahJumlah,
                              icon: const Icon(Icons.add, color: Color(0xFF4E342E)),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 40),
                  
                  // DUA TOMBOL BERDAMPINGAN: Keranjang & Beli Sekarang (Sesuai Gambar Acuan)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isAddingToCart ? null : _masukkanKeranjang,
                          icon: _isAddingToCart 
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.add_shopping_cart, color: Color(0xFFC68B59)),
                          label: const Text("Keranjang", style: TextStyle(color: Color(0xFFC68B59), fontWeight: FontWeight.bold)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFC68B59), width: 1.5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isDrafting ? null : _buatDrafPesanan,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFC68B59),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: _isDrafting
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text("Beli Sekarang", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}