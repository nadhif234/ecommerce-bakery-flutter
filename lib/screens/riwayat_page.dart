import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'checkout_page.dart'; // Impor CheckoutPage

class RiwayatPage extends StatelessWidget {
  const RiwayatPage({super.key});

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return "-";
    if (timestamp is Timestamp) {
      DateTime date = timestamp.toDate();
      return "${date.day}/${date.month}/${date.year} - ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
    }
    return timestamp.toString();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text("Riwayat Transaksi", style: TextStyle(color: Color(0xFF4E342E), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: user == null
          ? const Center(child: Text("Silakan login untuk melihat riwayat"))
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('orders')
                  .where('user_id', isEqualTo: user.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFFC68B59)));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      "Belum ada transaksi pembelian.",
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                final myOrders = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  itemCount: myOrders.length,
                  itemBuilder: (context, index) {
                    var orderDoc = myOrders[index];
                    var orderData = orderDoc.data() as Map<String, dynamic>;

                    int unitPrice = orderData['harga_produk'] ?? 0;
                    int quantity = orderData['jumlah'] ?? 1;
                    int totalPrice = orderData['total_harga'] ?? (unitPrice * quantity);

                    String statusBayar = orderData['status_pembayaran'] ?? 'Proses'; 
                    bool isPaid = statusBayar == 'Sudah Dibayar';
                    bool isProses = statusBayar == 'Proses';

                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      child: Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFFCE5CD),
                            child: Icon(Icons.receipt_long, color: Color(0xFFC68B59)),
                          ),
                          title: Text(
                            orderData['nama_produk'] ?? 'Roti Kakak',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4E342E), fontSize: 14),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("$quantity pcs x Rp $unitPrice", style: const TextStyle(fontSize: 11, color: Colors.grey)),
                              const SizedBox(height: 2),
                              Text(
                                _formatDate(orderData['tanggal_pesan']),
                                style: const TextStyle(fontSize: 10, color: Colors.grey),
                              ),
                            ],
                          ),
                          trailing: Text(
                            "Rp $totalPrice",
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFC68B59), fontSize: 14),
                          ),
                          children: [
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.0),
                              child: Divider(height: 1, color: Color(0xFFEEEEEE)),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildDetailRow("Nama Penerima", orderData['nama_pelanggan'] != "" ? orderData['nama_pelanggan'] : "Belum diisi"),
                                  const SizedBox(height: 8),
                                  _buildDetailRow("No. Telepon / WA", orderData['telepon'] != "" ? orderData['telepon'] : "Belum diisi"),
                                  const SizedBox(height: 8),
                                  _buildDetailRow("Alamat Pengiriman", orderData['alamat'] != "" ? orderData['alamat'] : "Belum diisi", isLongText: true),
                                  const SizedBox(height: 8),
                                  _buildDetailRow("Metode Bayar", orderData['detail_pembayaran'] ?? "-"),
                                  
                                  if (orderData['rekening_pembayaran'] != null && orderData['rekening_pembayaran'] != "-") ...[
                                    const SizedBox(height: 8),
                                    _buildDetailRow("Detail Rekening", orderData['rekening_pembayaran'] ?? "-", isLongText: true),
                                  ],
                                  const SizedBox(height: 8),
                                  
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(
                                        width: 120,
                                        child: Text(
                                          "Koordinat GPS",
                                          style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Row(
                                          children: [
                                            const Icon(Icons.location_on, color: Colors.red, size: 14),
                                            const SizedBox(width: 4),
                                            Text(
                                              orderData['latitude'] != null 
                                                  ? "${orderData['latitude']}, ${orderData['longitude']}"
                                                  : "Lokasi belum diambil",
                                              style: TextStyle(
                                                fontSize: 12, 
                                                color: orderData['latitude'] != null ? Colors.blue : Colors.grey, 
                                                fontWeight: FontWeight.bold
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  const Divider(height: 1, color: Color(0xFFEEEEEE)),
                                  const SizedBox(height: 12),

                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      // Status Tag Dinamis (Lunas Hijau, Proses Oranye)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: isPaid 
                                              ? Colors.green.withValues(alpha: 0.1) 
                                              : Colors.orange.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Row(
                                          children: [
                                            CircleAvatar(
                                              radius: 4, 
                                              backgroundColor: isPaid ? Colors.green : Colors.orange
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              statusBayar,
                                              style: TextStyle(
                                                color: isPaid ? Colors.green : Colors.orange, 
                                                fontSize: 10, 
                                                fontWeight: FontWeight.bold
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      
                                      // Tombol Berubah Berdasarkan Status Pembayaran
                                      isProses 
                                          ? ElevatedButton.icon(
                                              onPressed: () {
                                                // Navigasi melanjutkan pembayaran draf pesanan
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) => CheckoutPage(
                                                      produk: {
                                                        'nama': orderData['nama_produk'],
                                                        'harga': orderData['harga_produk'],
                                                        'gambar': orderData['gambar_produk'] ?? 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=400',
                                                      },
                                                      jumlah: quantity,
                                                      orderId: orderDoc.id, // Mengirimkan ID Draf transaksi yang ada
                                                    ),
                                                  ),
                                                );
                                              },
                                              icon: const Icon(Icons.payment, size: 14, color: Colors.white),
                                              label: const Text(
                                                "Lanjutkan Pembayaran", 
                                                style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold)
                                              ),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: const Color(0xFFC68B59),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                              ),
                                            )
                                          : OutlinedButton.icon(
                                              onPressed: () {},
                                              icon: const Icon(Icons.message, size: 14, color: Color(0xFFC68B59)),
                                              label: const Text("Hubungi Penjual", style: TextStyle(fontSize: 11, color: Color(0xFFC68B59))),
                                              style: OutlinedButton.styleFrom(
                                                side: const BorderSide(color: Color(0xFFC68B59)),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                              ),
                                            )
                                    ],
                                  )
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isLongText = false}) {
    return Row(
      crossAxisAlignment: isLongText ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 12, color: Color(0xFF4E342E), fontWeight: FontWeight.bold),
            maxLines: isLongText ? 3 : 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}