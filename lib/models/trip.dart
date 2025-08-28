import 'dart:convert';
import 'package:equatable/equatable.dart';

class Trip extends Equatable {
  final String id;
  final String placeName;
  final int times;
  final bool isVisited;

  const Trip({
    required this.id,
    required this.placeName,
    required this.times,
    required this.isVisited,
  });

  Trip copyWith({String? id, bool? isVisited, int? times, String? placeName}) {
    return Trip(
      id: id ?? this.id,
      placeName: placeName ?? this.placeName,
      times: times ?? this.times,
      isVisited: isVisited ?? this.isVisited,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'placeName': placeName,
    'isVisited': isVisited,
    'times': times,
  };

  factory Trip.fromMap(Map<String, dynamic> map) => Trip(
    id: map['id'] as String,
    placeName: map['placeName'] as String,
    isVisited: map['isVisited'] as bool,
    times: map['times'] as int,
  );

  String toJson() => jsonEncode(toMap());
  factory Trip.fromJson(String source) => Trip.fromMap(jsonDecode(source));

  static const empty = Trip(id: "", placeName: "", times: 0, isVisited: false);

  @override
  List<Object?> get props => [id, placeName, times, isVisited];
}
