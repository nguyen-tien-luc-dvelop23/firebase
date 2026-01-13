import 'package:flutter/material.dart';
import 'admin_menu_management.dart';
import 'admin_reservation_management.dart';
import 'admin_customer_management.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Trang Quản Trị - Admin"),
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.restaurant_menu), text: "Quản Lý Menu"),
              Tab(icon: Icon(Icons.event_seat), text: "Đặt Bàn"),
              Tab(icon: Icon(Icons.people), text: "Khách Hàng"),
            ],
            indicatorColor: Colors.white,
          ),
        ),
        body: const TabBarView(
          children: [
            AdminMenuManagement(),
            AdminReservationManagement(),
            AdminCustomerManagement(),
          ],
        ),
      ),
    );
  }
}

