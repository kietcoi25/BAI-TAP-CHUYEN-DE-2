import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../../controllers/food_controller.dart';
import '../../models/food.dart';
import '../../data/sample_foods.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    final foodController = Provider.of<FoodController>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý món ăn (Admin)'),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder<List<Food>>(
        stream: foodController.foods,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final foods = snapshot.data ?? [];

          if (foods.isEmpty) {
            return const Center(
              child: Text('Chưa có món ăn nào.\nNhấn + để thêm', textAlign: TextAlign.center),
            );
          }

          return ListView.builder(
            itemCount: foods.length,
            itemBuilder: (context, index) {
              final food = foods[index];
              return ListTile(
                leading: Image.asset(food.imageUrl, width: 60, height: 60, fit: BoxFit.cover),
                title: Text(food.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${food.price.toStringAsFixed(0)}đ - ${food.category}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showEditDialog(context, food, foodController),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _confirmDelete(context, food, foodController),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showAddDialog(context, foodController),
      ),
    );
  }

  // ====================== THÊM MÓN ĂN ======================
  void _showAddDialog(BuildContext context, FoodController controller) {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String? imageUrl;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Thêm món ăn mới'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Tên món ăn')),
              TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'Giá (VNĐ)'), keyboardType: TextInputType.number),
              TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Mô tả')),

              const SizedBox(height: 16),
              const Text('Ảnh món ăn', style: TextStyle(fontWeight: FontWeight.bold)),

              // Nút chọn ảnh từ máy
              ElevatedButton.icon(
                onPressed: () async {
                  final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
                  if (file == null) return;

                  // Upload lên Firebase Storage
                  final ref = FirebaseStorage.instance.ref().child('foods/${DateTime.now().millisecondsSinceEpoch}.jpg');
                  await ref.putFile(File(file.path));
                  imageUrl = await ref.getDownloadURL();

                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã upload ảnh thành công')));
                },
                icon: const Icon(Icons.photo_library),
                label: const Text('Chọn từ thư viện'),
              ),

              const SizedBox(height: 8),
              const Text('hoặc', style: TextStyle(color: Colors.grey)),

              // Nhập link ảnh thủ công
              TextField(
                decoration: const InputDecoration(labelText: 'Nhập link ảnh (assets/images/...)'),
                onChanged: (value) => imageUrl = value,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              if (imageUrl == null || imageUrl!.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng chọn hoặc nhập link ảnh')));
                return;
              }

              final food = Food(
                id: '',
                name: nameCtrl.text,
                description: descCtrl.text,
                price: double.tryParse(priceCtrl.text) ?? 0,
                imageUrl: imageUrl!,
                category: 'Món chính',
              );

              controller.addFood(food);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã thêm món ăn')));
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }

  // ====================== SỬA MÓN ĂN ======================
  void _showEditDialog(BuildContext context, Food food, FoodController controller) {
    final nameCtrl = TextEditingController(text: food.name);
    final priceCtrl = TextEditingController(text: food.price.toString());
    final descCtrl = TextEditingController(text: food.description);
    String? imageUrl = food.imageUrl;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sửa món ăn'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Tên món ăn')),
              TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'Giá (VNĐ)'), keyboardType: TextInputType.number),
              TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Mô tả')),

              const SizedBox(height: 16),
              const Text('Ảnh món ăn', style: TextStyle(fontWeight: FontWeight.bold)),

              ElevatedButton.icon(
                onPressed: () async {
                  final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
                  if (file == null) return;

                  final ref = FirebaseStorage.instance.ref().child('foods/${DateTime.now().millisecondsSinceEpoch}.jpg');
                  await ref.putFile(File(file.path));
                  imageUrl = await ref.getDownloadURL();
                },
                icon: const Icon(Icons.photo_library),
                label: const Text('Chọn ảnh mới'),
              ),

              const SizedBox(height: 8),
              const Text('hoặc', style: TextStyle(color: Colors.grey)),

              TextField(
                decoration: const InputDecoration(labelText: 'Link ảnh'),
                controller: TextEditingController(text: imageUrl),
                onChanged: (value) => imageUrl = value,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              final updatedFood = Food(
                id: food.id,
                name: nameCtrl.text,
                description: descCtrl.text,
                price: double.tryParse(priceCtrl.text) ?? food.price,
                imageUrl: imageUrl ?? food.imageUrl,
                category: food.category,
                averageRating: food.averageRating,
                reviewCount: food.reviewCount,
              );
              controller.updateFood(food.id, updatedFood);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã cập nhật món ăn')));
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  // ====================== XÓA MÓN ĂN ======================
  void _confirmDelete(BuildContext context, Food food, FoodController controller) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa món ăn'),
        content: Text('Bạn chắc chắn muốn xóa "${food.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          TextButton(
            onPressed: () {
              controller.deleteFood(food.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa món ăn')));
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}