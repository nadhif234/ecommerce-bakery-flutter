import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart'; 
import 'login_page.dart';
import 'edit_profile_page.dart'; 
import 'riwayat_page.dart'; // Impor halaman riwayat belanja asli
import 'alamat_page.dart'; // Impor halaman daftar alamat asli
import 'payment_methods_page.dart'; // Impor halaman metode pembayaran asli
import 'favorites_page.dart'; // Impor halaman roti favorit asli

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source, String uid) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 50,
      );

      if (pickedFile != null) {
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'profile_image_path': pickedFile.path,
        }, SetOptions(merge: true));

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Foto profil berhasil diperbarui!')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan gambar: $e')),
      );
    }
  }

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

  Widget _buildAvatar(String? path) {
    if (path != null && path.isNotEmpty && File(path).existsSync()) {
      return CircleAvatar(
        radius: 46,
        backgroundImage: FileImage(File(path)),
      );
    }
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
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.account_circle_outlined, size: 85, color: Color(0xFFC68B59)),
                    const SizedBox(height: 16),
                    const Text(
                      "Belum Masuk Akun",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4E342E)),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Yuk, masuk ke akun Anda sekarang untuk memantau profil pribadi, memesan roti hangat, dan melihat riwayat belanja!",
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const LoginPage()),
                        ).then((_) {
                          setState(() {}); 
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC68B59),
                        minimumSize: const Size(200, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      child: const Text("Masuk Sekarang", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            )
          : StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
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
                  imagePath = data['profile_image_path'];
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: () => _showPickImageDialog(context, user.uid),
                              child: Stack(
                                children: [
                                  _buildAvatar(imagePath),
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
                      
                      // SELURUH LIST MENU SEKARANG TELAH TERINTEGRASI SECARA FUNGSIONAL
                      Expanded(
                        child: ListView(
                          children: [
                            _buildProfileTile(
                              context, 
                              Icons.edit_outlined, 
                              "Edit Profil",
                              targetPage: EditProfilePage(currentNama: nama, currentTelepon: telepon),
                            ),
                            _buildProfileTile(
                              context, 
                              Icons.assignment_outlined, 
                              "Pesanan Saya",
                              targetPage: const RiwayatPage(), // Hubungkan ke Riwayat
                            ),
                            _buildProfileTile(
                              context, 
                              Icons.location_on_outlined, 
                              "Daftar Alamat",
                              targetPage: const AlamatPage(), // Hubungkan ke Alamat
                            ),
                            _buildProfileTile(
                              context, 
                              Icons.payment, 
                              "Metode Pembayaran",
                              targetPage: const PaymentMethodsPage(), // Hubungkan ke Metode Pembayaran
                            ),
                            _buildProfileTile(
                              context, 
                              Icons.favorite_outline, 
                              "Favorit Saya",
                              targetPage: const FavoritesPage(), // Hubungkan ke Favorit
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