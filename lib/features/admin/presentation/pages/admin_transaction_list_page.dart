import 'package:flutter/material.dart';
import '../../../../core/extensions/context_extension.dart';

class AdminTransactionListPage extends StatelessWidget {
  const AdminTransactionListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Transaksi'), centerTitle: true),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long, size: 64, color: Colors.teal),
            SizedBox(height: 16),
            Text('Laporan Transaksi Admin'),
            SizedBox(height: 8),
            Text('Sedang dalam pengembangan...'),
          ],
        ),
      ),
    );
  }
}
