// lib/features/trips/presentation/providers/trips_providers.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/trips_remote_datasource.dart';
import '../../data/repositories/trips_repository_impl.dart';
import '../../domain/usecases/get_trips_usecase.dart';
import '../../domain/usecases/update_trip_status_usecase.dart';
import '../viewmodels/trips_viewmodel.dart';

// Data Layer Providers
final tripsRemoteDataSourceProvider = Provider<TripsRemoteDataSource>((ref) {
  return TripsRemoteDataSourceImpl(FirebaseFirestore.instance);
});

// Repository Providers
final tripsRepositoryProvider = Provider<TripsRepositoryImpl>((ref) {
  return TripsRepositoryImpl(
    remoteDataSource: ref.watch(tripsRemoteDataSourceProvider),
  );
});

// Use Case Providers
final getTripsUseCaseProvider = Provider<GetTripsUseCase>((ref) {
  return GetTripsUseCase(ref.watch(tripsRepositoryProvider));
});

final updateTripStatusUseCaseProvider = Provider<UpdateTripStatusUseCase>((ref) {
  return UpdateTripStatusUseCase(ref.watch(tripsRepositoryProvider));
});

// ViewModel Providers
final tripsViewModelProvider =
StateNotifierProvider<TripsViewModel, TripsState>((ref) {
  return TripsViewModel(
    ref.watch(getTripsUseCaseProvider),
    ref.watch(updateTripStatusUseCaseProvider),
  );
});

// Filter Provider - manages the current filter selection
final tripStatusFilterProvider = StateProvider<String?>((ref) => null);

// Filtered Trips Provider - automatically filters based on selection
final filteredTripsProvider = Provider<TripsState>((ref) {
  final tripsState = ref.watch(tripsViewModelProvider);
  final filterStatus = ref.watch(tripStatusFilterProvider);

  // If no filter or loading/error state, return original state
  if (filterStatus == null || filterStatus == 'All') {
    return tripsState;
  }

  // Filter trips based on selected status
  return tripsState.maybeWhen(
    loaded: (trips) {
      final filteredTrips = trips.where((trip) => trip.status == filterStatus).toList();
      return TripsLoaded(filteredTrips);
    },
    orElse: () => tripsState,
  );
});