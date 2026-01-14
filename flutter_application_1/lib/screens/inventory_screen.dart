import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Stream untuk mengambil data produk terbaru
    final Stream<List<Map<String, dynamic>>> inventoryStream =
        Supabase.instance.client.from('products').stream(primaryKey: ['id']);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text('Inventory & Stock',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor:
            const Color(0xFF374151), // Warna Dark Slate sesuai Drawer
        elevation: 0,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: inventoryStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Data inventori kosong.'));
          }

          final products = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: DataTable(
                columnSpacing: 20,
                headingRowColor:
                    WidgetStateProperty.all(const Color(0xFFF9FAFB)),
                columns: const [
                  DataColumn(
                      label: Text('NAMA BARANG',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(
                      label: Text('HARGA',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(
                      label: Text('STOK',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(
                      label: Text('STATUS',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12))),
                ],
                rows: products.map((item) {
                  final int stock = item['stock'] ?? 0;
                  return DataRow(cells: [
                    DataCell(Text(item['name'] ?? '-',
                        style: const TextStyle(fontSize: 13))),
                    DataCell(Text('Rp ${item['price']}',
                        style: const TextStyle(fontSize: 13))),
                    DataCell(Text('$stock',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.bold))),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color:
                              stock > 5 ? Colors.green[100] : Colors.red[100],
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          stock > 5 ? 'Aman' : 'Menipis',
                          style: TextStyle(
                            color:
                                stock > 5 ? Colors.green[800] : Colors.red[800],
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ]);
                }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }
}
