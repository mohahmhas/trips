import '../../../trips/domain/entities/trip.dart';
import '../repositories/add_trips_repository.dart';

class AddTripUseCase {
  final AddTripsRepository addRepository;

  AddTripUseCase(this.addRepository);

  Future<void> call(Trip trip) async {
    return addRepository.addTrip(trip);
  }
}
