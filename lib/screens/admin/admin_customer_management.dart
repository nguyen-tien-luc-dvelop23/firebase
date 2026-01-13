import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../repositories/customer_repository.dart';
import '../../models/customer.dart';
import 'package:intl/intl.dart';

class AdminCustomerManagement extends StatelessWidget {
  const AdminCustomerManagement({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<List<Customer>>(
        // Lấy tất cả khách hàng từ Firebase Firestore
        stream: CustomerRepository().getAllCustomers(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Lỗi: ${snapshot.error}"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final customers = snapshot.data ?? [];

          if (customers.isEmpty) {
            return const Center(child: Text("Chưa có khách hàng nào"));
          }

          return Column(
            children: [
              // Thống kê
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.deepPurple.shade50,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatCard(
                      "Tổng KH",
                      "${customers.length}",
                      Icons.people,
                      Colors.blue,
                    ),
                    _buildStatCard(
                      "Điểm tích lũy",
                      "${customers.fold<int>(0, (sum, c) => sum + c.loyaltyPoints)}",
                      Icons.stars,
                      Colors.amber,
                    ),
                    _buildStatCard(
                      "KH hoạt động",
                      "${customers.where((c) => c.isActive).length}",
                      Icons.check_circle,
                      Colors.green,
                    ),
                  ],
                ),
              ),

              // Danh sách khách hàng
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: customers.length,
                  itemBuilder: (context, index) {
                    final customer = customers[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.deepPurple.shade200,
                          child: Text(
                            customer.fullName.isNotEmpty ? customer.fullName[0].toUpperCase() : '?',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          customer.fullName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(customer.email),
                            Text(customer.phoneNumber),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.stars, size: 16, color: Colors.amber),
                                const SizedBox(width: 4),
                                Text(
                                  "${customer.loyaltyPoints} điểm",
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: PopupMenuButton(
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'view',
                              child: const Row(
                                children: [
                                  Icon(Icons.visibility, color: Colors.blue),
                                  SizedBox(width: 8),
                                  Text("Xem chi tiết"),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'points',
                              child: const Row(
                                children: [
                                  Icon(Icons.add, color: Colors.green),
                                  SizedBox(width: 8),
                                  Text("Thêm điểm"),
                                ],
                              ),
                            ),
                          ],
                          onSelected: (value) {
                            if (value == 'view') {
                              _showCustomerDetails(context, customer);
                            } else if (value == 'points') {
                              _showAddPointsDialog(context, customer);
                            }
                          },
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

  void _showCustomerDetails(BuildContext context, Customer customer) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(customer.fullName),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow("Email", customer.email),
              _buildDetailRow("Số điện thoại", customer.phoneNumber),
              _buildDetailRow("Địa chỉ", customer.address),
              _buildDetailRow("Điểm tích lũy", "${customer.loyaltyPoints}"),
              _buildDetailRow(
                "Ngày tạo",
                DateFormat('dd/MM/yyyy').format(customer.createdAt),
              ),
              if (customer.preferences.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    const Text("Sở thích:", style: TextStyle(fontWeight: FontWeight.bold)),
                    ...customer.preferences.map((p) => Text("• $p")),
                  ],
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Đóng"),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text("$label:", style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _showAddPointsDialog(BuildContext context, Customer customer) {
    final pointsController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Thêm điểm tích lũy"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Khách hàng: ${customer.fullName}"),
            const SizedBox(height: 16),
            TextField(
              controller: pointsController,
              decoration: const InputDecoration(
                labelText: "Số điểm",
                hintText: "Nhập số điểm muốn thêm",
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy"),
          ),
          TextButton(
            onPressed: () async {
              final points = int.tryParse(pointsController.text);
              if (points == null || points <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Vui lòng nhập số điểm hợp lệ")),
                );
                return;
              }

              try {
                await CustomerRepository().updateLoyaltyPoints(customer.customerId, points);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Đã thêm $points điểm cho khách hàng")),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Lỗi: $e")),
                  );
                }
              }
            },
            child: const Text("Thêm"),
          ),
        ],
      ),
    );
  }
}

