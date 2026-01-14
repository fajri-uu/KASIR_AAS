import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/cart_provider.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _isLoading = false;

  Future<void> _bayar() async { // Hapus parameter BuildContext context
    final cart = context.read<CartProvider>();
    final supabase = Supabase.instance.client;

    if (cart.items.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      // 1. Simpan Transaksi Utama
      final transactionResponse = await supabase.from('transactions').insert({
        'total_price': cart.totalPrice,
        'cashier_id': supabase.auth.currentUser?.id,
      }).select().single();

      final transactionId = transactionResponse['id'];

      // 2. Simpan Detail Barang
      final List<Map<String, dynamic>> itemsToInsert = cart.items.map((item) {
        return {
          'transaction_id': transactionId,
          'product_id': item['id'],
          'quantity': 1,
          'subtotal': item['price'],
        };
      }).toList();

      await supabase.from('transaction_items').insert(itemsToInsert);

      // CEK MOUNTED: Untuk keamanan BuildContext setelah async (Menghilangkan Error 3, 4, 5)
      if (!mounted) return;

      cart.clearCart();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaksi Berhasil!')),
      );
      Navigator.pop(context); 
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text('Konfirmasi Pesanan', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: cart.items.length,
              itemBuilder: (context, index) {
                final item = cart.items[index];
                return Card(
                  // PERBAIKAN ERROR 1: EdgeInsets.only, bukan EdgeInsets.bottom
                  margin: const EdgeInsets.only(bottom: 12), 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        item['image_url'] ?? 'https://via.placeholder.com/50',
                        width: 50, height: 50, fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                    trailing: Text("Rp ${item['price']}", 
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                  ),
                );
              },
            ),
          ),
          _buildBottomBar(cart),
        ],
      ),
    );
  }

  Widget _buildBottomBar(CartProvider cart) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)]
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Total", style: TextStyle(fontSize: 16)),
              Text("Rp ${cart.totalPrice.toInt()}", 
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue)),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              // Panggil fungsi tanpa kirim context
              onPressed: _isLoading ? null : _bayar, 
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: _isLoading 
                ? const CircularProgressIndicator(color: Colors.white) 
                : const Text('PROSES TRANSAKSI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}