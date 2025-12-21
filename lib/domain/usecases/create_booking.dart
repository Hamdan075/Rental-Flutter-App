import 'package:car_rent/data/models/booking.dart';
import 'package:car_rent/domain/repositories/user_repository.dart';

class CreateBooking {
  final UserRepository repository;
  CreateBooking(this.repository);

  Future<void> call(Booking booking) async {
    return await repository.createBooking(booking);
  }
}