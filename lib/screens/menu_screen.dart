import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../repositories/menu_repository.dart';
import '../repositories/auth_repository.dart';
import '../models/menu_item.dart';
import 'item_detail_screen.dart';
import 'reservation_screen.dart';
import 'reservation_list_screen.dart'; // Import màn hình danh sách đặt bàn
import 'admin/admin_screen.dart'; // Import trang admin

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Menu Nhà Hàng - 1771020440"), // Mã SV của bạn
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          // Nút Admin
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            tooltip: "Trang quản trị",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AdminScreen()),
              );
            },
          ),
          // 1. Nút xem Lịch sử đặt bàn (Phần 4.5 - 7 điểm)
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: "Lịch sử đặt bàn",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ReservationListScreen()),
              );
            },
          ),
          // 2. Nút Đặt bàn mới (Phần 4.4 - 15 điểm)
          IconButton(
            icon: const Icon(Icons.add_task),
            tooltip: "Đặt bàn mới",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ReservationScreen()),
              );
            },
          ),
          // Nút đăng xuất
          PopupMenuButton<String>(
            icon: const Icon(Icons.account_circle),
            onSelected: (value) async {
              if (value == 'logout') {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Đăng xuất"),
                    content: const Text("Bạn có chắc muốn đăng xuất?"),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text("Hủy"),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text("Đăng xuất", style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await AuthRepository().signOut();
                  // StreamBuilder trong main.dart sẽ tự động chuyển về LoginScreen
                }
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'info',
                enabled: false,
                child: Text(
                  FirebaseAuth.instance.currentUser?.email ?? 'User',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 8),
                    Text("Đăng xuất", style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: StreamBuilder<List<MenuItem>>(
        // Lấy dữ liệu Real-time từ Firebase Firestore
        stream: MenuRepository().getAllMenuItems(), // Kết nối trực tiếp với Firebase
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Lỗi: ${snapshot.error}"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.orange));
          }

          final menuItems = snapshot.data ?? [];
          if (menuItems.isEmpty) {
            return const Center(child: Text("Thực đơn hiện đang trống."));
          }

          // Hiển thị GridView 2 cột (Phần 4.2 - 8 điểm)
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,           // Hiển thị 2 cột
              childAspectRatio: 0.72,      // Tỉ lệ cân đối cho ảnh và chữ
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: menuItems.length,
            itemBuilder: (context, index) {
              final item = menuItems[index];
              return InkWell(
                // Sự kiện nhấn để xem chi tiết (Phần 4.3 - 10 điểm)
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ItemDetailScreen(item: item),
                    ),
                  );
                },
                child: Card(
                  elevation: 3,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Ảnh món ăn lấy từ URL trong Firestore
                      Expanded(
                        child: Image.network(
                          item.imageUrl,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, e, s) => 
                            const Center(child: Icon(Icons.fastfood, size: 50, color: Colors.grey)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "${item.price.toInt()} VNĐ",
                              style: const TextStyle(
                                color: Colors.deepOrange, 
                                fontWeight: FontWeight.bold
                              ),
                            ),
                            const SizedBox(height: 6),
                            // Hiển thị trạng thái món ăn
                            Row(
                              children: [
                                Icon(
                                  item.isAvailable ? Icons.check_circle : Icons.cancel,
                                  size: 14,
                                  color: item.isAvailable ? Colors.green : Colors.red,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  item.isAvailable ? "Còn món" : "Hết món",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: item.isAvailable ? Colors.green : Colors.red,
                                  ),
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
            },
          );
        },
      ),
    );
  }
}