import 'package:flutter/material.dart';

class CartController {
  // Singleton pattern to keep the same data across screens
  static final CartController _instance = CartController._internal();
  factory CartController() => _instance;
  CartController._internal();

  final List<Map<String, String>> _cartItems = [];

  List<Map<String, String>> get items => _cartItems;

  void addToCart(Map<String, String> product) {
    _cartItems.add(product);
  }

  void removeFromCart(int index) {
    _cartItems.removeAt(index);
  }

  void clear() {
    _cartItems.clear();
  }

  double get total {
    double sum = 0;
    for (var item in _cartItems) {
      sum += double.parse(item['price']!.replaceAll('\$', ''));
    }
    return sum;
  }
}
