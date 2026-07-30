import 'dart:math';
import 'package:flutter/material.dart';
import 'main_navigation.dart';

class InvoicePage extends StatelessWidget {
  final Map<String, dynamic> orderData;
  const InvoicePage({super.key, required this.orderData});

  // Fungsi membuat garis putus-putus khas kertas struk thermal kasir
  Widget _buildDashedLine() {
    return Row(
      children: List.generate(30, (index) {
        return Expanded(
          child: Container(
            color: index % 2 == 0 ? Colors.transparent : Colors.grey[300],
            height: 1.5,
          ),
        );
      }),
    );
  }

  // Fungsi dinamis untuk mencetak Tanggal dan Waktu riil
  String _formatInvoiceDate() {
    DateTime now = DateTime.now();
    List<String> months = [
      "Januari", "Februari", "Maret", "April", "Mei", "Juni",
      "Juli", "Agustus", "September", "Oktober", "November", "Desember"
    ];
    return "${now.day} ${months[now.month - 1]} ${now.year} - ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
  }

  Widget _buildReceiptRow(String label, String value, {bool isBold = false, bool isPrice = false, bool isLong = false}) {
    return Row(
      crossAxisAlignment: isLong ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              color: isPrice ? const Color(0xFFC68B59) : const Color(0xFF4E342E),
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
            textAlign: TextAlign.end,
            maxLines: isLong ? 3 : 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    String txId = "TRX-20260728-${Random().nextInt(90000) + 10000}";

    return Scaffold(
      backgroundColor: const Color(0xFFF5EBE0), // Latar abu-krem lembut
      appBar: AppBar(
        title: const Text("Bukti Pembayaran", style: TextStyle(color: Color(0xFF4E342E), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false, // Menghilangkan tombol back karena transaksi sudah lunas
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
        child: Column(
          children: [
            // KERTAS STRUK THERMAL PUTIH
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  )
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    // Header Logo Struk
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: Color(0xFFC68B59),
                      child: Icon(Icons.check, size: 28, color: Colors.white),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "TOKO ROTI KAKAK",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF4E342E), letterSpacing: 0.8),
                    ),
                    const Text(
                      "Struk Pembayaran Digital",
                      style: TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                    const SizedBox(height: 10),
                    
                    // Label LUNAS
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        "LUNAS / PAID",
                        style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    _buildDashedLine(),
                    const SizedBox(height: 15),

                    // Informasi Transaksi Utama
                    _buildReceiptRow("ID Transaksi", txId, isBold: true),
                    const SizedBox(height: 8),
                    _buildReceiptRow("Waktu", _formatInvoiceDate()),
                    const SizedBox(height: 8),
                    // Mencetak detail metode pembayaran (E-Wallet, Transfer Bank, atau QRIS) secara dinamis
                    _buildReceiptRow("Metode Bayar", orderData['detail_pembayaran'] ?? "E-Wallet"), 
                    
                    // Jika pembeli menggunakan Transfer Bank atau E-Wallet, nomor rekening tujuan dicetak di sini
                    if (orderData['rekening_pembayaran'] != null && orderData['rekening_pembayaran'] != "-") ...[
                      const SizedBox(height: 8),
                      _buildReceiptRow("Detail Bayar", orderData['rekening_pembayaran'], isLong: true),
                    ],
                    
                    const SizedBox(height: 15),
                    _buildDashedLine(),
                    const SizedBox(height: 15),

                    // Detail Barang
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "${orderData['nama_produk']}",
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4E342E), fontSize: 13),
                        ),
                        Text(
                          "${orderData['jumlah']} pcs",
                          style: const TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Harga Satuan", style: TextStyle(color: Colors.grey, fontSize: 11)),
                        Text("Rp ${orderData['harga_produk']}", style: const TextStyle(color: Color(0xFF4E342E), fontSize: 11)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Rincian Biaya
                    _buildReceiptRow("Subtotal", "Rp ${orderData['total_harga']}"),
                    const SizedBox(height: 6),
                    _buildReceiptRow("Biaya Pengiriman", "Rp 10.000"),
                    const SizedBox(height: 6),
                    _buildReceiptRow("Diskon Promo", "-Rp 10.000"),
                    const SizedBox(height: 10),
                    _buildDashedLine(),
                    const SizedBox(height: 12),

                    // TOTAL PEMBAYARAN AKHIR
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "TOTAL BAYAR",
                          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4E342E), fontSize: 14),
                        ),
                        Text(
                          "Rp ${orderData['total_harga']}",
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFC68B59), fontSize: 16),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 15),
                    _buildDashedLine(),
                    const SizedBox(height: 15),

                    // Detail Pengiriman Pelanggan
                    _buildReceiptRow("Penerima", orderData['nama_pelanggan'], isBold: true),
                    const SizedBox(height: 6),
                    _buildReceiptRow("No. Telepon", orderData['telepon']),
                    const SizedBox(height: 6),
                    _buildReceiptRow("Alamat Rumah", orderData['alamat'], isLong: true),
                    const SizedBox(height: 6),
                    // Koordinat GPS Rumah
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("GPS Rumah", style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
                        Row(
                          children: [
                            const Icon(Icons.location_on, color: Colors.red, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              "${orderData['latitude'] ?? '0.0'}, ${orderData['longitude'] ?? '0.0'}",
                              style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 11),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),

            // TOMBOL AKSI UTAMA DI BAWAH STRUK
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Bukti pembayaran berhasil disimpan ke Galeri!')),
                );
              },
              icon: const Icon(Icons.download, color: Colors.white),
              label: const Text("Simpan Bukti (Screenshot)", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4E342E),
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const MainNavigation()),
                  (route) => false,
                );
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFC68B59), width: 1.5),
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("Kembali ke Beranda", style: TextStyle(color: Color(0xFFC68B59), fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}