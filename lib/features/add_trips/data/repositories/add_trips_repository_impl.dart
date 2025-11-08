// lib/features/add_trips/data/repositories/add_trips_repository_impl.dart

import '../../domain/repositories/add_trips_repository.dart';
import '../../../trips/domain/entities/trip.dart';
import '../datasources/add_trips_remote_datasource.dart';

class AddTripsRepositoryImpl implements AddTripsRepository {
  final AddTripsRemoteDataSource remoteDataSource;

  AddTripsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<void> addTrip(Trip trip) async {
    try {
      await remoteDataSource.addTrip(trip);
    } catch (e) {
      throw Exception('Failed to add trip: ${e.toString()}');
    }
  }

  @override
  Future<void> updateTrip(Trip trip) async {
    try {
      await remoteDataSource.updateTrip(trip);
    } catch (e) {
      throw Exception('Failed to update trip: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteTrip(String tripId) async {
    try {
      await remoteDataSource.deleteTrip(tripId);
    } catch (e) {
      throw Exception('Failed to delete trip: ${e.toString()}');
    }
  }
}