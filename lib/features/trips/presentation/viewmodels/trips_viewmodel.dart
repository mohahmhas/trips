// ttripss_viewmodel
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/trip.dart';
import '../../domain/usecases/get_trips_usecase.dart';
import '../../domain/usecases/update_trip_status_usecase.dart';

sealed class TripsState {
  const TripsState();
}

class TripsInitial extends TripsState {
  const TripsInitial();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is TripsInitial;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'TripsInitial()';
}

class TripsLoading extends TripsState {
  const TripsLoading();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is TripsLoading;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'TripsLoading()';
}

class TripsLoaded extends TripsState {
  final List<Trip> trips;

  const TripsLoaded(this.trips);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TripsLoaded &&
          runtimeType == other.runtimeType &&
          trips == other.trips;

  @override
  int get hashCode => trips.hashCode;

  @override
  String toString() => 'TripsLoaded(trips: $trips)';
}

class TripsError extends TripsState {
  final String message;

  const TripsError(this.message);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TripsError &&
          runtimeType == other.runtimeType &&
          message == other.message;

  @override
  int get hashCode => message.hashCode;

  @override
  String toString() => 'TripsError(message: $message)';
}

extension TripsStateExtension on TripsState {
  T when<T>({
    required T Function() initial,
    required T Function() loading,
    required T Function(List<Trip> trips) loaded,
    required T Function(String message) error,
  }) {
    return switch (this) {
      TripsInitial() => initial(),
      TripsLoading() => loading(),
      TripsLoaded(:final trips) => loaded(trips),
      TripsError(:final message) => error(message),
    };
  }

  T maybeWhen<T>({
    T Function()? initial,
    T Function()? loading,
    T Function(List<Trip> trips)? loaded,
    T Function(String message)? error,
    required T Function() orElse,
  }) {
    return switch (this) {
      TripsInitial() => initial?.call() ?? orElse(),
      TripsLoading() => loading?.call() ?? orElse(),
      TripsLoaded(:final trips) => loaded?.call(trips) ?? orElse(),
      TripsError(:final message) => error?.call(message) ?? orElse(),
    };
  }
}

class TripsViewModel extends StateNotifier<TripsState> {
  final GetTripsUseCase _getTripsUseCase;
  final UpdateTripStatusUseCase _updateTripStatusUseCase;
  TripsViewModel(this._getTripsUseCase, this._updateTripStatusUseCase) : super(const TripsInitial());

  Future<void> loadTrips() async {
    state = const TripsLoading();

    final result = await _getTripsUseCase();

    result.fold(
      (failure) => state = TripsError(_mapFailureToMessage(failure)),
      (trips) => state = TripsLoaded(trips),
    );
  }

  String _mapFailureToMessage(Failure failure) {
    switch (failure.runtimeType) {
      case LocalStorageFailure:
        return 'Failed to load trips from local storage';
      case NetworkFailure:
        return 'Network error occurred';
      case ServerFailure:
        return 'Server error occurred';
      default:
        return 'An unexpected error occurred';
    }
  }

  // Update status for a single trip
  Future<void> updateTripStatus(String tripId, String newStatus) async {
    final currentState = state;
    if (currentState is TripsLoaded) {
      // optimistic update: تحديث الـ UI فورًا
      final updatedTrips = currentState.trips.map((trip) {
        if (trip.id == tripId) {
          return trip.copyWith(status: newStatus); // فرضًا عندك copyWith
        }
        return trip;
      }).toList();

      state = TripsLoaded(updatedTrips);

      // call use case to update in Firestore
      final result = await _updateTripStatusUseCase(
        tripId: tripId,
        newStatus: newStatus,
      );

      result.fold(
            (failure) => state = TripsError(_mapFailureToMessage(failure)),
            (_) {
          // Optionally refresh trip from server if needed
        },
      );
    }
  }
}

