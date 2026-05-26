import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// Đảm bảo tên file import trùng khớp với tên file thực tế trong thư mục models của bạn
import '../models/order.dart';
import '../models/cart_item.dart';
import '../services/database_service.dart';

class OrderController with ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  Future<void> placeOrder(List<CartItem> items, double total, String userId) async {
    // Sửa Order thành AppOrder để khớp với class trong models/order.dart
    final order = AppOrder(
      id: 'ORDER-${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      items: items,
      totalAmount: total,
      createdAt: Timestamp.now(),
    );

    await _db.placeOrder(order); // Hàm này trong DatabaseService cũng phải nhận tham số là AppOrder
    notifyListeners();
  }
}