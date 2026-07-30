import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart'; // Impor pustaka kamera & galeri
import 'login_page.dart';
import 'admin_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ImagePicker _picker = ImagePicker();

  // Fungsi untuk memicu kamera atau galeri ponsel
  Future<void> _pickImage(ImageSource source, String uid) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 50, // Mengompres ukuran gambar agar ringan dimuat
      );

      if (pickedFile != null) {
        // Menyimpan jalur lokasi gambar lokal ke Firestore
        await FirebaseFirestore.instance.collection('users').doc(uid).update({
          'profile_image_path': pickedFile.path,
        });

        if (!mounted) return;
        setState(() {}); // Memperbarui tampilan avatar di layar secara real-time
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Foto profil berhasil diperbarui!')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil gambar: $e')),
      );
    }
  }

  // Membuat dialog pilihan sumber gambar (BottomSheet) dari bawah layar
  void _showPickImageDialog(BuildContext context, String uid) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFFF8F0),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: Color(0xFFC68B59)),
                title: const Text('Ambil dari Galeri', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4E342E))),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.gallery, uid);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined, color: Color(0xFFC68B59)),
                title: const Text('Ambil dari Kamera', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4E342E))),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera, uid);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Fungsi pembantu untuk memuat gambar dari file lokal secara aman
  Widget _buildAvatar(String? path) {
    if (path != null && path.isNotEmpty && File(path).existsSync()) {
      return CircleAvatar(
        radius: 46,
        backgroundImage: FileImage(File(path)),
      );
    }
    // Tampilan default jika foto profil belum diatur
    return const CircleAvatar(
      radius: 46,
      backgroundColor: Color(0xFFC68B59),
      child: Icon(Icons.person, size: 50, color: Colors.white),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text("Profil", style: TextStyle(color: Color(0xFF4E342E), fontWeight: FontWeight.bold)), 
        backgroundColor: Colors.transparent, 
        elevation: 0
      ),
      body: user == null
          ? const Center(child: Text("Silakan login"))
          : FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance.collection('users').doc(user.uid).get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFFC68B59)));
                }
                
                String nama = "Pelanggan Toko Roti";
                String telepon = "-";
                String? imagePath;

                if (snapshot.hasData && snapshot.data!.exists) {
                  var data = snapshot.data!.data() as Map<String, dynamic>;
                  nama = data['nama'] ?? nama;
                  telepon = data['telepon'] ?? telepon;
                  imagePath = data['profile_image_path']; // Memuat lokasi gambar dari Firestore
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Sesi Avatar Profil Interaktif
                      Center(
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: () => _showPickImageDialog(context, user.uid),
                              child: Stack(
                                children: [
                                  _buildAvatar(imagePath),
                                  // Tombol Kamera Melingkar di Pojok Kanan Bawah Foto
                                  const Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: CircleAvatar(
                                      radius: 15,
                                      backgroundColor: Color(0xFF4E342E),
                                      child: Icon(Icons.camera_alt, size: 14, color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(nama, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4E342E))),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFC68B59).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text("Gold Member", style: TextStyle(color: Color(0xFFC68B59), fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 25),
                      
                      // List Menu Opsi Profil
                      Expanded(
                        child: ListView(
                          children: [
                            _buildProfileTile(context, Icons.assignment_outlined, "Pesanan Saya"),
                            _buildProfileTile(context, Icons.location_on_outlined, "Daftar Alamat"),
                            _buildProfileTile(context, Icons.payment, "Metode Pembayaran"),
                            _buildProfileTile(context, Icons.favorite_outline, "Favorit Saya"),
                            
                            // Akses khusus Panel Admin untuk Asesor
                            _buildProfileTile(
                              context, 
                              Icons.admin_panel_settings, 
                              "Panel Admin (Khusus Asesor)", 
                              targetPage: const AdminPage()
                            ),
                          ],
                        ),
                      ),
                      
                      ElevatedButton.icon(
                        onPressed: () async {
                          await FirebaseAuth.instance.signOut();
                          if (context.mounted) {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (context) => const LoginPage()),
                              (route) => false,
                            );
                          }
                        },
                        icon: const Icon(Icons.logout, color: Colors.white),
                        label: const Text("Keluar (Logout)", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4E342E), padding: const EdgeInsets.all(14)),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildProfileTile(BuildContext context, IconData icon, String title, {Widget? targetPage}) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFFC68B59)),
        title: Text(title, style: const TextStyle(fontSize: 13, color: Color(0xFF4E342E), fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        onTap: () {
          if (targetPage != null) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => targetPage),
            );
          }
        },
      ),
    );
  }
}