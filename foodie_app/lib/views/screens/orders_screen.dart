import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Đơn hàng của tôi'),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: uid)
        // Tạm bỏ orderBy để tránh lỗi index
        // .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          // 1. Đang loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Đang tải đơn hàng...', style: TextStyle(fontSize: 16)),
                ],
              ),
            );
          }

          // 2. Có lỗi
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 80, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text('Lỗi khi tải đơn hàng', style: TextStyle(fontSize: 18)),
                  const SizedBox(height: 8),
                  Text('Chi tiết: ${snapshot.error}',
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                      textAlign: TextAlign.center),
                ],
              ),
            );
          }

          // 3. Không có đơn hàng nào
          final orders = snapshot.data?.docs ?? [];
          if (orders.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long, size: 90, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Bạn chưa có đơn hàng nào', style: TextStyle(fontSize: 20)),
                  Text('Hãy đặt món ăn đầu tiên nhé!', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          // 4. Hiển thị danh sách đơn hàng
          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, i) {
              final data = orders[i].data() as Map<String, dynamic>;
              final timestamp = data['createdAt'] as Timestamp?;
              final dateStr = timestamp != null
                  ? timestamp.toDate().toString().substring(0, 16)
                  : 'Không xác định';

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text('Đơn #$dateStr'),
                  subtitle: Text(
                    '${data['items']?.length ?? 0} món - ${data['totalAmount']?.toStringAsFixed(0) ?? "0"}đ',
                  ),
                  trailing: Text(
                    (data['status'] ?? 'pending').toUpperCase(),
                    style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}