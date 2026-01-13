import 'package:flutter/material.dart';
import '../../repositories/menu_repository.dart';
import '../../models/menu_item.dart';
import '../../services/data_seeder.dart';
import 'admin_add_edit_menu_item.dart';

class AdminMenuManagement extends StatefulWidget {
  const AdminMenuManagement({super.key});

  @override
  State<AdminMenuManagement> createState() => _AdminMenuManagementState();
}

class _AdminMenuManagementState extends State<AdminMenuManagement> {
  bool _isSeeding = false;

  Future<void> _seedData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Tạo Dữ Liệu Mẫu"),
        content: const Text(
          "Bạn có muốn tạo 20 món ăn mẫu với hình ảnh thật vào Firebase?\n\n"
          "Lưu ý: Nếu đã có dữ liệu, sẽ bị ghi đè.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Hủy"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Tạo", style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isSeeding = true);

    try {
      final seeder = DataSeeder();
      await seeder.seedMenuData();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "✅ Đã tạo 20 món ăn mẫu thành công vào Firebase!",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "❌ Lỗi: $e",
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSeeding = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<List<MenuItem>>(
        // Lấy dữ liệu menu từ Firebase Firestore real-time
        stream: MenuRepository().getAllMenuItems(), // Kết nối với Firebase
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Lỗi: ${snapshot.error}"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final menuItems = snapshot.data ?? [];
          
          return Column(
            children: [
              // Thống kê nhanh
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.deepPurple.shade50,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatCard(
                      "Tổng món",
                      "${menuItems.length}",
                      Icons.restaurant,
                      Colors.blue,
                    ),
                    _buildStatCard(
                      "Còn món",
                      "${menuItems.where((item) => item.isAvailable).length}",
                      Icons.check_circle,
                      Colors.green,
                    ),
                    _buildStatCard(
                      "Hết món",
                      "${menuItems.where((item) => !item.isAvailable).length}",
                      Icons.cancel,
                      Colors.red,
                    ),
                  ],
                ),
              ),
              
              // Danh sách món ăn
              Expanded(
                child: menuItems.isEmpty
                    ? const Center(child: Text("Chưa có món ăn nào"))
                    : ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: menuItems.length,
                        itemBuilder: (context, index) {
                          final item = menuItems[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundImage: NetworkImage(item.imageUrl),
                                onBackgroundImageError: (_, __) {},
                                child: item.imageUrl.isEmpty
                                    ? const Icon(Icons.fastfood)
                                    : null,
                              ),
                              title: Text(
                                item.name,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("${item.price.toInt()} VNĐ - ${item.category}"),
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
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.blue),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => AdminAddEditMenuItem(item: item),
                                        ),
                                      );
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _showDeleteDialog(context, item),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Nút tạo dữ liệu mẫu
          FloatingActionButton(
            heroTag: "seed_data",
            onPressed: _isSeeding ? null : _seedData,
            backgroundColor: Colors.green,
            child: _isSeeding
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.auto_awesome, color: Colors.white),
            tooltip: "Tạo dữ liệu mẫu",
          ),
          const SizedBox(height: 10),
          // Nút thêm món mới
          FloatingActionButton(
            heroTag: "add_item",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminAddEditMenuItem(),
                ),
              );
            },
            backgroundColor: Colors.deepPurple,
            child: const Icon(Icons.add, color: Colors.white),
            tooltip: "Thêm món mới",
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 30),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
        ),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  void _showDeleteDialog(BuildContext context, MenuItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Xác nhận xóa"),
        content: Text("Bạn có chắc muốn xóa món '${item.name}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy"),
          ),
          TextButton(
            onPressed: () async {
              try {
                await MenuRepository().deleteMenuItem(item.itemId);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Đã xóa món ăn thành công")),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Lỗi: $e")),
                  );
                }
              }
            },
            child: const Text("Xóa", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

