import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/trip.dart';
import '../repositories/trips_repository.dart';

class GetTripsUseCase {
  final TripsRepository repository;

  GetTripsUseCase(this.repository);

  /// Optional filter by status
  Future<Either<Failure, List<Trip>>> call({String? status}) async {
    final result = await repository.getTrips();

    return result.fold(
          (failure) => Left(failure),
          (trips) {
        if (status == null || status == 'All') return Right(trips);

        final filteredTrips = trips.where((trip) => trip.status == status).toList();
        return Right(filteredTrips);
      },
    );
  }
}
