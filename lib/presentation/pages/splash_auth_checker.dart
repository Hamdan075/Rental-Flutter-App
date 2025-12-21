import 'package:car_rent/data/datasources/firebase_user_data_source.dart';
import 'package:car_rent/injection_container.dart';
import 'package:car_rent/presentation/pages/dealer_dashboard_page.dart';
import 'package:car_rent/presentation/pages/dealer_list_screen.dart';
import 'package:car_rent/presentation/pages/onboarding_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SplashAuthChecker extends StatelessWidget {
  const SplashAuthChecker({super.key});

  Future<Widget> _getDestinationPage() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const OnboardingPage();
    } else {
      // Check role for logged-in user
      final userDataSource = getIt<FirebaseUserDataSource>();
      final role = await userDataSource.getUserRole(user.uid);

      if (role == 'dealer') {
        return const DealerDashboardPage();
      } else {
        return DealerListScreen();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _getDestinationPage(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // Show a simple splash/loading screen while checking auth
          return const Scaffold(
            backgroundColor: Color(0xff2C2B34),
            body: Center(child: CircularProgressIndicator(color: Colors.white)),
          );
        }
        return snapshot.data ?? const OnboardingPage();
      },
    );
  }
}