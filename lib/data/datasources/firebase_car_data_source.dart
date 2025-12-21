// firebase_car_data_source.dart
import 'package:car_rent/data/models/car.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseCarDataSource{
  final FirebaseFirestore firestore;
  FirebaseCarDataSource({required this.firestore});

  // Existing method: Get all cars
  Future<List<Car>> getCars() async{
    var snapshot = await firestore.collection('cars').get();
    return snapshot.docs.map((doc) => Car.fromMap({...doc.data(), 'carId': doc.id})).toList();
  }

  // NEW method: Get cars by specific dealer
  Future<List<Car>> getCarsByDealerId(String dealerId) async{
    var snapshot = await firestore.collection('cars').where('dealerId', isEqualTo: dealerId).get();
    return snapshot.docs.map((doc) => Car.fromMap({...doc.data(), 'carId': doc.id})).toList();
  }

  Future<void> addCar(Car car) async {
    await firestore.collection('cars').add(car.toMap());
  }
}