import 'package:car_rent/data/datasources/firebase_car_data_source.dart';
import 'package:car_rent/data/models/car.dart';
import 'package:car_rent/injection_container.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:car_rent/presentation/bloc/dealer_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddCarPage extends StatefulWidget {
  const AddCarPage({super.key});

  @override
  State<AddCarPage> createState() => _AddCarPageState();
}

class _AddCarPageState extends State<AddCarPage> {
  final _modelController = TextEditingController();
  final _distanceController = TextEditingController();
  final _fuelController = TextEditingController();
  final _priceController = TextEditingController();
  final _imagePathController = TextEditingController(); // Assuming path is entered manually for simplicity

// presentation/pages/add_car_page.dart (Modification)

  void _saveCar() async {
    final dealerId = FirebaseAuth.instance.currentUser!.uid;
    final car = Car(
      model: _modelController.text,
      distance: int.tryParse(_distanceController.text) ?? 0,
      fuelCapacity: int.tryParse(_fuelController.text) ?? 0,
      pricePerHour: int.tryParse(_priceController.text) ?? 0,
      imagePath: _imagePathController.text.isEmpty ? 'assets/car1.png' : _imagePathController.text,
      dealerId: dealerId,
    );
    context.read<DealerBloc>().add(AddCarEvent(car));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('List New Car')),
      body: BlocListener<DealerBloc, DealerState>( // NEW: Listen for success/error
        listener: (context, state) {
          if (state is DealerActionSuccess && state.message == "Car listed successfully!") {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
            Navigator.pop(context);
          } else if (state is DealerError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to add car: ${state.message}')));
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(controller: _modelController, decoration: const InputDecoration(labelText: 'Car Model')),
              TextField(controller: _distanceController, decoration: const InputDecoration(labelText: 'Distance (km)'), keyboardType: TextInputType.number),
              TextField(controller: _fuelController, decoration: const InputDecoration(labelText: 'Fuel Capacity (L)'), keyboardType: TextInputType.number),
              TextField(controller: _priceController, decoration: const InputDecoration(labelText: 'Price Per Hour (\$)'), keyboardType: TextInputType.number),
              TextField(controller: _imagePathController, decoration: const InputDecoration(labelText: 'Image Path (e.g., assets/car1.png)')),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveCar,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, padding: const EdgeInsets.symmetric(vertical: 15)),
                  child: BlocBuilder<DealerBloc, DealerState>( // Show loading state on button
                    builder: (context, state) {
                      // Note: This is an approximation. For true button loading, you need a dedicated state field in your Bloc.
                      if (state is DealerLoading) {
                        return const CircularProgressIndicator(color: Colors.white);
                      }
                      return const Text('List Car', style: TextStyle(color: Colors.white));
                    },
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}