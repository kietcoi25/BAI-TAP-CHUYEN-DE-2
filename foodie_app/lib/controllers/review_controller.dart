import 'package:flutter/material.dart';
import '../models/review.dart';
import '../services/database_service.dart';

class ReviewController with ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  Stream<List<Review>> getReviews(String foodId) => _db.getReviews(foodId);

  Future<void> addReview(Review review) async {
    await _db.addReview(review);
    notifyListeners();
  }

  Future<void> deleteReview(String id) async {
    await _db.deleteReview(id);
    notifyListeners();
  }
}