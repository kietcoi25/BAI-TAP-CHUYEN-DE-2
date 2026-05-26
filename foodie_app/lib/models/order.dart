import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_item.dart';

class AppOrder {                                      // ← ĐÃ ĐỔI TÊN
  final String id;
  final String userId;
  final List<CartItem> items;
  final double totalAmount;
  final String status;
  final Timestamp createdAt;

  AppOrder({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalAmount,
    this.status = 'pending',
    required this.createdAt,
  });
}