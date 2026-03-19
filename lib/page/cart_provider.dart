import 'package:flutter/material.dart';

class CartProvider extends ChangeNotifier {
  final List<Map<String, dynamic>> _items = [];

  List<Map<String, dynamic>> get items => _items;

  void addToCart(String title, String image, String price, int quantity) {
    final double priceValue =
        double.tryParse(price.replaceAll(RegExp(r'[^\d.]'), '')) ?? 0.0;

    int index = _items.indexWhere((item) => item['name'] == title);

    if (index != -1) {
      _items[index]['quantity'] += quantity;
    } else {
      _items.add({
        'name': title,
        'price': priceValue,
        'image': image,
        'quantity': quantity,
      });
    }
    notifyListeners();
  }

  // ADD THIS METHOD
  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  double get totalAmount {
    return _items.fold(
      0.0,
      (sum, item) => sum + (item['price'] * item['quantity']),
    );
  }
}
