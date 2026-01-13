import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../repositories/reservation_repository.dart';
import '../../services/data_seeder.dart';

class AdminReservationManagement extends StatefulWidget {
  const AdminReservationManagement({super.key});

  @override
  State<AdminReservationManagement> createState() => _AdminReservationManagementState();
}

class _AdminReservationManagementState extends State<AdminReservationManagement> {
  bool _isSeeding = false;

  Future<void> _seedReservationData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Tạo Dữ Liệu Đặt Bàn Mẫu"),
        content: const Text(
          "Bạn có muốn tạo các đơn đặt bàn mẫu vào Firebase?\n\n"
          "Lưu ý: Cần có ít nhất 1 khách hàng đã đăng ký.",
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
      await seeder.seedReservationData();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "✅ Đã tạo đơn đặt bàn mẫu thành công!",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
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
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: ReservationRepository().getAllReservations(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Lỗi: ${snapshot.error}"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final reservations = snapshot.data ?? [];

          if (reservations.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Chưa có đơn đặt bàn nào"),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _isSeeding ? null : _seedReservationData,
                    icon: _isSeeding
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome),
                    label: Text(_isSeeding ? "Đang tạo..." : "Tạo dữ liệu mẫu"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: reservations.length,
            itemBuilder: (context, index) {
              final reservation = reservations[index];
              final date = (reservation['reservationDate'] as Timestamp?)?.toDate();
              final status = reservation['status'] ?? 'pending';
              final numberOfGuests = reservation['numberOfGuests'] ?? 0;
              final specialRequest = reservation['specialRequest'] ?? '';

              Color statusColor;
              IconData statusIcon;
              switch (status) {
                case 'confirmed':
                  statusColor = Colors.green;
                  statusIcon = Icons.check_circle;
                  break;
                case 'cancelled':
                  statusColor = Colors.red;
                  statusIcon = Icons.cancel;
                  break;
                default:
                  statusColor = Colors.orange;
                  statusIcon = Icons.pending;
              }

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: statusColor.withOpacity(0.2),
                    child: Icon(statusIcon, color: statusColor),
                  ),
                  title: Text(
                    "Ngày: ${date != null ? DateFormat('dd/MM/yyyy HH:mm').format(date) : 'N/A'}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Số khách: $numberOfGuests"),
                      if (specialRequest.isNotEmpty)
                        Text("Yêu cầu: $specialRequest", style: const TextStyle(fontSize: 12)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          status.toUpperCase(),
                          style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      if (status != 'confirmed')
                        const PopupMenuItem(
                          value: 'confirm',
                          child: Row(
                            children: [
                              Icon(Icons.check, color: Colors.green),
                              SizedBox(width: 8),
                              Text("Xác nhận"),
                            ],
                          ),
                        ),
                      if (status != 'cancelled')
                        const PopupMenuItem(
                          value: 'cancel',
                          child: Row(
                            children: [
                              Icon(Icons.cancel, color: Colors.red),
                              SizedBox(width: 8),
                              Text("Hủy"),
                            ],
                          ),
                        ),
                    ],
                    onSelected: (value) => _updateStatus(context, reservation['reservationId'], value.toString()),
                  ),
                  onTap: () => _showReservationDetails(context, reservation),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _updateStatus(BuildContext context, String reservationId, String status) async {
    try {
      await ReservationRepository().updateReservationStatus(reservationId, status);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Đã cập nhật trạng thái")),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi: $e")),
        );
      }
    }
  }

  void _showReservationDetails(BuildContext context, Map<String, dynamic> reservation) {
    final date = (reservation['reservationDate'] as Timestamp?)?.toDate();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Chi tiết đặt bàn"),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("ID: ${reservation['reservationId'] ?? 'N/A'}"),
              const SizedBox(height: 8),
              Text("Ngày đặt: ${date != null ? DateFormat('dd/MM/yyyy HH:mm').format(date) : 'N/A'}"),
              const SizedBox(height: 8),
              Text("Số khách: ${reservation['numberOfGuests'] ?? 0}"),
              const SizedBox(height: 8),
              Text("Trạng thái: ${reservation['status'] ?? 'pending'}"),
              if (reservation['specialRequest'] != null && reservation['specialRequest'].toString().isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    const Text("Yêu cầu đặc biệt:", style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(reservation['specialRequest'].toString()),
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
}

