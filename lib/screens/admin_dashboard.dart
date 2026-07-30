import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart'; 
import 'login_page.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    ManageProductsPage(),
    ManageOrdersPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(canvasColor: const Color(0xFF4E342E)),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          selectedItemColor: const Color(0xFFC68B59),
          unselectedItemColor: const Color(0xFFD7CCC8),
          type: BottomNavigationBarType.fixed,
          onTap: (index) {
            setState(() => _selectedIndex = index);
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.bakery_dining), label: 'Kelola Produk'),
            BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Kelola Pesanan'),
          ],
        ),
      ),
    );
  }
}

// ====================================================
// TAB 1: HALAMAN KELOLA PRODUK (CRUD) - REAL-TIME
// ====================================================
class ManageProductsPage extends StatefulWidget {
  const ManageProductsPage({super.key});

  @override
  State<ManageProductsPage> createState() => _ManageProductsPageState();
}

class _ManageProductsPageState extends State<ManageProductsPage> {
  final _namaController = TextEditingController();
  final _hargaController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _labelController = TextEditingController();
  
  final ImagePicker _imagePicker = ImagePicker();
  String? _productImagePath; 
  String _selectedCategory = "Croissant";

  Widget _buildProductImagePreview(String? path) {
    if (path == null || path.isEmpty) {
      return Container(
        height: 100,
        width: double.infinity,
        color: Colors.grey[200],
        child: const Icon(Icons.image, size: 40, color: Colors.grey),
      );
    }
    if (path.startsWith('http')) {
      return Image.network(path, height: 100, width: double.infinity, fit: BoxFit.cover);
    }
    if (File(path).existsSync()) {
      return Image.file(File(path), height: 100, width: double.infinity, fit: BoxFit.cover);
    }
    return Container(
      height: 100,
      width: double.infinity,
      color: Colors.grey[200],
      child: const Icon(Icons.broken_image, size: 40, color: Colors.grey),
    );
  }

