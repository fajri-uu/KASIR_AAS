import 'package:flutter/material.dart';

class CartProvider with ChangeNotifier {
  final List<Map<String, dynamic>> _items = [];

  List<Map<String, dynamic>> get items => _items;

  void addToCart(Map<String, dynamic> product) {
    _items.add(product);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  // PASTIKAN NAMA INI ADALAH totalPrice
  double get totalPrice {
    return _items.fold(0,
        (sum, item) => sum + (double.tryParse(item['price'].toString()) ?? 0));
  }
}
