import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../models/transaction.dart';

class TransactionService {

  final String _baseUrl = 'https://16e5-2001-448a-70b0-887f-3c70-fb0c-a670-377c.ngrok-free.app/api/auth/transactions';

  // Mengambil daftar transaksi (Read)
  Future<List<Transaction>> getTransactions(String token) async {
    try {
      // Async/Await & HTTP GET dengan Bearer Token
      final response = await http.get(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10)); // Mencegah request menggantung terlalu lama

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        final List<dynamic> data = jsonResponse['data'];
        return data.map((item) => Transaction.fromJson(item)).toList();
      } else {
        throw Exception('Gagal mengambil data: ${response.statusCode}');
      }
    } on SocketException {
      // Ditangkap saat perangkat kehilangan koneksi internet total
      throw Exception('Tidak ada koneksi internet. Silakan periksa jaringan Anda.');
    } on TimeoutException {
      // Ditangkap saat durasi respon server melebihi batas waktu
      throw Exception('Koneksi ke server terputus (Timeout). Coba lagi nanti.');
    } on FormatException {
      // Ditangkap jika server mengembalikan struktur data yang rusak/bukan JSON valid
      throw Exception('Kesalahan format data dari server.');
    } catch (e) {
      throw Exception('Terjadi kesalahan tak terduga: $e');
    }
  }

  // Mencatat transaksi baru (Create)
  Future<bool> createTransaction(String token, Map<String, dynamic> transactionData) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(transactionData), // Payload body
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 201) {
        return true;
      } else {
        throw Exception('Gagal menambah transaksi: ${response.body}');
      }
    } on SocketException {
      throw Exception('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw Exception('Koneksi ke server terputus (Timeout).');
    }
  }

  // Catatan: Fungsi update() (PUT) dan delete() (DELETE) dibuat dengan pola yang persis sama.
}
