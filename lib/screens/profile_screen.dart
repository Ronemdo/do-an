import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Cần import để lưu vào DB
import '../services/data_store.dart';
import '../services/firebase_service.dart';
import '../screens/auth_screen.dart';
import 'order_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    // Lấy thông tin người dùng hiện tại
    final user = AppData.currentUser;

    // Kiểm tra an toàn nếu user chưa đăng nhập
    if (user == null) {
      return const Scaffold(body: Center(child: Text("Chưa có thông tin người dùng")));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Hồ sơ cá nhân"),
        actions: [
          // 1. Thêm nút Sửa ở góc trên
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: "Chỉnh sửa hồ sơ",
            onPressed: () {
              _showEditDialog(context); // Gọi hàm mở popup sửa
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              color: Colors.green[50],
              child: Row(
                children: [
                  const CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.green,
                      child: Icon(Icons.person, size: 40, color: Colors.white)),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name.isNotEmpty ? user.name : "Người dùng",
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                        Text(user.email,
                            style: const TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.history, color: Colors.blue),
              title: const Text("Lịch sử đơn hàng"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const OrderHistoryScreen()));
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.location_on, color: Colors.orange),
              title: const Text("Địa chỉ giao hàng"),
              subtitle: Text(
                  user.address.isNotEmpty ? user.address : "Chưa cập nhật"),
              trailing: const Icon(Icons.edit, size: 16, color: Colors.grey),
              onTap: () => _showEditDialog(context), // Bấm vào dòng này cũng cho sửa
            ),
            ListTile(
              leading: const Icon(Icons.phone, color: Colors.purple),
              title: const Text("Số điện thoại"),
              subtitle:
                  Text(user.phone.isNotEmpty ? user.phone : "Chưa cập nhật"),
              trailing: const Icon(Icons.edit, size: 16, color: Colors.grey),
              onTap: () => _showEditDialog(context), // Bấm vào dòng này cũng cho sửa
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Đăng xuất"),
              onTap: () async {
                await FirebaseService().signOut();
                // Xóa dữ liệu tạm khi đăng xuất
                AppData.currentUser = null; 
                if (mounted) {
                  Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const LoginPage()),
                      (route) => false);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // 2. Hàm hiển thị Popup chỉnh sửa và Lưu dữ liệu
  void _showEditDialog(BuildContext context) {
    final user = AppData.currentUser!;
    
    // Tạo controller để hứng dữ liệu nhập vào, điền sẵn dữ liệu cũ
    final nameController = TextEditingController(text: user.name);
    final phoneController = TextEditingController(text: user.phone);
    final addressController = TextEditingController(text: user.address);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Cập nhật thông tin"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: "Họ và tên",
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: "Số điện thoại",
                    prefixIcon: Icon(Icons.phone),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: addressController,
                  decoration: const InputDecoration(
                    labelText: "Địa chỉ",
                    prefixIcon: Icon(Icons.location_on),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), // Hủy bỏ
              child: const Text("Hủy", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () async {
                // Lấy dữ liệu mới từ ô nhập
                String newName = nameController.text.trim();
                String newPhone = phoneController.text.trim();
                String newAddress = addressController.text.trim();

                try {
                  // Hiện loading
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (c) => const Center(child: CircularProgressIndicator()),
                  );

                  // A. Cập nhật lên Firebase Firestore
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(user.id)
                      .update({
                        'name': newName,
                        'phone': newPhone,
                        'address': newAddress,
                      });

                  // B. Cập nhật vào AppData (Bộ nhớ tạm) để app hiển thị ngay
                  setState(() {
                    user.name = newName;
                    user.phone = newPhone;
                    user.address = newAddress;
                  });

                  if (mounted) {
                    Navigator.pop(context); // Tắt loading
                    Navigator.pop(context); // Tắt dialog nhập liệu
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Cập nhật thành công!")),
                    );
                  }
                } catch (e) {
                  Navigator.pop(context); // Tắt loading nếu lỗi
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Lỗi: $e")),
                  );
                }
              },
              child: const Text("Lưu", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}