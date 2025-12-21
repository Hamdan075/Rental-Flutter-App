// get_cars.dart (Renamed to GetCarsByDealerId for clarity)
import 'package:car_rent/data/models/car.dart';
import 'package:car_rent/domain/repositories/car_repository.dart';

// NEW USE CASE: Get all cars (original logic)
class GetCars {
  final CarRepository repository;
  GetCars(this.repository);

  Future<List<Car>> call() async{
    return await repository.fetchCars();
  }
}

// NEW USE CASE: Get cars for a specific dealer
class GetCarsByDealerId {
  final CarRepository repository;
  GetCarsByDealerId(this.repository);

  Future<List<Car>> call(String dealerId) async{
    return await repository.fetchCarsByDealerId(dealerId);
  }
}