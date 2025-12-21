// lib/main.dart
import 'package:car_rent/firebase_options.dart';
import 'package:car_rent/injection_container.dart';
import 'package:car_rent/presentation/bloc/car_bloc.dart';
import 'package:car_rent/presentation/bloc/car_event.dart';
import 'package:car_rent/presentation/bloc/dealer_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:car_rent/presentation/pages/onboarding_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:car_rent/presentation/pages/splash_auth_checker.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  initInjection();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<CarBloc>()..add(LoadCars()),
        ),
        BlocProvider(
          create: (_) => getIt<DealerBloc>(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Car Rental App',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        home: OnboardingPage(),
      ),
    );
  }
}