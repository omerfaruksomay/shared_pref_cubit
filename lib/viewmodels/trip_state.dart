part of 'trip_cubit.dart';

enum TripStatus { initial, loading, ready, error }

class TripState extends Equatable {
  final TripStatus status;
  final List<Trip> trips;
  final String? error;

  const TripState({
    this.status = TripStatus.initial,
    this.trips = const [],
    this.error,
  });

  TripState copyWith({
    TripStatus? status,
    List<Trip>? trips,
    String? error,
  }) {
    return TripState(
      status: status ?? this.status,
      trips: trips ?? this.trips,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, trips, error];
}
