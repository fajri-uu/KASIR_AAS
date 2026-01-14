class Product {
  final String id;
  final String name;
  final double price;
  final int stock;
  final String? image_url; // 1. Tambahkan baris ini

  Product({
    required this.id, 
    required this.name, 
    required this.price, 
    required this.stock,
    this.image_url, // 2. Tambahkan baris ini
  });

  // Mengubah data dari Supabase (Map) ke Objek Product
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'].toString(), // Pastikan ID dikonversi ke String
      name: map['name'] ?? 'Tanpa Nama',
      price: (map['price'] as num).toDouble(),
      stock: (map['stock'] as num).toInt(),
      image_url: map['image_url'], // 3. Tambahkan baris ini untuk mengambil URL dari database
    );
  }
}