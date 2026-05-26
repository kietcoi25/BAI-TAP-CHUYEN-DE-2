import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/cart_controller.dart';
import 'payment_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartController>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Giỏ hàng 🛒'), backgroundColor: Colors.green),
      body: cart.items.isEmpty
          ? const Center(child: Text('Giỏ hàng trống', style: TextStyle(fontSize: 20)))
          : ListView.builder(
        itemCount: cart.items.length,
        itemBuilder: (context, i) {
          final item = cart.items[i];
          final isNetwork = item.food.imageUrl.startsWith('http') || item.food.imageUrl.startsWith('https');

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: isNetwork
                    ? Image.network(item.food.imageUrl, width: 70, height: 70, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.restaurant, size: 40))
                    : Image.asset(item.food.imageUrl, width: 70, height: 70, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.restaurant, size: 40)),
              ),
              title: Text(item.food.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${item.food.price.toStringAsFixed(0)}đ × ${item.quantity}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: const Icon(Icons.remove), onPressed: () => cart.removeItem(item.food.id)),
                  Text('${item.quantity}', style: const TextStyle(fontSize: 18)),
                  IconButton(icon: const Icon(Icons.add), onPressed: () => cart.addToCart(item.food)),
                  IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => cart.removeItem(item.food.id)),
                ],
              ),
            ),
          );
        },
      ),
      bottomSheet: cart.items.isEmpty
          ? null
          : Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Tổng tiền: ${cart.totalAmount.toStringAsFixed(0)}đ',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentScreen())),
                child: const Text('Thanh toán ngay', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}