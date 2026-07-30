import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'checkout_page.dart';
import 'login_page.dart'; // Impor LoginPage

class DetailProdukPage extends StatefulWidget {
  final Map<String, dynamic> produk;
  const DetailProdukPage({super.key, required this.produk});

  @override
  State<DetailProdukPage> createState() => _DetailProdukPageState();
}

class _DetailProdukPageState extends State<DetailProdukPage> {
  int _quantity = 1;
  bool _isDrafting = false;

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

  Future<void> _buatDrafPesanan() async {
    final user = FirebaseAuth.instance.currentUser;

    // PROTEKSI LOGIN (Jika pembeli adalah tamu/belum login, arahkan ke LoginPage)
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan login terlebih dahulu untuk melanjutkan pemesanan!')),
      );
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      ).then((_) {
        // Refresh halaman saat kembali dari login
        setState(() {});
      });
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
              child: Image.network(
                widget.produk['gambar'],
                fit: BoxFit.cover,
              ),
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
                  ElevatedButton(
                    onPressed: _isDrafting ? null : _buatDrafPesanan,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC68B59),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      minimumSize: const Size.fromHeight(50),
                    ),
                    child: _isDrafting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Beli Sekarang", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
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