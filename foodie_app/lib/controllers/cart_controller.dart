import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/food.dart';

class CartController with ChangeNotifier {
  final List<CartItem> _items = [];
  List<CartItem> get items => _items;
  double get totalAmount => _items.fold(0, (sum, item) => sum + item.total);

  void addToCart(Food food) {
    final index = _items.indexWhere((i) => i.food.id == food.id);
    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(CartItem(food: food));
    }
    notifyListeners();
  }

  void removeItem(String foodId) {
    _items.removeWhere((i) => i.food.id == foodId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}