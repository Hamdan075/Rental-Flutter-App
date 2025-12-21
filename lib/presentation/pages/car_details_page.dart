import 'package:car_rent/presentation/pages/maps_detail_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // Required for Bloc communication
import 'package:car_rent/presentation/widgets/more_card.dart';
import 'package:car_rent/data/models/car.dart';
import 'package:car_rent/data/models/dealer.dart';
import 'package:car_rent/presentation/widgets/car_card.dart';
import 'package:car_rent/presentation/pages/login_page.dart';
import 'package:car_rent/domain/usecases/get_dealer_by_id.dart'; // To fetch dealer name
import 'package:car_rent/presentation/bloc/dealer_bloc.dart'; // To fetch more cars
import 'package:car_rent/injection_container.dart'; // To access GetIt

class CarDetailsPage extends StatefulWidget {
  final Car car;
  const CarDetailsPage({super.key, required this.car});

  @override
  State<CarDetailsPage> createState() => _CarDetailsPageState();
}

class _CarDetailsPageState extends State<CarDetailsPage> with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double>? _animation;
  static const Color primaryDark = Color(0xff2C2B34);
  static const Color cardDark = Color(0xff3A3942);

  // Initialize Future to fetch Dealer data
  late Future<Dealer> _dealerFuture;

  @override
  void initState() {
    // Dispatch event to get related cars from the dealer
    context.read<DealerBloc>().add(LoadCarsByDealer(widget.car.dealerId));

    // Fetch dealer data for the profile card
    _dealerFuture = getIt<GetDealerById>().call(widget.car.dealerId);

    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 3),
    );
    _animation = Tween<double>(begin: 1.0, end: 1.5).animate(_controller!)
      ..addListener((){setState(() {});});

    _controller!.forward();
    super.initState();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryDark,
      appBar: AppBar(
        backgroundColor: primaryDark,
        elevation: 0,
        foregroundColor: Colors.white,
        title: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.info_outline, size: 20),
            SizedBox(width: 8),
            Text('Car Information', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            CarCard(
              car: widget.car, // Use widget.car directly
            ),
            const SizedBox(height: 20),

            // --- Dealer & Map Section ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  // Dealer/Owner Profile Card (Uses FutureBuilder to show real data)
                  Expanded(
                    child: FutureBuilder<Dealer>(
                        future: _dealerFuture,
                        builder: (context, snapshot) {
                          final dealerName = snapshot.data?.shopName ?? (snapshot.connectionState == ConnectionState.done ? 'Dealer Shop' : 'Loading...');
                          final profileImagePath = snapshot.data?.profileImagePath ?? 'assets/user.jpg';

                          return Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                                color: cardDark,
                                borderRadius: BorderRadius.circular(15),
                                boxShadow:[
                                  BoxShadow(
                                      color: Colors.black.withOpacity(0.5),
                                      blurRadius: 15,
                                      spreadRadius: 0
                                  )
                                ]
                            ),
                            child: Column(
                              children: [
                                CircleAvatar(
                                  radius: 40,
                                  // Check if path is a network URL or an asset
                                  backgroundImage: profileImagePath.startsWith('http')
                                      ? NetworkImage(profileImagePath) as ImageProvider
                                      : AssetImage(profileImagePath),
                                  backgroundColor: Colors.white12,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                    dealerName,
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)
                                ),
                                Text(snapshot.data?.shopAddress ?? 'N/A', style: TextStyle(color: Colors.grey[400], fontSize: 14)),
                              ],
                            ),
                          );
                        }
                    ),
                  ),
                  const SizedBox(width: 20),

                  // Interactive Map Preview Card
                  Expanded(
                    child: GestureDetector(
                      onTap: (){
                        Navigator.push(context, MaterialPageRoute(builder: (context) => MapsDetailPage(car: widget.car,)));
                      },
                      child: Container(
                        height: 170,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withOpacity(0.5),
                                  blurRadius: 15,
                                  spreadRadius: 0
                              )
                            ]
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Transform.scale(
                            scale: _animation!.value,
                            alignment: Alignment.center,
                            child: Image.asset('assets/maps.png',fit: BoxFit.cover,),
                          ),
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 30),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "More Cars by This Dealer",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // --- MORE CARS SECTION (Uses BlocBuilder for actual data) ---
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                  BlocBuilder<DealerBloc, DealerState>(
                    buildWhen: (previous, current) => current is DealerCarsLoaded || current is DealerLoading,
                    builder: (context, state) {
                      if (state is DealerLoading) {
                        // Show loading indicator only for the "More Cars" section
                        return const Center(child: CircularProgressIndicator(color: Colors.white54));
                      } else if (state is DealerCarsLoaded) {
                        // Filter out the current car being viewed to avoid redundancy
                        final relatedCars = state.cars.where((c) => c.model != widget.car.model).toList();

                        if (relatedCars.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text('No other cars listed by this dealer.', style: TextStyle(color: Colors.grey[400])),
                          );
                        }

                        // Build list of MoreCards from fetched data
                        return Column(
                          children: relatedCars.map((car) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: MoreCard(car: car),
                          )).toList(),
                        );
                      }
                      return Container(); // Default empty state
                    },
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}