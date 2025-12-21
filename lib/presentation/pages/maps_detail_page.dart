import 'package:car_rent/data/models/booking.dart';
import 'package:car_rent/data/models/car.dart';
import 'package:car_rent/presentation/bloc/dealer_bloc.dart'; // NEW IMPORT
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // NEW IMPORT (needed for context.read)

class MapsDetailPage extends StatelessWidget {
  final Car car;

  const MapsDetailPage({super.key, required this.car});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(onPressed: ()=>Navigator.pop(context), icon: Icon(Icons.arrow_back)),
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(51.0, -0.09),
              initialZoom: 13.0,
            ),
            children: [
              TileLayer(
                urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                subdomains: const ['a', 'b', 'c'],
              ),
            ],
          ),
          Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              // FIX 1: Pass the BuildContext
              child: carDetailsCard(car: car, context: context)
          ),

        ],
      ),
    );
  }
}

// FIX 2: Accept BuildContext as a required parameter
Widget carDetailsCard({required Car car, required BuildContext context}){
  return SizedBox(
    height: 350,
    child: Stack(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 20,vertical: 10),
          width: double.infinity,
          decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30)
              ),
              boxShadow: [
                BoxShadow(
                    color: Colors.black38,
                    spreadRadius: 0,
                    blurRadius: 10
                )
              ]
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20,),
              Text('${car.model}',style: TextStyle(fontSize: 24,fontWeight: FontWeight.bold,color: Colors.white),),
              SizedBox(height: 10,),
              Row(
                children: [
                  Icon(Icons.directions_car, color: Colors.white,size: 16,),
                  SizedBox(width: 5,),
                  Text('> ${car.distance} km',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 14
                    ),
                  ),
                  SizedBox(width: 10,),
                  Icon(Icons.battery_full,color: Colors.white,size: 14,),
                  SizedBox(width: 5,),
                  Text('${car.fuelCapacity.toString()}',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 14
                    ),
                  ),
                ],
              )
            ],
          ),
        ),

        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Features',style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold
                ),),
                featureIcons(),
                SizedBox(height: 20,),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('\$${car.pricePerHour}/day',style: TextStyle(fontSize: 22,fontWeight: FontWeight.bold),),
                    ElevatedButton(onPressed: () async {
                      final currentUser = FirebaseAuth.instance.currentUser;
                      if (currentUser == null) {
                        ScaffoldMessenger.of(context).showSnackBar( // Context is now available
                            const SnackBar(content: Text('Please log in to book a car.')));
                        return;
                      }

                      final booking = Booking(
                        bookingId: '',
                        carId: car.model,
                        customerId: currentUser.uid,
                        dealerId: car.dealerId,
                        bookingDate: DateTime.now(),
                        status: 'pending',
                      );

                      // FIX 3: Use the Bloc to dispatch the booking event
                      context.read<DealerBloc>().add(CreateBookingEvent(booking));

                      // Provide immediate feedback to the user
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Booking request sent! Dealer will contact you soon.')));

                    },
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
                        child: const Text('Book Now',style: TextStyle(color: Colors.white),))
                  ],
                )
              ],
            ),
          ),
        ),

        Positioned(
            top: 50,
            right: 20,
            child: Image.asset('${car.imagePath}',height: 120))
      ],
    ),
  );
}

// featureIcons and featureIcon functions remain unchanged
Widget featureIcons(){
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      featureIcon(Icons.local_gas_station, 'Diesel', 'common Rail'),
      SizedBox(width: 10,),
      featureIcon(Icons.speed, 'Acceleration', '0-100km/s'),
      SizedBox(width: 10,),
      featureIcon(Icons.ac_unit, 'Cold', 'Temp Control'),
    ],
  );
}

Widget featureIcon(IconData icon, String title, String subtitle){
  return Container(
    width: 100,
    height: 100,
    padding: EdgeInsets.all(5),
    decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey,width: 1)
    ),
    child: Column(
      children: [
        Icon(icon, size: 28,),
        Text(title),
        Text(subtitle,style: TextStyle(
            color: Colors.grey,
            fontSize: 10
        ),),
      ],
    ),
  );
}