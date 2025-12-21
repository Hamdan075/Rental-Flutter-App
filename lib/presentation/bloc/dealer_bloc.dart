// lib/presentation/bloc/dealer_bloc.dart
import 'package:car_rent/data/models/car.dart';
import 'package:car_rent/data/models/dealer.dart';
import 'package:car_rent/data/models/booking.dart';
import 'package:car_rent/domain/usecases/add_car.dart';
import 'package:car_rent/domain/usecases/create_booking.dart';
import 'package:car_rent/domain/usecases/get_cars.dart';
import 'package:car_rent/domain/usecases/get_dealers.dart';
import 'package:car_rent/domain/usecases/save_dealer_profile.dart';
import 'package:car_rent/domain/repositories/user_repository.dart';
import 'package:car_rent/domain/usecases/update_booking_status.dart';
import 'package:car_rent/injection_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// --- State Definitions ---
abstract class DealerState {}
class DealerInitial extends DealerState {}
class DealerLoading extends DealerState {}
class DealersLoaded extends DealerState {
  final List<Dealer> dealers;
  DealersLoaded(this.dealers);
}
class DealerCarsLoaded extends DealerState {
  final List<Car> cars;
  DealerCarsLoaded(this.cars);
}
class DealerActionSuccess extends DealerState {
  final String message;
  DealerActionSuccess(this.message);
}
class DealerError extends DealerState {
  final String message;
  DealerError(this.message);
}
class DealerBookingsLoaded extends DealerState {
  final List<Booking> bookings;
  DealerBookingsLoaded(this.bookings);
}

// --- Event Definitions ---
abstract class DealerEvent {}
class LoadAllDealers extends DealerEvent {}
class LoadCarsByDealer extends DealerEvent {
  final String dealerId;
  LoadCarsByDealer(this.dealerId);
}
class CreateDealerProfile extends DealerEvent {
  final Dealer dealer;
  CreateDealerProfile(this.dealer);
}
class AddCarEvent extends DealerEvent {
  final Car car;
  AddCarEvent(this.car);
}
class CreateBookingEvent extends DealerEvent {
  final Booking booking;
  CreateBookingEvent(this.booking);
}
class LoadDealerBookingsEvent extends DealerEvent {
  final String dealerId;
  LoadDealerBookingsEvent(this.dealerId);
}
class UpdateBookingStatusEvent extends DealerEvent { // Corrected location: defined as an Event
  final String bookingId;
  final String status;
  final String dealerId; // Added dealerId to ensure we can reload the list
  UpdateBookingStatusEvent(this.bookingId, this.status, this.dealerId);
}

class DealerBloc extends Bloc<DealerEvent, DealerState> {
  final GetDealers getDealers;
  final GetCarsByDealerId getCarsByDealerId;
  final SaveDealerProfile saveDealerProfile;
  final AddCar addCar;
  final CreateBooking createBooking;
  final UpdateBookingStatus updateBookingStatus;

  DealerBloc({
    required this.getDealers,
    required this.getCarsByDealerId,
    required this.saveDealerProfile,
    required this.addCar,
    required this.createBooking,
    required this.updateBookingStatus,
  }) : super(DealerInitial()){

    // --- Event Handlers ---
    on<UpdateBookingStatusEvent>(_onUpdateBookingStatusEvent);
    on<AddCarEvent>(_onAddCarEvent);
    on<CreateBookingEvent>(_onCreateBookingEvent);
    on<LoadDealerBookingsEvent>(_onLoadDealerBookingsEvent);
    on<LoadAllDealers>(_onLoadAllDealers);
    on<LoadCarsByDealer>(_onLoadCarsByDealer);
    on<CreateDealerProfile>(_onCreateDealerProfile);
  }

  // --- Handler Implementations ---

  void _onLoadAllDealers(LoadAllDealers event, Emitter<DealerState> emit) async {
    emit(DealerLoading());
    try{
      final dealers = await getDealers.call();
      emit(DealersLoaded(dealers));
    }catch(e){
      emit(DealerError(e.toString()));
    }
  }

  void _onLoadCarsByDealer(LoadCarsByDealer event, Emitter<DealerState> emit) async {
    emit(DealerLoading());
    try{
      final cars = await getCarsByDealerId.call(event.dealerId);
      emit(DealerCarsLoaded(cars));
    }catch(e){
      emit(DealerError(e.toString()));
    }
  }

  void _onCreateDealerProfile(CreateDealerProfile event, Emitter<DealerState> emit) async {
    emit(DealerLoading());
    try{
      await saveDealerProfile.call(event.dealer);
      emit(DealerActionSuccess("Dealer profile created successfully!"));
    }catch(e){
      emit(DealerError(e.toString()));
    }
  }

  void _onAddCarEvent(AddCarEvent event, Emitter<DealerState> emit) async {
    emit(DealerLoading());
    try{
      await addCar.call(event.car);
      emit(DealerActionSuccess("Car listed successfully!"));
    }catch(e){
      emit(DealerError(e.toString()));
    }
  }

  void _onCreateBookingEvent(CreateBookingEvent event, Emitter<DealerState> emit) async {
    try{
      await createBooking.call(event.booking);
    }catch(e){
      // Error handling is delegated to the UI for this async action
    }
  }

  void _onLoadDealerBookingsEvent(LoadDealerBookingsEvent event, Emitter<DealerState> emit) async {
    emit(DealerLoading());
    try{
      final bookings = await getIt<UserRepository>().fetchDealerBookings(event.dealerId);
      emit(DealerBookingsLoaded(bookings));
    }catch(e){
      emit(DealerError(e.toString()));
    }
  }

  void _onUpdateBookingStatusEvent(UpdateBookingStatusEvent event, Emitter<DealerState> emit) async {
    // Show a loading state if necessary, but often omitted for fast Firestore updates
    try{
      await updateBookingStatus.call(event.bookingId, event.status);

      // Trigger a reload of the booking list to update the UI immediately
      emit(DealerLoading()); // Optional: show loading while refreshing
      final bookings = await getIt<UserRepository>().fetchDealerBookings(event.dealerId);
      emit(DealerBookingsLoaded(bookings));

    }catch(e){
      emit(DealerError("Failed to update booking status: ${e.toString()}"));
    }
  }
}