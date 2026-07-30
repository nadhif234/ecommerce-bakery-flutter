import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Impor Firestore
import 'screens/main_navigation.dart';
import 'screens/admin_dashboard.dart'; // Impor Dashboard Admin

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = MyHttpOverrides(); 
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Toko Roti Kakak',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFFF8F0),
        primaryColor: const Color(0xFFC68B59),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4E342E),
          primary: const Color(0xFFC68B59),
          secondary: const Color(0xFF8D6E63),
        ),
        useMaterial3: true,
      ),
      home: const AuthStateWrapper(), // Mengarahkan ke wrapper cerdas pendeteksi role
    );
  }
}

// WRAPPER CERDAS: Mendeteksi apakah user aktif adalah Admin atau Customer saat aplikasi dibuka
class AuthStateWrapper extends StatefulWidget {
  const AuthStateWrapper({super.key});

  @override
  State<AuthStateWrapper> createState() => _AuthStateWrapperState();
}

class _AuthStateWrapperState extends State<AuthStateWrapper> {
  bool _checking = true;
  Widget _screen = const MainNavigation(); // Default Guest/Customer

  @override
  void initState() {
    super.initState();
    _checkUserRole();
  }

  Future<void> _checkUserRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (doc.exists) {
          final role = doc.get('role') ?? 'customer';
          if (role == 'admin') {
            _screen = const AdminDashboard();
          } else {
            _screen = const MainNavigation();
          }
        }
      } catch (e) {
        _screen = const MainNavigation();
      }
    } else {
      _screen = const MainNavigation(); // Tetap Guest Mode jika belum login
    }

    if (mounted) {
      setState(() {
        _checking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Color(0xFFC68B59))),
      );
    }
    return _screen;
  }
}