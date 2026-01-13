import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Tham chiếu đến collection customers
  CollectionReference get customersRef => _db.collection('customers');

  // Tham chiếu đến collection menu_items
  CollectionReference get menuRef => _db.collection('menu_items');

  // Tham chiếu đến collection reservations
  CollectionReference get reservationRef => _db.collection('reservations');
}
