import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/food_card.dart';
import '../../controllers/food_controller.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});
  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final foodController = Provider.of<FoodController>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu 🍜'),
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Tìm món ăn...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (val) => setState(() => searchQuery = val.toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder(
              stream: foodController.foods,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final list = snapshot.data!
                    .where((f) => f.name.toLowerCase().contains(searchQuery))
                    .toList();

                if (list.isEmpty) {
                  return const Center(child: Text('Không tìm thấy món ăn'));
                }

                return ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, i) => FoodCard(food: list[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}