import 'package:car_rent/data/datasources/firebase_car_data_source.dart';
import 'package:car_rent/data/datasources/firebase_user_data_source.dart';
import 'package:car_rent/data/repositories/car_repository_impl.dart';
import 'package:car_rent/data/repositories/user_repository_impl.dart';
import 'package:car_rent/domain/repositories/car_repository.dart';
import 'package:car_rent/domain/repositories/user_repository.dart';
import 'package:car_rent/domain/usecases/get_cars.dart';
import 'package:car_rent/domain/usecases/get_dealers.dart';
import 'package:car_rent/domain/usecases/save_dealer_profile.dart';
import 'package:car_rent/domain/usecases/update_booking_status.dart';
import 'package:car_rent/presentation/bloc/car_bloc.dart';
import 'package:car_rent/presentation/bloc/dealer_bloc.dart';
import 'package:car_rent/domain/usecases/add_car.dart'; // Ensure import is here
import 'package:car_rent/domain/usecases/create_booking.dart'; // Ensure import is here
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';
import 'package:car_rent/domain/usecases/get_dealer_by_id.dart';







GetIt getIt = GetIt.instance;

void initInjection(){
  // Core
  getIt.registerLazySingleton<FirebaseFirestore>(()=> FirebaseFirestore.instance);

  // Data Sources
  getIt.registerLazySingleton<FirebaseCarDataSource>(
          ()=> FirebaseCarDataSource(firestore: getIt<FirebaseFirestore>())
  );
  getIt.registerLazySingleton<FirebaseUserDataSource>(
          ()=> FirebaseUserDataSource(firestore: getIt<FirebaseFirestore>())
  );

  // Repositories
  getIt.registerLazySingleton<CarRepository>(
          ()=> CarRepositoryImpl(getIt<FirebaseCarDataSource>())
  );
  getIt.registerLazySingleton<UserRepository>(
          ()=> UserRepositoryImpl(getIt<FirebaseUserDataSource>())
  );

  getIt.registerLazySingleton<GetDealerById>( // NEW REGISTRATION
          ()=> GetDealerById(getIt<UserRepository>())
  );

  // Use Cases
  getIt.registerLazySingleton<GetCars>(
          ()=> GetCars(getIt<CarRepository>())
  );
  getIt.registerLazySingleton<GetCarsByDealerId>(
          ()=> GetCarsByDealerId(getIt<CarRepository>())
  );
  getIt.registerLazySingleton<AddCar>( // FIX 1: Register AddCar
          ()=> AddCar(getIt<CarRepository>())
  );
  getIt.registerLazySingleton<GetDealers>(
          ()=> GetDealers(getIt<UserRepository>())
  );
  getIt.registerLazySingleton<SaveDealerProfile>(
          ()=> SaveDealerProfile(getIt<UserRepository>())
  );
  getIt.registerLazySingleton<CreateBooking>( // FIX 2: Register CreateBooking
          ()=> CreateBooking(getIt<UserRepository>())
  );
  getIt.registerLazySingleton<UpdateBookingStatus>( // FIX: Register new Use Case
          ()=> UpdateBookingStatus(getIt<UserRepository>())
  );
  // Blocs
  getIt.registerFactory(()=> CarBloc(getCars: getIt<GetCars>()));

  // NEW Dealer Bloc
  getIt.registerFactory(()=> DealerBloc(
    getCarsByDealerId: getIt<GetCarsByDealerId>(),
    getDealers: getIt<GetDealers>(),
    saveDealerProfile: getIt<SaveDealerProfile>(),
    addCar: getIt<AddCar>(), // Now successfully injected
    createBooking: getIt<CreateBooking>(), // Now successfully injected
    updateBookingStatus: getIt<UpdateBookingStatus>()
  ));
}