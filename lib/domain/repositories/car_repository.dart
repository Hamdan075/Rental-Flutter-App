// car_repository.dart
import 'package:car_rent/data/models/car.dart';

abstract class CarRepository{
  Future<List<Car>> fetchCars();
  Future<List<Car>> fetchCarsByDealerId(String dealerId); // NEW
  Future<void> addCar(Car car); // NEW
}