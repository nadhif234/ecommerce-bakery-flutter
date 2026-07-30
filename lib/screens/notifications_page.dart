import 'package:flutter/material.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> notifList = [
      {
        "judul": "Selamat Bergabung di Roti Kakak! 🎉",
        "pesan": "Nikmati kehangatan roti segar premium yang langsung dipanggang dari oven dapur kami setiap hari.",
        "waktu": "Baru Saja"
      },
      {
        "judul": "Promo JMP Diskon 20% Aktif! 🍰",
        "pesan": "Dapatkan potongan harga spesial 20% untuk pembelian Roti Tawar Gandum hari ini. Buruan pesan!",
        "waktu": "2 Jam Lalu"
      },
      {
        "judul": "Sistem Pembayaran QRIS Diperbarui 💳",
        "pesan": "Kini Anda bisa bertransaksi lebih cepat dengan pilihan pindai kode QRIS dinamis di halaman Checkout.",
        "waktu": "Kemarin"
      }
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text("Notifikasi", style: TextStyle(color: Color(0xFF4E342E), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4E342E)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: notifList.length,
        itemBuilder: (context, index) {
          final notif = notifList[index];
          return Card(
            color: Colors.white,
            margin: const EdgeInsets.symmetric(vertical: 6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFFCE5CD),
                child: Icon(Icons.notifications, color: Color(0xFFC68B59)),
              ),
              title: Text(notif['judul']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF4E342E))),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(notif['pesan']!, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 6),
                  Text(notif['waktu']!, style: const TextStyle(fontSize: 9, color: Color(0xFFC68B59), fontWeight: FontWeight.bold)),
                ],
              ),
              isThreeLine: true,
            ),
          );
        },
      ),
    );
  }
}