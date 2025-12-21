import 'package:car_rent/data/datasources/firebase_user_data_source.dart';
import 'package:car_rent/injection_container.dart';
import 'package:car_rent/presentation/pages/dealer_dashboard_page.dart';
import 'package:car_rent/presentation/pages/dealer_profile_setup_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'dealer_list_screen.dart'; // The new home page for customers

class RoleSelectionPage extends StatelessWidget {
  final User user;
  const RoleSelectionPage({super.key, required this.user});

  Future<void> saveRoleAndNavigate(BuildContext context, String role, String name) async {
    final userDataSource = getIt<FirebaseUserDataSource>();
    await userDataSource.saveUserRole(uid: user.uid, name: name, role: role);

    Widget destinationPage;
    if (role == 'dealer') {
      // Dealers must complete their profile before starting
      destinationPage = DealerProfileSetupPage();
    } else {
      destinationPage = DealerListScreen();
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => destinationPage),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = user.displayName ?? 'New User';
    return Scaffold(
      backgroundColor: const Color(0xff2C2B34),
      appBar: AppBar(title: const Text('Select Your Role')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Welcome, $name!', style: TextStyle(color: Colors.white, fontSize: 24)),
            const SizedBox(height: 50),
            SizedBox(
              width: 250,
              child: ElevatedButton(
                onPressed: () => saveRoleAndNavigate(context, 'customer', name),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.white, padding: EdgeInsets.all(15)),
                child: const Text('I am a Customer'),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 250,
              child: ElevatedButton(
                onPressed: () => saveRoleAndNavigate(context, 'dealer', name),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.white, padding: EdgeInsets.all(15)),
                child: const Text('I am a Car Dealer'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}