import 'package:car_rent/data/models/dealer.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:car_rent/data/models/booking.dart';

class FirebaseUserDataSource {
  final FirebaseFirestore firestore;
  FirebaseUserDataSource({required this.firestore});

  Future<void> saveUserRole({required String uid, required String name, required String role}) async {
    await firestore.collection('users').doc(uid).set({
      'uid': uid,
      'name': name,
      'role': role,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<String> getUserRole(String uid) async {
    final doc = await firestore.collection('users').doc(uid).get();
    return doc.data()?['role'] ?? 'customer'; // Default to customer
  }

  Future<void> saveDealerProfile(Dealer dealer) async {
    await firestore.collection('dealers').doc(dealer.id).set(dealer.toMap());
  }

  Future<List<Dealer>> getDealers() async {
    final snapshot = await firestore.collection('dealers').get();
    return snapshot.docs.map((doc) => Dealer.fromMap(doc.data())).toList();
  }

  Future<void> createBooking(Booking booking) async {
    await firestore.collection('bookings').add(booking.toMap());
  }

  Future<List<Booking>> fetchDealerBookings(String dealerId) async {
    final snapshot = await firestore.collection('bookings').where('dealerId', isEqualTo: dealerId).get();
    return snapshot.docs.map((doc) => Booking.fromMap(doc.data(), doc.id)).toList();
  }

  Future<Map<String, dynamic>> getCustomerDetails(String uid) async {
    final doc = await firestore.collection('users').doc(uid).get();
    return doc.data() ?? {'name': 'Unknown User', 'uid': uid};
  }

  Future<void> updateBookingStatus(String bookingId, String status) async {
    await firestore.collection('bookings').doc(bookingId).update(
        {'status': status});
  }

  Future<Dealer> getDealerById(String dealerId) async {
    final doc = await firestore.collection('dealers').doc(dealerId).get();
    if (doc.exists) {
      return Dealer.fromMap(doc.data()!);
    }
    throw Exception('Dealer not found');
  }
}