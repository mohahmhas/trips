//add_trips_viewmodel
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/presentation/providers/trips_providers.dart';
import '../../../trips/presentation/viewmodels/trips_viewmodel.dart';
import '../../domain/usecases/add_trip_usecase.dart';

sealed class AddTripState {
  const AddTripState();
}

class AddTripInitial extends AddTripState {}
class AddTripLoading extends AddTripState {}
class AddTripSuccess extends AddTripState {}
class AddTripError extends AddTripState {
  final String message;
  AddTripError(this.message);
}

class AddTripViewModel extends StateNotifier<AddTripState> {
  final AddTripUseCase addTripUseCase;
  final Ref ref;
  AddTripViewModel({required this.addTripUseCase,required this.ref}) : super(AddTripInitial());

  Future<void> addTrip(Trip trip) async {
    try {
      state = AddTripLoading();
      await addTripUseCase(trip);
      state = AddTripSuccess();
      //i want get trip here
      final tripsState = ref.read(tripsViewModelProvider);
      if (tripsState is TripsLoaded) {
        final updatedTrips = [...tripsState.trips, trip];
        ref.read(tripsViewModelProvider.notifier).state = TripsLoaded(updatedTrips);
      }
    } catch (e) {
      state = AddTripError(e.toString());
    }
  }
}



