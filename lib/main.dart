import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/menu_screen.dart';
import 'screens/auth/login_screen.dart';

void main() async {
  // Đảm bảo Flutter framework đã sẵn sàng
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Khởi tạo Firebase với thông số cấu hình đầy đủ
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyCoI3R_A0pIgiprZpSVA6uchidFEHO2dy0",
        appId: "1:575575627122:web:5c8158c751d8f9a593f9eb",
        messagingSenderId: "575575627122",
        projectId: "fir-1-d853d",
        storageBucket: "fir-1-d853d.firebasestorage.app",
        authDomain: "fir-1-d853d.firebaseapp.com",
      ),
    );
    print("✅ Firebase đã được khởi tạo thành công!");
  } catch (e) {
    print("❌ Lỗi khởi tạo Firebase: $e");
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Restaurant App - 1771020440', // Mã SV của bạn
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      // SỬ DỤNG STREAMBUILDER ĐỂ KIỂM TRA TRẠNG THÁI ĐĂNG NHẬP
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // 1. Nếu đang kiểm tra (ví dụ mạng chậm)
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          
          // 2. Nếu đã đăng nhập thành công (có dữ liệu User)
          if (snapshot.hasData) {
            return const MenuScreen();
          }
          
          // 3. Nếu chưa đăng nhập hoặc đã đăng xuất
          return const LoginScreen();
        },
      ),
    );
  }
}