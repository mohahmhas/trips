import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/trips_repository.dart';

class UpdateTripStatusUseCase {
  final TripsRepository repository;

  UpdateTripStatusUseCase(this.repository);

  Future<Either<Failure, void>> call({
    required String tripId,
    required String newStatus,
  }) async {
    return await repository.updateTripStatus(tripId: tripId, newStatus: newStatus);
  }
}
