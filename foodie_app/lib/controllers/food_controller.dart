import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// IMPORT ĐÚNG MODEL FOOD
import '../models/food.dart';
import '../services/database_service.dart';

class FoodController with ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  // Lấy danh sách món ăn
  Stream<List<Food>> get foods => _db.getFoods();

  // Thêm món ăn
  Future<void> addFood(Food food) async {
    await _db.addFood(food);
    notifyListeners();
  }

  // Cập nhật món ăn
  Future<void> updateFood(String id, Food food) async {
    await _db.updateFood(id, food);
    notifyListeners();
  }

  // Xóa món ăn
  Future<void> deleteFood(String id) async {
    await _db.deleteFood(id);
    notifyListeners();
  }
}