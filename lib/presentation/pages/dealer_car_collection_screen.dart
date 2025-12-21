import 'package:car_rent/data/models/dealer.dart';
import 'package:car_rent/presentation/bloc/dealer_bloc.dart';
import 'package:car_rent/presentation/widgets/car_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DealerCarCollectionScreen extends StatelessWidget {
  final Dealer dealer;
  const DealerCarCollectionScreen({super.key, required this.dealer});

  @override
  Widget build(BuildContext context) {
    // Load cars for this specific dealer
    context.read<DealerBloc>().add(LoadCarsByDealer(dealer.id));

    return Scaffold(
      appBar: AppBar(
        title: Text('${dealer.shopName}\'s Collection'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: BlocBuilder<DealerBloc, DealerState>(
          builder: (context, state){
            if(state is DealerLoading){
              return const Center(child: CircularProgressIndicator());
            }
            else if(state is DealerCarsLoaded){
              if(state.cars.isEmpty){
                return const Center(child: Text('No cars listed by this dealer yet.'));
              }
              return ListView.builder(
                itemCount: state.cars.length,
                itemBuilder: (context, index) {
                  return CarCard(car: state.cars[index]);
                },
              );
            }
            else if(state is DealerError){
              return Center(child: Text('Error: ${state.message}'));
            }
            return const Center(child: Text('Pull to refresh'));
          }
      ),
    );
  }
}