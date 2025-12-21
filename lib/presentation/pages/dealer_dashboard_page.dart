import 'package:car_rent/data/models/booking.dart';
import 'package:car_rent/presentation/bloc/dealer_bloc.dart';
import 'package:car_rent/presentation/pages/add_car_page.dart';
import 'package:car_rent/presentation/pages/login_page.dart';
import 'package:car_rent/presentation/pages/dealer_profile_setup_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:car_rent/domain/repositories/user_repository.dart';
import 'package:car_rent/injection_container.dart';

class DealerDashboardPage extends StatelessWidget {
  const DealerDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Safely get dealerId
    final dealerId = FirebaseAuth.instance.currentUser?.uid;

    if (dealerId != null) {
      // Only dispatch the load event if the user is authenticated
      context.read<DealerBloc>().add(LoadDealerBookingsEvent(dealerId));
    }

    return Scaffold(
      backgroundColor: const Color(0xff2C2B34),
      appBar: AppBar(
        title: const Text('Dealer Dashboard', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xff2C2B34),
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      drawer: DealerDrawer(),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Add Car Button ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AddCarPage()));
                },
                icon: const Icon(Icons.add_circle, color: Colors.white),
                label: const Text('Add New Car', style: TextStyle(color: Colors.white, fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 30),

            // --- Booking List Title ---
            const Text(
              'New Booking Requests',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 10),

            // --- Booking List ---
            Expanded(
              child: BlocBuilder<DealerBloc, DealerState>(
                builder: (context, state) {
                  if (dealerId == null) {
                    return const Center(child: Text('Error: Dealer not logged in.', style: TextStyle(color: Colors.red)));
                  }
                  if (state is DealerLoading) {
                    return const Center(child: CircularProgressIndicator(color: Colors.white));
                  } else if (state is DealerBookingsLoaded) {
                    if (state.bookings.isEmpty) {
                      return const Center(
                        child: Text('No new bookings yet.', style: TextStyle(color: Colors.grey)),
                      );
                    }
                    return ListView.builder(
                      itemCount: state.bookings.length,
                      itemBuilder: (context, index) {
                        final booking = state.bookings[index] as Booking;
                        // Pass the confirmed non-null dealerId
                        return BookingCard(booking: booking, dealerId: dealerId);
                      },
                    );
                  } else if (state is DealerError) {
                    return Center(child: Text('Error loading bookings: ${state.message}', style: const TextStyle(color: Colors.red)));
                  }
                  return Container();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Dealer Drawer Widget ---
class DealerDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final userName = user?.displayName ?? 'Car Dealer';
    final userEmail = user?.email ?? 'N/A';

    const profileImage = AssetImage('assets/user.jpg');

    return Drawer(
      backgroundColor: const Color(0xff3A3942),
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Color(0xff2C2B34),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundImage: profileImage,
                  backgroundColor: Colors.white12,
                ),
                const SizedBox(height: 8),
                Text(userName, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                Text(userEmail, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
              ],
            ),
          ),

          ListTile(
            leading: const Icon(Icons.settings, color: Colors.white70),
            title: const Text('Profile & Shop Settings', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const DealerProfileSetupPage()));
            },
          ),

          const Divider(color: Colors.white12),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text('Logout', style: TextStyle(color: Colors.redAccent)),
            onTap: () async {
              Navigator.pop(context);
              await FirebaseAuth.instance.signOut();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginPage()),
                    (Route<dynamic> route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}


// --- Corrected BookingCard Widget ---
class BookingCard extends StatelessWidget {
  final Booking booking;
  final String dealerId;

  // FIX: Pass key to super constructor
  const BookingCard({super.key, required this.booking, required this.dealerId});

  Future<String> _fetchCustomerName() async {
    // Accessing the UserRepository from GetIt
    final details = await getIt<UserRepository>().fetchCustomerDetails(booking.customerId);
    return details['name'] ?? 'Unknown User';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xff3A3942),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: FutureBuilder<String>(
        future: _fetchCustomerName(),
        builder: (context, snapshot) {
          final customerName = snapshot.data ?? 'Loading...';
          return ListTile(
            title: Text(
              'Car: ${booking.carId}',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Customer: $customerName', style: const TextStyle(color: Colors.grey)),
                Text('Status: ${booking.status.toUpperCase()}',
                    style: TextStyle(color: booking.status == 'pending' ? Colors.orange : Colors.green)),
              ],
            ),
            trailing: booking.status == 'pending'
                ? IconButton(
              icon: const Icon(Icons.check_circle, color: Colors.green),
              onPressed: () {
                // Dispatch the event with the required three arguments
                context.read<DealerBloc>().add(
                    UpdateBookingStatusEvent(booking.bookingId, 'confirmed', dealerId)
                );

                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Booking confirmed!')));
              },
            )
                : const Icon(Icons.done_all, color: Colors.green),
          );
        },
      ),
    );
  }
}