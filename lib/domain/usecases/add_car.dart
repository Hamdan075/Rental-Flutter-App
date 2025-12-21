// lib/domain/usecases/add_car.dart
import 'package:car_rent/data/models/car.dart';
import 'package:car_rent/domain/repositories/car_repository.dart';

class AddCar {
  final CarRepository repository;
  AddCar(this.repository);

  Future<void> call(Car car) async {
    await repository.addCar(car);
  }
}