import 'package:flutter/material.dart';
import 'package:rent_car/data/car.dart';
import '../widgets/car_card.dart';

class CarListScreen extends StatelessWidget {
  final List<Car> cars = [
    Car(model: 'Fortuner GR', distance: 80, fuelCapacity: 80, pricePerHour: 50, imagePath: 'assets/car_image.png'),
    Car(model: 'Fiant Tipo', distance: 870, fuelCapacity: 50, pricePerHour: 45, imagePath: 'assets/car_image2.png'),
    Car(model: 'Land Cruiser', distance: 970, fuelCapacity: 110, pricePerHour: 70, imagePath: 'assets/car_image3.png'),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Choose Your Car')
          ],
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: ListView.builder(
        itemCount: cars.length,
        itemBuilder: (context, index) {
          return CarCard(car: cars[index]);
        }
      ),
    );
  }
}
