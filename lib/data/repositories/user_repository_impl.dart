import 'package:car_rent/data/datasources/firebase_user_data_source.dart';
import 'package:car_rent/data/models/booking.dart';
import 'package:car_rent/data/models/dealer.dart';
import 'package:car_rent/domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final FirebaseUserDataSource dataSource;

  UserRepositoryImpl(this.dataSource);

  @override
  Future<void> saveUserRole({required String uid, required String name, required String role}) {
    return dataSource.saveUserRole(uid: uid, name: name, role: role);
  }

  @override
  Future<String> getUserRole(String uid) {
    return dataSource.getUserRole(uid);
  }

  @override
  Future<void> saveDealerProfile(Dealer dealer) {
    return dataSource.saveDealerProfile(dealer);
  }

  @override
  Future<List<Dealer>> getDealers() {
    return dataSource.getDealers();
  }

  @override
  Future<void> createBooking(Booking booking) {
    return dataSource.createBooking(booking);
  }

  @override
  Future<List<Booking>> fetchDealerBookings(String dealerId) {
    return dataSource.fetchDealerBookings(dealerId);
  }

  @override
  Future<Map<String, dynamic>> fetchCustomerDetails(String uid) {
    return dataSource.getCustomerDetails(uid);
  }

  @override
  Future<void> updateBookingStatus(String bookingId, String status) {
    return dataSource.updateBookingStatus(bookingId, status);
  }

  @override
  Future<Dealer> fetchDealerById(String dealerId) {
    return dataSource.getDealerById(dealerId);
  }
}