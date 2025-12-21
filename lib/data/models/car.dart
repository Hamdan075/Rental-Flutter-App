// car.dart
class Car{
  final String model;
  final int distance;
  final int fuelCapacity;
  final int pricePerHour;
  final String imagePath;
  final String dealerId; // NEW FIELD: Link to the dealer

  Car({
    required this.model,
    required this.distance,
    required this.fuelCapacity,
    required this.pricePerHour,
    required this.imagePath,
    required this.dealerId, // NEW
  });

  factory Car.fromMap(Map<String, dynamic> map) {
    return Car(
      model: map['model'] as String? ?? '',
      distance: (map['distance'] as num? ?? 0).toInt(),
      fuelCapacity: (map['fuelCapacity'] as num? ?? 0).toInt(),
      pricePerHour: (map['pricePerHour'] as num? ?? 0).toInt(),
      imagePath: map['imagePath'] as String? ?? '',
      dealerId: map['dealerId'] as String? ?? '', // NEW
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'model': model,
      'distance': distance,
      'fuelCapacity': fuelCapacity,
      'pricePerHour': pricePerHour,
      'imagePath': imagePath,
      'dealerId': dealerId,
    };
  }
}