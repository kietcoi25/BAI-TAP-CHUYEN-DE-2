import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/food.dart';
import '../../models/review.dart';
import '../../controllers/review_controller.dart';
import '../../controllers/cart_controller.dart';

class FoodDetailScreen extends StatefulWidget {
  final Food food;
  const FoodDetailScreen({super.key, required this.food});

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  final _commentController = TextEditingController();
  double _rating = 5.0;

  // Helper hiển thị ảnh (hỗ trợ cả asset + Firebase Storage)
  Widget _buildFoodImage(String imageUrl, double height) {
    final isNetwork = imageUrl.startsWith('http') || imageUrl.startsWith('https');
    if (isNetwork) {
      return Image.network(
        imageUrl,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(height: height, color: Colors.grey[200], child: const Center(child: CircularProgressIndicator()));
        },
        errorBuilder: (_, __, ___) => Container(
          height: height,
          color: Colors.grey[300],
          child: const Icon(Icons.restaurant, size: 60, color: Colors.grey),
        ),
      );
    }
    return Image.asset(
      imageUrl,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        height: height,
        color: Colors.grey[300],
        child: const Icon(Icons.restaurant, size: 60, color: Colors.grey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reviewController = Provider.of<ReviewController>(context);
    final cartController = Provider.of<CartController>(context);
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(title: Text(widget.food.name), backgroundColor: Colors.green),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildFoodImage(widget.food.imageUrl, 280),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.food.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                  Text('${widget.food.price.toStringAsFixed(0)}đ', style: const TextStyle(fontSize: 24, color: Colors.green, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(widget.food.description, style: const TextStyle(fontSize: 16)),
                  const Divider(height: 30),

                  const Text('Đánh giá', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),

                  StreamBuilder<List<Review>>(
                    stream: reviewController.getReviews(widget.food.id),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return Text('Lỗi: ${snapshot.error}', style: const TextStyle(color: Colors.red));
                      }

                      final reviews = snapshot.data ?? [];
                      if (reviews.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(child: Text('Chưa có đánh giá nào.\nHãy là người đầu tiên!', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey))),
                        );
                      }

                      return Column(
                        children: reviews.map((r) => Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            title: Row(children: [Text(r.userName, style: const TextStyle(fontWeight: FontWeight.bold)), const Spacer(), Text('${r.rating} ⭐')]),
                            subtitle: Text(r.comment),
                            trailing: r.userId == uid
                                ? IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => reviewController.deleteReview(r.id))
                                : null,
                          ),
                        )).toList(),
                      );
                    },
                  ),

                  const SizedBox(height: 24),
                  const Text('Viết đánh giá của bạn', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

                  RatingBar.builder(
                    initialRating: _rating,
                    minRating: 1,
                    itemCount: 5,
                    itemBuilder: (_, __) => const Icon(Icons.star, color: Colors.amber),
                    onRatingUpdate: (rating) => setState(() => _rating = rating),
                  ),

                  TextField(
                    controller: _commentController,
                    decoration: const InputDecoration(labelText: 'Nhận xét của bạn', border: OutlineInputBorder()),
                    maxLines: 3,
                  ),

                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_commentController.text.trim().isEmpty) return;
                        final review = Review(
                          id: '',
                          foodId: widget.food.id,
                          userId: uid,
                          userName: 'Bạn',
                          rating: _rating,
                          comment: _commentController.text,
                          timestamp: Timestamp.now(),
                        );
                        reviewController.addReview(review);
                        _commentController.clear();
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cảm ơn đánh giá của bạn!')));
                      },
                      child: const Text('Gửi đánh giá'),
                    ),
                  ),

                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                      onPressed: () {
                        cartController.addToCart(widget.food);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã thêm vào giỏ hàng ✓')));
                      },
                      child: const Text('Thêm vào giỏ hàng', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}