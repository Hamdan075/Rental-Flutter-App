import 'package:car_rent/domain/repositories/user_repository.dart';

class UpdateBookingStatus {
  final UserRepository repository;
  UpdateBookingStatus(this.repository);

  Future<void> call(String bookingId, String status) async {
    return await repository.updateBookingStatus(bookingId, status);
  }
}