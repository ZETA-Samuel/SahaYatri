//ALL AI

import 'location_model.dart';

class RouteModel {
  final int id;
  final String routeName;

  final LocationModel origin;
  final LocationModel destination;

  final List<LocationModel> stops;

  final double distanceKm;
  final int estimatedTime;

  const RouteModel({
    required this.id,
    required this.routeName,
    required this.origin,
    required this.destination,
    required this.stops,
    required this.distanceKm,
    required this.estimatedTime,
  });

  // Standard fare calculation

  double get standardFare {
    if (distanceKm <= 3) {
      return 24.0;
    }

    final additionalDistance =
        (distanceKm - 3).ceil();

    return 24.0 + (additionalDistance * 3);
  }

  // 45% student discount

  double get studentFare {
    return standardFare * 0.55;
  }

  double get discountAmount {
    return standardFare * 0.45;
  }

  // Check whether the route connects two stops
  // in the listed direction.

  bool connectsLocations(
    int fromId,
    int toId,
  ) {
    final fromIndex = stops.indexWhere(
      (stop) => stop.id == fromId,
    );

    final toIndex = stops.indexWhere(
      (stop) => stop.id == toId,
    );

    return fromIndex != -1 &&
        toIndex != -1 &&
        fromIndex < toIndex;
  }

  factory RouteModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return RouteModel(
      id: json['id'],

      routeName: json['route_name'],

      origin: LocationModel.fromJson(
        json['origin'],
      ),

      destination: LocationModel.fromJson(
        json['destination'],
      ),

      stops: (json['stops'] as List)
          .map(
            (stop) => LocationModel.fromJson(stop),
          )
          .toList(),

      distanceKm: double.parse(
        json['distance_km'].toString(),
      ),

      estimatedTime: json['estimated_time'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'route_name': routeName,
      'origin': origin.toJson(),
      'destination': destination.toJson(),
      'stops': stops.map(
        (stop) => stop.toJson(),
      ).toList(),
      'distance_km': distanceKm,
      'estimated_time': estimatedTime,
    };
  }
}