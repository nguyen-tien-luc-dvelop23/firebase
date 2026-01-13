import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/database_service.dart';

class ReservationRepository {
  final CollectionReference _reservationRef = DatabaseService().reservationRef;

  // Hàm tạo đơn đặt bàn mới (Phần 4.4)
  Future<void> createReservation(String customerId, DateTime date, int numberOfGuests, String specialRequest) async {
    final docRef = _reservationRef.doc();
    await docRef.set({
      'reservationId': docRef.id,
      'customerId': customerId,
      'reservationDate': Timestamp.fromDate(date),
      'numberOfGuests': numberOfGuests,
      'specialRequest': specialRequest,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ĐÂY LÀ HÀM MỚI CHO PHẦN 4.5
  Stream<List<Map<String, dynamic>>> getAllReservations() {
    return _reservationRef
        .orderBy('createdAt', descending: true) // Hiện đơn mới nhất lên đầu
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['reservationId'] = doc.id; // Đảm bảo có ID
        return data;
      }).toList();
    });
  }

  // Lấy danh sách đặt bàn theo customerId
  Stream<List<Map<String, dynamic>>> getReservationsByCustomerId(String customerId) {
    return _reservationRef
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['reservationId'] = doc.id;
        return data;
      }).toList();
    });
  }

  // Cập nhật trạng thái đặt bàn
  Future<void> updateReservationStatus(String reservationId, String status) async {
    await _reservationRef.doc(reservationId).update({'status': status});
  }
}