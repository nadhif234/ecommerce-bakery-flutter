import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/location_service.dart';

class AlamatPage extends StatefulWidget {
  const AlamatPage({super.key});

  @override
  State<AlamatPage> createState() => _AlamatPageState();
}

class _AlamatPageState extends State<AlamatPage> {
  final _alamatController = TextEditingController();
  bool _isLoadingGps = false;

  // Fungsi mengambil koordinat dan menerjemahkan alamat via GPS secara otomatis
  Future<void> _ambilAlamatGps() async {
    setState(() => _isLoadingGps = true);
    try {
      Position position = await LocationService.getCurrentLocation();
      final url = Uri.parse(
        "https://nominatim.openstreetmap.org/reverse?format=json&lat=${position.latitude}&lon=${position.longitude}&zoom=18&addressdetails=1"
      );
      final response = await http.get(url, headers: {'User-Agent': 'serkom_application'});
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        setState(() {
          _alamatController.text = decoded['display_name'] ?? '';
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal GPS: $e')));
    } finally {
      setState(() => _isLoadingGps = false);
    }
  }

  // Menambahkan alamat baru ke dalam daftar array 'alamat_list' di Firestore
  Future<void> _tambahAlamat(String uid, List<dynamic> currentList) async {
    if (_alamatController.text.trim().isEmpty) return;
    
    List<dynamic> updatedList = List.from(currentList);
    updatedList.add(_alamatController.text.trim());

    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'alamat_list': updatedList,
      // Jika ini adalah alamat pertama, set sebagai alamat utama otomatis
      if (updatedList.length == 1) 'alamat': _alamatController.text.trim()
    }, SetOptions(merge: true));

    _alamatController.clear();
  }

  // Menyetel salah satu alamat dari list sebagai alamat utama (Primary Address)
  Future<void> _setAlamatUtama(String uid, String alamat) async {
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'alamat': alamat,
    }, SetOptions(merge: true));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Alamat utama berhasil diperbarui!')));
  }

  // Menghapus alamat dari daftar
  Future<void> _hapusAlamat(String uid, String alamat, List<dynamic> currentList) async {
    List<dynamic> updatedList = List.from(currentList);
    updatedList.remove(alamat);
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'alamat_list': updatedList,
    }, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text("Daftar Alamat", style: TextStyle(color: Color(0xFF4E342E), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4E342E)),
      ),
      body: user == null
          ? const Center(child: Text("Silakan login"))
          : StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                List<dynamic> alamatList = [];
                String alamatUtama = "";
                if (snapshot.hasData && snapshot.data!.exists) {
                  var data = snapshot.data!.data() as Map<String, dynamic>;
                  alamatList = data['alamat_list'] ?? [];
                  alamatUtama = data['alamat'] ?? "";
                }

                return Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Input Tambah Alamat Baru
                      TextField(
                        controller: _alamatController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: "Tambah Alamat Baru",
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          suffixIcon: IconButton(
                            icon: _isLoadingGps 
                                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                                : const Icon(Icons.my_location, color: Color(0xFFC68B59)),
                            onPressed: _ambilAlamatGps,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () => _tambahAlamat(user.uid, alamatList),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC68B59)),
                        child: const Text("Simpan Alamat", style: TextStyle(color: Colors.white)),
                      ),
                      const SizedBox(height: 20),
                      const Text("Daftar Alamat Saya", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF4E342E))),
                      const SizedBox(height: 10),
                      
                      // List Daftar Alamat dari Firestore
                      Expanded(
                        child: ListView.builder(
                          itemCount: alamatList.length,
                          itemBuilder: (context, index) {
                            String alamat = alamatList[index].toString();
                            bool isUtama = alamat == alamatUtama;

                            return Card(
                              color: Colors.white,
                              child: ListTile(
                                title: Text(alamat, style: const TextStyle(fontSize: 12, color: Color(0xFF4E342E))),
                                subtitle: isUtama 
                                    ? const Text("Alamat Utama", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 10))
                                    : null,
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (!isUtama)
                                      IconButton(
                                        icon: const Icon(Icons.check_circle_outline, color: Colors.grey),
                                        onPressed: () => _setAlamatUtama(user.uid, alamat),
                                      ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                                      onPressed: () => _hapusAlamat(user.uid, alamat, alamatList),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}