  void _showProductForm({String? docId, Map<String, dynamic>? data}) {
    if (data != null) {
      _namaController.text = data['nama'] ?? '';
      _hargaController.text = (data['harga'] ?? 0).toString();
      _deskripsiController.text = data['deskripsi'] ?? '';
      _labelController.text = data['label'] ?? '';
      _selectedCategory = data['kategori'] ?? 'Croissant';
      _productImagePath = data['gambar'];
    } else {
      _namaController.clear();
      _hargaController.clear();
      _deskripsiController.clear();
      _labelController.clear();
      _selectedCategory = "Croissant";
      _productImagePath = null;
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            scrollable: true,
            title: Text(data != null ? "Ubah Roti" : "Tambah Roti Baru", style: const TextStyle(color: Color(0xFF4E342E), fontWeight: FontWeight.bold)),
            content: Column(
              children: [
                _buildProductImagePreview(_productImagePath),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () async {
                    final XFile? image = await _imagePicker.pickImage(source: ImageSource.gallery, imageQuality: 50);
                    if (image != null) {
                      setDialogState(() {
                        _productImagePath = image.path; 
                      });
                    }
                  },
                  icon: const Icon(Icons.photo_library, color: Colors.white, size: 16),
                  label: const Text("Pilih Foto dari Galeri", style: TextStyle(color: Colors.white, fontSize: 12)),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC68B59)),
                ),
                TextField(controller: _namaController, decoration: const InputDecoration(labelText: 'Nama Roti')),
                TextField(controller: _hargaController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Harga (Rp)')),
                TextField(controller: _deskripsiController, decoration: const InputDecoration(labelText: 'Deskripsi')),
                TextField(controller: _labelController, decoration: const InputDecoration(labelText: 'Label (Contoh: Freshly Baked)')),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory, 
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: ["Roti Tawar", "Croissant", "Kue", "Donat"].map((cat) {
                    return DropdownMenuItem(value: cat, child: Text(cat));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) _selectedCategory = val;
                  },
                )
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal", style: TextStyle(color: Colors.grey))),
              ElevatedButton(
                onPressed: () async {
                  // Ambil instansi navigator sebelum jeda asinkronus (async gap) berjalan
                  final navigator = Navigator.of(ctx); 

                  final payload = {
                    'nama': _namaController.text.trim(),
                    'harga': int.tryParse(_hargaController.text.trim()) ?? 0,
                    'deskripsi': _deskripsiController.text.trim(),
                    'gambar': _productImagePath ?? '', 
                    'label': _labelController.text.trim().isNotEmpty ? _labelController.text.trim() : "Freshly Baked",
                    'kategori': _selectedCategory,
                  };

                  if (docId != null) {
                    await FirebaseFirestore.instance.collection('products').doc(docId).update(payload);
                  } else {
                    await FirebaseFirestore.instance.collection('products').add(payload);
                  }
                  
                  navigator.pop(); // Menggunakan instansi navigator aman
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC68B59)),
                child: const Text("Simpan", style: TextStyle(color: Colors.white)),
              )
            ],
          );
        }
      ),
    );
  }

  Widget _buildListAvatar(String? path) {
    if (path == null || path.isEmpty) {
      return const CircleAvatar(backgroundColor: Color(0xFFFBEEDB), child: Icon(Icons.bakery_dining, color: Color(0xFFC68B59)));
    }
    if (path.startsWith('http')) {
      return CircleAvatar(backgroundImage: NetworkImage(path));
    }
    if (File(path).existsSync()) {
      return CircleAvatar(backgroundImage: FileImage(File(path)));
    }
    return const CircleAvatar(backgroundColor: Color(0xFFFBEEDB), child: Icon(Icons.broken_image, color: Colors.grey));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text("Kelola Produk (CRUD)", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF4E342E),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              // Ambil instansi navigator sebelum jeda asinkronus (async gap) berjalan
              final navigator = Navigator.of(context); 
              await FirebaseAuth.instance.signOut();
              
              navigator.pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LoginPage()), 
                (r) => false
              );
            },
          )
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('products').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFC68B59)));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Belum ada produk terdaftar. Klik + untuk tambah."));
          }

          final prods = snapshot.data!.docs;

          return ListView.builder(
            itemCount: prods.length,
            itemBuilder: (context, index) {
              var doc = prods[index];
              var data = doc.data() as Map<String, dynamic>;

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  leading: _buildListAvatar(data['gambar']), 
                  title: Text(data['nama'] ?? '-', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("Rp ${data['harga']} | Kategori: ${data['kategori']}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showProductForm(docId: doc.id, data: data)),
                      IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () async {
                        await FirebaseFirestore.instance.collection('products').doc(doc.id).delete();
                      }),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showProductForm(),
        backgroundColor: const Color(0xFFC68B59),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

// ====================================================
// TAB 2: HALAMAN KELOLA PESANAN (MENGUBAH STATUS PESANAN)
// ====================================================
class ManageOrdersPage extends StatelessWidget {
  const ManageOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text("Kelola Transaksi", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF4E342E),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('orders').orderBy('tanggal_pesan', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Belum ada pesanan masuk."));
          }

          final orders = snapshot.data!.docs;

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              var orderDoc = orders[index];
              var orderData = orderDoc.data() as Map<String, dynamic>;

              String statusBayar = orderData['status_pembayaran'] ?? 'Proses';
              bool isPaid = statusBayar == 'Sudah Dibayar';

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ExpansionTile(
                  leading: const Icon(Icons.cookie, color: Color(0xFFC68B59)),
                  title: Text("${orderData['nama_pelanggan']} - ${orderData['nama_produk']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("Total: Rp ${orderData['total_harga']}", style: const TextStyle(color: Color(0xFFC68B59))),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        // PERBAIKAN TYPO: Menggunakan titik dua (:) alih-alih tanda panah (=>)
                        crossAxisAlignment: CrossAxisAlignment.start, 
                        children: [
                          Text("No. Telepon: ${orderData['telepon']}"),
                          const SizedBox(height: 5),
                          Text("Alamat: ${orderData['alamat']}"),
                          const SizedBox(height: 5),
                          Text("GPS: ${orderData['latitude'] ?? '0.0'}, ${orderData['longitude'] ?? '0.0'}"),
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              DropdownButton<String>(
                                value: statusBayar == 'Proses' || statusBayar == 'Sudah Dibayar' ? statusBayar : 'Proses',
                                items: ["Proses", "Sudah Dibayar"].map((st) {
                                  return DropdownMenuItem(value: st, child: Text(st));
                                }).toList(),
                                onChanged: (newStatus) async {
                                  if (newStatus != null) {
                                    await FirebaseFirestore.instance.collection('orders').doc(orderDoc.id).update({
                                      'status_pembayaran': newStatus,
                                    });
                                  }
                                },
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: isPaid ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(statusBayar, style: TextStyle(color: isPaid ? Colors.green : Colors.orange, fontWeight: FontWeight.bold, fontSize: 11)),
                              )
                            ],
                          )
                        ],
                      ),
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}