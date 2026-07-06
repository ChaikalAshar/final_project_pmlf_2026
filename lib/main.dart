import 'package:flutter/material.dart';
import 'screens/home_screen.dart'; // Import halaman utama yang sudah kita buat

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Catatan Keuangan Pribadi',
      debugShowCheckedModeBanner: false, // Menghilangkan banner debug di pojok kanan atas
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true, // Menggunakan desain Material 3 yang modern
      ),
      // Mengubah halaman awal (Home) langsung ke HomeScreen arus kas
      // Untuk sementara, kita isi token dengan string dummy agar bisa melewati validasi token backend saat pengujian UI
      home: const HomeScreen(token: 'eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJodHRwOi8vMTI3LjAuMC4xOjgwMDAvYXBpL2F1dGgvbG9naW4iLCJpYXQiOjE3ODMyOTY0ODIsImV4cCI6MTc4MzMwMDA4MiwibmJmIjoxNzgzMjk2NDgyLCJqdGkiOiJZTGxYQk5GZDRoWUc1d25WIiwic3ViIjoiMSIsInBydiI6IjIzYmQ1Yzg5NDlmNjAwYWRiMzllNzAxYzQwMDg3MmRiN2E1OTc2ZjcifQ.KmoVL4IFxFmnb5MZRLbZejQGhXIhrnecP59n5nA-Ddo'),
    );
  }
}
