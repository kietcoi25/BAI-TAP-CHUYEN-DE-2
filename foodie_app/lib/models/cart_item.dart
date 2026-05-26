import 'food.dart';

class CartItem {
  final Food food;
  int quantity;
  CartItem({required this.food, this.quantity = 1});

  double get total => food.price * quantity;

  Map<String, dynamic> toMap() => {
    'foodId': food.id,
    'name': food.name,
    'price': food.price,
    'quantity': quantity,
  };
}