//data/repositories/trips_repository_impl.dart
import 'package:dartz/dartz.dart';
import 'package:mohamed_hassan_trips/features/trips/data/models/trip_model.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/trip.dart';
import '../../domain/repositories/trips_repository.dart';
import '../datasources/trips_remote_datasource.dart';

class TripsRepositoryImpl implements TripsRepository {
  final TripsRemoteDataSource remoteDataSource;

  TripsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Trip>>> getTrips() async {
    try {
      final tripModels = await remoteDataSource.getTrips();
      final trips = tripModels.map((model) => model.toEntity()).toList();
      return Right(trips);
    } catch (e) {
      return Left(LocalStorageFailure('Failed to load trips: ${e.toString()}'));
    }
  }

  @override
  Future<void> addTrip(TripModel trip) async {
    final model = TripModel(
      id: trip.id,
      status: trip.status,
      title: trip.title,
      dates: TripDatesModel(start: trip.dates.start, end: trip.dates.end),
      participants: trip.participants
          .map((p) => ParticipantModel(name: p.name, avatarUrl: p.avatarUrl))
          .toList(),
      unfinishedTasks: trip.unfinishedTasks,
      coverImage: trip.coverImage,
    );
    await remoteDataSource.addTrip(model);
  }

  @override
  Future<Either<Failure, void>> updateTripStatus({
    required String tripId,
    required String newStatus,
  }) async {
    try {
      // Call remote data source to update status
      await remoteDataSource.updateTripStatus(tripId: tripId, newStatus: newStatus);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('Failed to update trip status: ${e.toString()}'));
    }
  }

}
