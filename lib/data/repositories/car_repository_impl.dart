// car_repository_impl.dart
import 'package:car_rent/data/datasources/firebase_car_data_source.dart';
import 'package:car_rent/data/models/car.dart';
import 'package:car_rent/domain/repositories/car_repository.dart';

class CarRepositoryImpl implements CarRepository{
  final FirebaseCarDataSource dataSource;

  CarRepositoryImpl(this.dataSource);

  @override
  Future<List<Car>> fetchCars() {
    return dataSource.getCars();
  }

  @override // NEW
  Future<List<Car>> fetchCarsByDealerId(String dealerId) {
    return dataSource.getCarsByDealerId(dealerId);
  }

  @override
  Future<void> addCar(Car car) {
     return dataSource.addCar(car);
  }
}