import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/main_navigation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
      home: const MainNavigation(), // Langsung masuk ke aplikasi utama (Guest Mode)
    );
  }
}