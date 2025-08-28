import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/trip.dart';
import '../services/trip_service.dart';

part 'trip_state.dart';

class TripCubit extends Cubit<TripState> {
  final TripService service;

  TripCubit(this.service) : super(const TripState()) {
    loadTrips();
  }

  Future<void> loadTrips() async {
    emit(state.copyWith(status: TripStatus.loading));
    try {
      final items = await service.loadTrips();
      emit(state.copyWith(status: TripStatus.ready, trips: items));
    } catch (e) {
      emit(state.copyWith(status: TripStatus.error, error: e.toString()));
    }
  }

  Future<void> addTrip(Trip trip) async {
    // Bellekte güncelle
    final updated = [...state.trips, trip];
    emit(state.copyWith(status: TripStatus.loading));
    // Storage'a ekle (append)
    await service.saveTrip(trip);
    // Yeni state
    emit(state.copyWith(status: TripStatus.ready, trips: updated));
  }

  Future<void> deleteTrip(Trip trip) async {
    final updated = state.trips.where((t) => t.id != trip.id).toList();
    emit(state.copyWith(status: TripStatus.loading));
    await service.deleteTrip(trip.id);
    emit(state.copyWith(status: TripStatus.ready, trips: updated));
  }

  Future<void> toggleVisited(Trip trip) async {
    Trip toggled;

    if (!trip.isVisited) {
      toggled = trip.copyWith(isVisited: true, times: trip.times == 0 ? 1 : trip.times);
    } else {
      toggled = trip.copyWith(isVisited: false, times: 0);
    }

    final updated = state.trips
        .map((t) => t.id == toggled.id ? toggled : t)
        .toList();

    emit(state.copyWith(status: TripStatus.loading));
    await service.toggleVisited(toggled); // kaydı güncelle
    emit(state.copyWith(status: TripStatus.ready, trips: updated));
  }


  Future<void> incrementTimes(Trip trip) async {
    final updatedTrip = trip.copyWith(times: trip.times + 1);
    final updated = state.trips
        .map((t) => t.id == updatedTrip.id ? updatedTrip : t)
        .toList();

    emit(state.copyWith(status: TripStatus.loading));
    await service.toggleVisited(updatedTrip); // generic update gibi kullandık
    emit(state.copyWith(status: TripStatus.ready, trips: updated));
  }

  Future<void> decrementTimes(Trip trip) async {
    final newTimes = trip.times > 0 ? trip.times - 1 : 0;
    final updatedTrip = trip.copyWith(times: newTimes);
    final updated = state.trips
        .map((t) => t.id == updatedTrip.id ? updatedTrip : t)
        .toList();

    emit(state.copyWith(status: TripStatus.loading));
    await service.toggleVisited(updatedTrip);
    emit(state.copyWith(status: TripStatus.ready, trips: updated));
  }
}
