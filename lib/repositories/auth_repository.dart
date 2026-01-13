import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Đăng ký tài khoản mới - Kết nối với Firebase Auth và Firestore
  Future<User?> signUp(String email, String password, String fullName, {String? phoneNumber, String? address}) async {
    try {
      // Bước 1: Tạo user trong Firebase Authentication
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      User? user = result.user;

      if (user != null) {
        print("✅ Tạo tài khoản Firebase Auth thành công: ${user.uid}");
        
        // Bước 2: Lưu thông tin bổ sung vào Firestore collection 'customers'
        await _db.collection('customers').doc(user.uid).set({
          'customerId': user.uid,
          'fullName': fullName.trim(),
          'email': email.trim(),
          'phoneNumber': phoneNumber?.trim() ?? '',
          'address': address?.trim() ?? '',
          'preferences': <String>[],
          'loyaltyPoints': 0,
          'isActive': true,
          'createdAt': FieldValue.serverTimestamp(),
        });
        
        print("✅ Đã lưu thông tin customer vào Firestore: ${user.uid}");
        return user;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      // Xử lý các lỗi cụ thể từ Firebase
      String errorMessage;
      switch (e.code) {
        case 'weak-password':
          errorMessage = "Mật khẩu quá yếu. Vui lòng dùng mật khẩu mạnh hơn";
          break;
        case 'email-already-in-use':
          errorMessage = "Email này đã được sử dụng. Vui lòng đăng nhập";
          break;
        case 'invalid-email':
          errorMessage = "Email không hợp lệ";
          break;
        case 'network-request-failed':
          errorMessage = "Lỗi kết nối mạng. Vui lòng kiểm tra internet";
          break;
        default:
          errorMessage = "Lỗi đăng ký: ${e.message ?? 'Vui lòng thử lại'}";
      }
      throw Exception(errorMessage);
    } catch (e) {
      print("❌ Lỗi đăng ký: $e");
      rethrow;
    }
  }

  // Lấy thông tin user hiện tại
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // Đăng nhập - Kết nối trực tiếp với Firebase Authentication
  Future<User?> signIn(String email, String password) async {
    try {
      // Kết nối với Firebase Auth để đăng nhập
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      
      if (result.user != null) {
        print("✅ Đăng nhập thành công: ${result.user!.email}");
        return result.user;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      // Xử lý các lỗi cụ thể từ Firebase
      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = "Không tìm thấy tài khoản với email này";
          break;
        case 'wrong-password':
          errorMessage = "Mật khẩu không đúng";
          break;
        case 'invalid-email':
          errorMessage = "Email không hợp lệ";
          break;
        case 'user-disabled':
          errorMessage = "Tài khoản đã bị vô hiệu hóa";
          break;
        case 'too-many-requests':
          errorMessage = "Quá nhiều lần thử. Vui lòng thử lại sau";
          break;
        case 'network-request-failed':
          errorMessage = "Lỗi kết nối mạng. Vui lòng kiểm tra internet";
          break;
        default:
          errorMessage = "Lỗi đăng nhập: ${e.message ?? 'Vui lòng thử lại'}";
      }
      throw Exception(errorMessage);
    } catch (e) {
      print("❌ Lỗi đăng nhập: $e");
      rethrow;
    }
  }

  // Đăng xuất
  Future<void> signOut() async => await _auth.signOut();
}