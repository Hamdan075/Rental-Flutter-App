import 'package:flutter/material.dart';
import 'package:car_rent/data/models/car.dart';

class MoreCard extends StatelessWidget {
  final Car car;

  const MoreCard({super.key, required this.car});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: Color(0xff212829),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
                color: Colors.black54,
                blurRadius: 3,
                offset: Offset(0, 4)
            )
          ]
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                car.model,
                style: TextStyle(color: Colors.white,fontSize: 16,fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 5,),
              Row(
                children: [
                  Icon(Icons.directions_car, color: Colors.white,size: 16,),
                  SizedBox(width: 5,),
                  Text(
                    '> ${car.distance}km ',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 14
                    ),
                  ),
                  SizedBox(width: 10,),
                  Icon(Icons.oil_barrel, color: Colors.white,size: 16,),
                  SizedBox(width: 5,),
                  Text(
                    car.fuelCapacity.toString(),
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 14
                    ),
                  ),
                ],
              )
            ],
          ),
          Icon(Icons.arrow_forward_ios,color: Colors.white,size: 24,)
        ],
      ),
    );
  }
}