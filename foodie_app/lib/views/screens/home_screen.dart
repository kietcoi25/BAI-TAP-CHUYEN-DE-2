import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../widgets/food_card.dart';
import '../../controllers/food_controller.dart';
import '../../models/food.dart';
import 'food_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final foodController = Provider.of<FoodController>(context);
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      body: StreamBuilder<List<Food>>(
        stream: foodController.foods,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }

          final foods = snapshot.data ?? [];

          if (foods.isEmpty) {
            return const Center(child: Text('Chưa có món ăn nào'));
          }

          // Flash Sale (giả lập giảm 20%)
          final flashSaleFoods = foods.take(8).toList();

          // Món ăn yêu thích (rating >= 4.0)
          final favoriteFoods = foods
              .where((f) => f.averageRating >= 4.0)
              .toList();
          if (favoriteFoods.isEmpty) {
            favoriteFoods.addAll(foods.take(6));
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ==================== WELCOME ====================
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 50, 20, 30),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1B5E20), Color(0xFF43A047)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Xin chào, ${currentUser?.email?.split('@')[0] ?? "bạn"} 👋',
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Hôm nay bạn muốn ăn gì?',
                        style: TextStyle(fontSize: 18, color: Colors.white70),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ==================== FLASH SALE ====================
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Text('⚡', style: TextStyle(fontSize: 26)),
                          Text(' FLASH SALE', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.red)),
                        ],
                      ),
                      const Text('Kết thúc sau 01:45:22', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 235,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(left: 16),
                    itemCount: flashSaleFoods.length,
                    itemBuilder: (context, index) {
                      final food = flashSaleFoods[index];
                      final salePrice = (food.price * 0.8).roundToDouble();
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: GestureDetector(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FoodDetailScreen(food: food))),
                          child: Container(
                            width: 165,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8)],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                      child: _buildFoodImage(food.imageUrl, 130),
                                    ),
                                    Positioned(
                                      top: 8,
                                      left: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(12)),
                                        child: const Text('-20%', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                                      ),
                                    ),
                                  ],
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(food.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                                      Row(
                                        children: [
                                          Text('${salePrice.toStringAsFixed(0)}đ', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.red)),
                                          const SizedBox(width: 8),
                                          Text('${food.price.toStringAsFixed(0)}đ', style: TextStyle(decoration: TextDecoration.lineThrough, color: Colors.grey[500], fontSize: 13)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 28),

                // ==================== MÓN ĂN YÊU THÍCH ====================
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('❤️ Món ăn yêu thích', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 280, // ĐÃ FIX TẠI ĐÂY: Tăng chiều cao lên 280 để tránh lỗi Overflowed
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(left: 16),
                    itemCount: favoriteFoods.length,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: SizedBox(width: 155, child: FoodCard(food: favoriteFoods[index])),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // ==================== TẤT CẢ MÓN ĂN ====================
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('🍽️ Tất cả món ăn', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: foods.length,
                  itemBuilder: (context, index) => FoodCard(food: foods[index]),
                ),

                const SizedBox(height: 100),
              ],
            ),
          );
        },
      ),
    );
  }

  // Helper hiển thị ảnh (hỗ trợ cả asset và network)
  Widget _buildFoodImage(String imageUrl, double height) {
    if (imageUrl.startsWith('http') || imageUrl.startsWith('https')) {
      return Image.network(
        imageUrl,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(height: height, color: Colors.grey[300], child: const Icon(Icons.restaurant, size: 50)),
      );
    }
    return Image.asset(
      imageUrl,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(height: height, color: Colors.grey[300], child: const Icon(Icons.restaurant, size: 50)),
    );
  }
}