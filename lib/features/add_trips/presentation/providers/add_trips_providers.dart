// add_trips_provider
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/add_trips_remote_datasource.dart';
import '../../data/repositories/add_trips_repository_impl.dart';
import '../../domain/usecases/add_trip_usecase.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../viewmodels/add_trips_viewmodel.dart';

// Remote DataSource
final addTripsRemoteDataSourceProvider = Provider<AddTripsRemoteDataSource>((ref) {
  return AddTripsRemoteDataSourceImpl(FirebaseFirestore.instance);
});

// Repository
final tripsRepositoryProvider = Provider((ref) {
  return AddTripsRepositoryImpl(remoteDataSource: ref.watch(addTripsRemoteDataSourceProvider));
});

// UseCase
final addTripUseCaseProvider = Provider((ref) {
  return AddTripUseCase(ref.watch(tripsRepositoryProvider));
});

// ViewModel
final addTripViewModelProvider =
StateNotifierProvider<AddTripViewModel, AddTripState>((ref) {
  return AddTripViewModel(addTripUseCase: ref.watch(addTripUseCaseProvider),ref: ref);
});
