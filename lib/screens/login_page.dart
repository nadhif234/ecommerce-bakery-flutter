import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'register_page.dart';
import 'main_navigation.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // TAMBAHAN IMPOR
import 'admin_dashboard.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _rememberMe = false;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // SINKRONISASI ROLE: Periksa apakah user yang login ini terdaftar sebagai Admin atau Customer
      final doc = await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).get();
      String role = 'customer';
      if (doc.exists) {
        role = doc.get('role') ?? 'customer';
      }

      if (!mounted) return;

      // Jika perannya adalah Admin, arahkan ke Dashboard Admin
      if (role == 'admin') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AdminDashboard()),
        );
      } else {
        // Jika perannya Customer/Tamu, kembalikan ke halaman navigasi utama
        if (Navigator.canPop(context)) {
          Navigator.pop(context); 
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainNavigation()),
          );
        }
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Login gagal: ${e.message}'),
          backgroundColor: Colors.red[800],
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 20.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Color(0xFFC68B59),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.cookie, size: 60, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 15),
                const Center(
                  child: Text(
                    "Selamat Datang!",
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF4E342E)),
                  ),
                ),
                const Center(
                  child: Text(
                    "Masuk untuk menikmati roti hangat segar setiap hari",
                    style: TextStyle(color: Color(0xFF8D6E63), fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 35),
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: 'Email / No HP',
                    labelStyle: const TextStyle(color: Color(0xFF8D6E63)),
                    prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFFC68B59)),
                    filled: true,
                    fillColor: Colors.white,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: Color(0xFFC68B59), width: 1.5),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide(color: Color(0xFFD7CCC8)),
                    ),
                  ),
                  validator: (v) => v!.isEmpty ? 'Masukkan email Anda' : null,
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Kata Sandi',
                    labelStyle: const TextStyle(color: Color(0xFF8D6E63)),
                    prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFFC68B59)),
                    filled: true,
                    fillColor: Colors.white,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: Color(0xFFC68B59), width: 1.5),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide(color: Color(0xFFD7CCC8)),
                    ),
                  ),
                  validator: (v) => v!.isEmpty ? 'Masukkan password Anda' : null,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: _rememberMe,
                          activeColor: const Color(0xFFC68B59),
                          onChanged: (val) {
                            setState(() => _rememberMe = val ?? false);
                          },
                        ),
                        const Text("Remember me", style: TextStyle(color: Color(0xFF4E342E), fontSize: 12)),
                      ],
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text("Lupa Kata Sandi?", style: TextStyle(color: Color(0xFFC68B59), fontSize: 12)),
                    )
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC68B59),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white) 
                    : const Text("MASUK", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                ),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Belum punya akun? ", style: TextStyle(color: Color(0xFF8D6E63))),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const RegisterPage()),
                        );
                      },
                      child: const Text("Daftar di sini", style: TextStyle(color: Color(0xFFC68B59), fontWeight: FontWeight.bold)),
                    )
                  ],
                ),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bakery_dining, size: 40, color: Colors.brown[100]),
                    const SizedBox(width: 15),
                    Icon(Icons.breakfast_dining, size: 50, color: Colors.brown[100]),
                    const SizedBox(width: 15),
                    Icon(Icons.bakery_dining_outlined, size: 40, color: Colors.brown[100]),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}