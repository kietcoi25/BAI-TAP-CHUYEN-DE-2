import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
// Quên thư viện qr_flutter đi, chúng ta sẽ dùng Image.network siêu mượt
import '../../controllers/cart_controller.dart';
import '../../controllers/order_controller.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartController>(context, listen: false);
    final orderController = Provider.of<OrderController>(context, listen: false);
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final total = cart.totalAmount;

    // 1. THÔNG TIN NGÂN HÀNG CỦA BẠN (Sửa lại cho đúng của bạn nhé)
    final String bankId = "MB"; // Tên viết tắt NH (VD: MB, VCB, TCB, ACB, CTG...)
    final String accountNo = "0386577672"; // Số tài khoản
    final String accountName = "NGUYEN VAN A"; // Tên chủ TK (Viết hoa, KHÔNG DẤU)
    final String addInfo = "Thanh toan don hang $uid"; // Nội dung chuyển khoản

    // 2. TẠO LINK ẢNH QR ĐỘNG TỪ VIETQR.IO (Tự động tính đúng CRC checksum)
    final String qrImageUrl =
        "https://img.vietqr.io/image/$bankId-$accountNo-compact2.png"
        "?amount=${total.toInt()}"
        "&addInfo=${Uri.encodeComponent(addInfo)}"
        "&accountName=${Uri.encodeComponent(accountName)}";

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thanh toán VietQR'),
        backgroundColor: Colors.green,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Quét mã VietQR để thanh toán', style: TextStyle(fontSize: 20)),
            const SizedBox(height: 20),

            // 3. HIỂN THỊ MÃ QR
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.green, width: 2),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Image.network(
                qrImageUrl,
                width: 280,
                height: 280,
                fit: BoxFit.cover,
                // Hiển thị vòng xoay chờ trong lúc tải ảnh từ mạng
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const SizedBox(
                    width: 280,
                    height: 280,
                    child: Center(child: CircularProgressIndicator()),
                  );
                },
                // Báo lỗi nếu rớt mạng hoặc sai thông tin
                errorBuilder: (context, error, stackTrace) => const SizedBox(
                  width: 280,
                  height: 280,
                  child: Center(
                    child: Text(
                      'Lỗi tải mã QR.\nVui lòng kiểm tra kết nối mạng!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),
            Text(
              'Số tiền: ${total.toStringAsFixed(0)} VNĐ',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red),
            ),
            const SizedBox(height: 20),

            // 4. NÚT XÁC NHẬN
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              ),
              onPressed: () async {
                try {
                  // Lưu đơn hàng lên Firebase
                  await orderController.placeOrder(cart.items, total, uid);
                  cart.clear(); // Xóa giỏ hàng

                  // Trở về trang chủ
                  if (context.mounted) {
                    Navigator.popUntil(context, (route) => route.isFirst);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Đặt hàng thành công! Đang chờ quán xác nhận.'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  // Bắt lỗi nếu lưu Firebase thất bại
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Lỗi đặt hàng: $e'), backgroundColor: Colors.red),
                  );
                }
              },
              child: const Text('Tôi đã thanh toán', style: TextStyle(fontSize: 18, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}