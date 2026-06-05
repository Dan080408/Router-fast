import 'dart:convert';

class RouteHistory {
  final String id;
  final String fromName;
  final String toName;
  final double distance;
  final DateTime date;
  final String walkTime;
  final String bikeTime;
  final String carTime;

  RouteHistory({
    required this.id,
    required this.fromName,
    required this.toName,
    required this.distance,
    required this.date,
    required this.walkTime,
    required this.bikeTime,
    required this.carTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fromName': fromName,
      'toName': toName,
      'distance': distance,
      'date': date.toIso8601String(),
      'walkTime': walkTime,
      'bikeTime': bikeTime,
      'carTime': carTime,
    };
  }

  factory RouteHistory.fromMap(Map<String, dynamic> map) {
    return RouteHistory(
      id: map['id'] ?? '',
      fromName: map['fromName'] ?? '',
      toName: map['toName'] ?? '',
      distance: map['distance']?.toDouble() ?? 0.0,
      date: DateTime.parse(map['date']),
      walkTime: map['walkTime'] ?? '',
      bikeTime: map['bikeTime'] ?? '',
      carTime: map['carTime'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory RouteHistory.fromJson(String source) => RouteHistory.fromMap(json.decode(source));
}
