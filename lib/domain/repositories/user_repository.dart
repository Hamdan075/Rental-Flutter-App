import 'package:car_rent/data/models/booking.dart';
import 'package:car_rent/data/models/dealer.dart';

abstract class UserRepository {
  Future<void> saveUserRole({required String uid, required String name, required String role});
  Future<String> getUserRole(String uid);
  Future<void> saveDealerProfile(Dealer dealer);
  Future<List<Dealer>> getDealers();
  Future<void> createBooking(Booking booking);
  Future<List<Booking>> fetchDealerBookings(String dealerId);
  Future<Map<String, dynamic>> fetchCustomerDetails(String uid);
  Future<void> updateBookingStatus(String bookingId, String status);
  Future<Dealer> fetchDealerById(String dealerId);
}