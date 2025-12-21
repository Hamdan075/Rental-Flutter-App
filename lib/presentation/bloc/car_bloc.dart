// car_bloc.dart
import 'package:car_rent/presentation/bloc/car_event.dart';
import 'package:car_rent/presentation/bloc/car_state.dart';
import 'package:car_rent/domain/usecases/get_cars.dart'; // Use GetCars (all cars)
import 'package:flutter_bloc/flutter_bloc.dart';

class CarBloc extends Bloc<CarEvent, CarState> {
  final GetCars getCars;
  CarBloc({required this.getCars}) : super(CarLoading()){
    on<LoadCars>((event, emit) async {
      emit(CarLoading());
      try{
        final cars = await getCars.call();
        emit(CarLoaded(cars));
      }catch(e){
        emit(CarError(e.toString()));
      }
    });
  }
}