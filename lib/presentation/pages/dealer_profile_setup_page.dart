import 'package:car_rent/data/models/dealer.dart';
import 'package:car_rent/presentation/bloc/dealer_bloc.dart';
import 'package:car_rent/presentation/pages/dealer_dashboard_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class DealerProfileSetupPage extends StatefulWidget {
  const DealerProfileSetupPage({super.key});

  @override
  State<DealerProfileSetupPage> createState() => _DealerProfileSetupPageState();
}

class _DealerProfileSetupPageState extends State<DealerProfileSetupPage> {
  final _shopNameController = TextEditingController();
  final _addressController = TextEditingController();
  final MapController mapController = MapController();
  LatLng shopLocation = LatLng(51.0, -0.09); // Default to a location

  void _saveProfile() {
    final user = FirebaseAuth.instance.currentUser!;
    final dealer = Dealer(
      id: user.uid,
      name: user.displayName ?? 'Dealer',
      shopName: _shopNameController.text.trim(),
      shopAddress: _addressController.text.trim(),
      latitude: shopLocation.latitude,
      longitude: shopLocation.longitude,
      profileImagePath: 'assets/user.jpg',
    );

    context.read<DealerBloc>().add(CreateDealerProfile(dealer));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Setup Dealer Profile')),
      body: BlocListener<DealerBloc, DealerState>(
        listener: (context, state) {
          if (state is DealerActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DealerDashboardPage()));
          } else if (state is DealerError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save profile: ${state.message}')));
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(controller: _shopNameController, decoration: const InputDecoration(labelText: 'Shop Name')),
              const SizedBox(height: 10),
              TextField(controller: _addressController, decoration: const InputDecoration(labelText: 'Shop Address')),
              const SizedBox(height: 20),
              const Text('Set Shop Location (Tap on Map):', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Container(
                height: 300,
                decoration: BoxDecoration(border: Border.all(color: Colors.grey)),
                child: FlutterMap(
                  mapController: mapController,
                  options: MapOptions(
                    initialCenter: shopLocation,
                    initialZoom: 13.0,
                    onTap: (tapPos, latlng) {
                      setState(() {
                        shopLocation = latlng;
                      });
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                      subdomains: const ['a', 'b', 'c'],
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: shopLocation,
                          width: 80,
                          height: 80,
                          child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveProfile,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, padding: const EdgeInsets.symmetric(vertical: 15)),
                  child: const Text('Save Profile and Continue', style: TextStyle(color: Colors.white)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}