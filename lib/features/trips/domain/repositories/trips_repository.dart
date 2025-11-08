import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../data/models/trip_model.dart';
import '../entities/trip.dart';

abstract class TripsRepository {
  Future<Either<Failure, List<Trip>>> getTrips();
  Future<void> addTrip(TripModel trip);

  // ✅ Add this method to update trip status
  Future<Either<Failure, void>> updateTripStatus({
    required String tripId,
    required String newStatus,
  });
}
