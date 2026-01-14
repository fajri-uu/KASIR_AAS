import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HistoryScreen extends StatelessWidget {
  final supabase = Supabase.instance.client;

  HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Transaksi')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        // Mengambil data transaksi diurutkan dari yang terbaru
        future: supabase.from('transactions').select().order('created_at', ascending: false),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Belum ada transaksi.'));
          }

          final transactions = snapshot.data!;

          return ListView.builder(
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              final trx = transactions[index];
              final DateTime date = DateTime.parse(trx['created_at']);

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                child: ListTile(
                  leading: const Icon(Icons.receipt_long, color: Colors.blue),
                  title: Text("Total: Rp ${trx['total_price']}"),
                  subtitle: Text("Tanggal: ${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute}"),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // Opsional: Tampilkan detail barang yang dibeli
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}