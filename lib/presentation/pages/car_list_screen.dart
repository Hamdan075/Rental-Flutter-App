import 'package:car_rent/presentation/bloc/car_bloc.dart';
import 'package:car_rent/presentation/bloc/car_state.dart';
import 'package:flutter/material.dart';
import 'package:car_rent/data/models/car.dart';
import 'package:car_rent/presentation/widgets/car_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CarListScreen extends StatelessWidget {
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
      body: BlocBuilder<CarBloc, CarState>(
          builder: (context, state){
            if(state is CarLoading){
              return Center(child: CircularProgressIndicator(),);
            }
            else if(state is CarLoaded){
              return ListView.builder(
              itemCount: state.cars.length,
              itemBuilder: (context, index) {
              return CarCard(car: state.cars[index]);
              },
            );
            }
            else if(state is CarError){
              return Center(child: Text('error : ${state.message}' ),);
            }
            return Container();
          }
      ),
    );
  }
}