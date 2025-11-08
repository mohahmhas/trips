// lib/features/add_trips/domain/repositories/add_trips_repository.dart

import '../../../trips/domain/entities/trip.dart';

abstract class AddTripsRepository {
  /// Adds a new trip to the database
  Future<void> addTrip(Trip trip);

  /// Updates an existing trip
  Future<void> updateTrip(Trip trip);

  /// Deletes a trip by ID
  Future<void> deleteTrip(String tripId);
}