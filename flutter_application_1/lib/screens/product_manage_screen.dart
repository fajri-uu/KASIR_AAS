import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProductManageScreen extends StatefulWidget {
  const ProductManageScreen({super.key});

  @override
  _ProductManageScreenState createState() => _ProductManageScreenState();
}

class _ProductManageScreenState extends State<ProductManageScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();

  File? _imageFile;
  Uint8List? _webImage;
  bool _isLoading = false;

  // --- FUNGSI HAPUS BARANG ---
  Future<void> _deleteProduct(String id, String? imageUrl) async {
    setState(() => _isLoading = true);
    try {
      // 1. Hapus Gambar dari Storage jika ada menggunakan nama bucket product+images
      if (imageUrl != null && imageUrl.isNotEmpty) {
        final fileName = imageUrl.split('/').last;
        await Supabase.instance.client.storage
            .from('product+images')
            .remove(['public/$fileName']);
      }

      // 2. Hapus Data dari Tabel
      await Supabase.instance.client.from('products').delete().eq('id', id);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Barang berhasil dihapus!'),
            backgroundColor: Colors.orange),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Gagal menghapus: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // --- FUNGSI SIMPAN BARANG ---
  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      String? imageUrl;

      if (_imageFile != null || _webImage != null) {
        final fileName = 'prod_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final path = 'public/$fileName';

        // Upload menggunakan nama bucket yang sesuai dashboard Anda
        if (kIsWeb) {
          await Supabase.instance.client.storage
              .from('product+images')
              .uploadBinary(path, _webImage!);
        } else {
          await Supabase.instance.client.storage
              .from('product+images')
              .upload(path, _imageFile!);
        }

        imageUrl = Supabase.instance.client.storage
            .from('product+images')
            .getPublicUrl(path);
      }

      // Simpan data ke tabel products
      await Supabase.instance.client.from('products').insert({
        'name': _nameController.text,
        'price': int.parse(_priceController.text),
        'stock': int.parse(_stockController.text),
        'image_url': imageUrl,
      });

      _nameController.clear();
      _priceController.clear();
      _stockController.clear();
      setState(() {
        _imageFile = null;
        _webImage = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Barang berhasil disimpan!'),
            backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      if (kIsWeb) {
        final bytes = await image.readAsBytes();
        setState(() => _webImage = bytes);
      } else {
        setState(() => _imageFile = File(image.path));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Stok & Barang',
            style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF3B82F6),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 120,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey[400]!),
                        ),
                        child: _webImage != null
                            ? Image.memory(_webImage!, fit: BoxFit.cover)
                            : (_imageFile != null
                                ? Image.file(_imageFile!, fit: BoxFit.cover)
                                : const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.camera_alt,
                                          size: 40, color: Colors.grey),
                                      Text("Pilih Foto Produk",
                                          style: TextStyle(color: Colors.grey)),
                                    ],
                                  )),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildField(
                        _nameController, 'Nama Barang', Icons.inventory),
                    _buildField(_priceController, 'Harga', Icons.attach_money,
                        isNum: true),
                    _buildField(_stockController, 'Stok', Icons.numbers,
                        isNum: true),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _saveProduct,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('SIMPAN BARANG',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Divider(thickness: 2),
          // DAFTAR BARANG REALTIME
          Expanded(
            flex: 3,
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: Supabase.instance.client
                  .from('products')
                  .stream(primaryKey: ['id']),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final products = snapshot.data!;
                if (products.isEmpty) {
                  return const Center(child: Text("Belum ada data produk"));
                }

                return ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final p = products[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 5),
                      child: ListTile(
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: Colors.grey[300],
                          ),
                          child: p['image_url'] != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(5),
                                  child: Image.network(p['image_url'],
                                      fit: BoxFit.cover),
                                )
                              : const Icon(Icons.image),
                        ),
                        title: Text(p['name'],
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle:
                            Text('Stok: ${p['stock']} | Rp ${p['price']}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () =>
                              _showDeleteDialog(p['id'], p['image_url']),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(String id, String? imageUrl) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Barang?'),
        content: const Text('Data ini akan dihapus permanen dari database.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _deleteProduct(id, imageUrl);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String label, IconData icon,
      {bool isNum = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: TextFormField(
        controller: ctrl,
        keyboardType: isNum ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
      ),
    );
  }
}
