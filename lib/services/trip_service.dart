import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/trip.dart';

abstract class TripService {
  Future<List<Trip>> loadTrips();

  Future<void> saveTrip(Trip trip); // tek Trip yazar (append)
  Future<void> deleteTrip(String id); // Trip siler + id listeden siler
  Future<void> toggleVisited(Trip trip); // verilen Trip'i günceller
}

class SharedPrefsTripService implements TripService {
  static const _listId = 'lists'; // id'lerin tutulduğu anahtar

  @override
  Future<List<Trip>> loadTrips() async {
    final sp = await SharedPreferences.getInstance();
    final ids = sp.getStringList(_listId) ?? []; // null ise boş
    final trips = <Trip>[];

    for (final id in ids) {
      final json = sp.getString(id);
      if (json == null) continue; // id var ama kayıt silinmiş olabilir
      trips.add(Trip.fromJson(json));
    }
    return trips;
  }

  @override
  Future<void> saveTrip(Trip trip) async {
    final sp = await SharedPreferences.getInstance();
    final ids = sp.getStringList(_listId) ?? [];

    // id listesine zaten ekliyse tekrar ekleme:
    if (!ids.contains(trip.id)) {
      ids.add(trip.id);
      await sp.setStringList(_listId, ids);
    }

    // Trip JSON'unu id anahtarında tut
    await sp.setString(trip.id, trip.toJson());
  }

  @override
  Future<void> deleteTrip(String id) async {
    final sp = await SharedPreferences.getInstance();
    final ids = sp.getStringList(_listId) ?? [];

    // önce id listesinden çıkar
    ids.remove(id);
    await sp.setStringList(_listId, ids);

    // sonra kayıt JSON'unu sil
    await sp.remove(id);
  }

  @override
  Future<void> toggleVisited(Trip trip) async {
    final sp = await SharedPreferences.getInstance();
    // Trip zaten UI tarafından toggle edilip gönderilmişse direkt yaz:
    await sp.setString(trip.id, trip.toJson());
    // (İstersen burada ids güncellemesine gerek yok; id listesi değişmiyor.)
  }
}
