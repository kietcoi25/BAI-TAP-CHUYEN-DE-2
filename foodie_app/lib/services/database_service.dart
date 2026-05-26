import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/food.dart';
import '../models/review.dart';
import '../models/order.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ==================== FOODS ====================
  Stream<List<Food>> getFoods() =>
      _db.collection('foods').snapshots().map(
            (s) => s.docs.map((d) => Food.fromFirestore(d)).toList(),
      );

  Future<void> addFood(Food food) => _db.collection('foods').add(food.toMap());
  Future<void> updateFood(String id, Food food) => _db.collection('foods').doc(id).update(food.toMap());
  Future<void> deleteFood(String id) => _db.collection('foods').doc(id).delete();

  // ==================== REVIEWS (ĐÃ FIX) ====================
  Stream<List<Review>> getReviews(String foodId) =>
      _db.collection('reviews')
          .where('foodId', isEqualTo: foodId)
      // Bỏ orderBy để tránh lỗi index
          .snapshots()
          .map((s) => s.docs.map((d) => Review.fromFirestore(d)).toList());

  Future<void> addReview(Review review) => _db.collection('reviews').add(review.toMap());
  Future<void> deleteReview(String id) => _db.collection('reviews').doc(id).delete();

  // ==================== ORDERS ====================
  Future<void> placeOrder(AppOrder order) => _db.collection('orders').add({
    'userId': order.userId,
    'items': order.items.map((e) => e.toMap()).toList(),
    'totalAmount': order.totalAmount,
    'status': order.status,
    'createdAt': order.createdAt,
  });
}