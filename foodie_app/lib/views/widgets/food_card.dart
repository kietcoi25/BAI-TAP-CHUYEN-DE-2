import 'package:flutter/material.dart';
import '../../models/food.dart';
import '../screens/food_detail_screen.dart';

class FoodCard extends StatelessWidget {
  final Food food;
  final bool compact;   // Dùng cho phần Món ăn yêu thích (không bị tràn)

  const FoodCard({
    super.key,
    required this.food,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isNetwork = food.imageUrl.startsWith('http') || food.imageUrl.startsWith('https');
    final imageHeight = compact ? 115.0 : 140.0;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => FoodDetailScreen(food: food)),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: isNetwork
                  ? Image.network(
                food.imageUrl,
                height: imageHeight,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: imageHeight,
                  color: Colors.grey[300],
                  child: const Icon(Icons.restaurant, size: 45),
                ),
              )
                  : Image.asset(
                food.imageUrl,
                height: imageHeight,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: imageHeight,
                  color: Colors.grey[300],
                  child: const Icon(Icons.restaurant, size: 45),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.name,
                    style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold, height: 1.2),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    food.category,
                    style: TextStyle(color: Colors.grey[600], fontSize: 12.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${food.price.toStringAsFixed(0)}đ',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                      Row(
                        children: [
                          Text(food.averageRating.toStringAsFixed(1)),
                          const Icon(Icons.star, color: Colors.amber, size: 18),
                        ],
                      ),
                    ],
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