import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../services/transaction_service.dart';

class HomeScreen extends StatefulWidget {
  // Token JWT yang didapatkan dari layar Login sebelumnya wajib disuntikkan ke sini
  final String token;

  const HomeScreen({Key? key, required this.token}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TransactionService _service = TransactionService();

  List<Transaction> _transactions = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Panggil fungsi pengambilan data saat layar pertama kali dimuat
    _fetchTransactions();
  }

  // Fungsi Async/Await untuk mengambil data dari Service Layer
  Future<void> _fetchTransactions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _service.getTransactions(widget.token);

      // Pembaharuan tampilan via setState setelah data berhasil didapat
      setState(() {
        _transactions = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  // Fungsi untuk menghapus data (Delete)
  Future<void> _deleteTransaction(int id) async {
    // Implementasi service hapus data dapat dipanggil di sini
    // await _service.deleteTransaction(widget.token, id);
    // Setelah sukses, muat ulang data:
    // _fetchTransactions();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fungsi hapus dipanggil')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan Arus Kas'),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchTransactions, // Tombol manual refresh
          )
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigasi ke halaman Form Tambah Transaksi
          // Navigator.push(context, MaterialPageRoute(builder: (_) => CreateTransactionScreen(token: widget.token)));
        },
        backgroundColor: Colors.teal,
        child: const Icon(Icons.add),
      ),
    );
  }

  // Memisahkan logika UI (Separation of Concerns)
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(_errorMessage!, textAlign: TextAlign.center),
            ElevatedButton(
              onPressed: _fetchTransactions,
              child: const Text('Coba Lagi'),
            )
          ],
        ),
      );
    }

    if (_transactions.isEmpty) {
      return const Center(child: Text('Belum ada catatan transaksi.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8.0),
      itemCount: _transactions.length,
      itemBuilder: (context, index) {
        final trx = _transactions[index];
        final isIncome = trx.category?.type == 'income';

        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isIncome ? Colors.green[100] : Colors.red[100],
              child: Icon(
                isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                color: isIncome ? Colors.green : Colors.red,
              ),
            ),
            title: Text(
              trx.category?.name ?? 'Kategori Dihapus',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('${trx.transactionDate} \n${trx.description ?? ""}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Rp ${trx.amount}',
                  style: TextStyle(
                    color: isIncome ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.grey),
                  onPressed: () => _deleteTransaction(trx.id),
                ),
              ],
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}
