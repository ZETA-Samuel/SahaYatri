//ALL AI


import 'location_model.dart';

enum CrowdStatus {
  available,
  moderate,
  crowded,
}

class BusModel {
  final int id;
  final String busNumber;
  final String vehicleNumber;
  final int routeId;
  final String destination;

  final LocationModel currentLocation;

  final int passengerCount;
  final int capacity;
  final int arrivalTime;

  const BusModel({
    required this.id,
    required this.busNumber,
    required this.vehicleNumber,
    required this.routeId,
    required this.destination,
    required this.currentLocation,
    required this.passengerCount,
    required this.capacity,
    required this.arrivalTime,
  }) : assert(capacity > 0);

  double get occupancyPercentage {
    if (capacity <= 0) return 0;

    return (passengerCount / capacity) * 100;
  }

  CrowdStatus get crowdStatus {
    if (occupancyPercentage < 50) {
      return CrowdStatus.available;
    } else if (occupancyPercentage < 85) {
      return CrowdStatus.moderate;
    } else {
      return CrowdStatus.crowded;
    }
  }

  String get crowdLabel {
    switch (crowdStatus) {
      case CrowdStatus.available:
        return 'Seats available';

      case CrowdStatus.moderate:
        return 'Moderate';

      case CrowdStatus.crowded:
        return 'Crowded';
    }
  }

  bool get isOvercrowded {
    return passengerCount > capacity;
  }

  factory BusModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return BusModel(
      id: json['id'],
      busNumber: json['bus_number'].toString(),
      vehicleNumber: json['vehicle_number'],
      routeId: json['route_id'],
      destination: json['destination'],

      currentLocation: LocationModel.fromJson(
        json['current_location'],
      ),

      passengerCount: json['passenger_count'],
      capacity: json['capacity'],
      arrivalTime: json['arrival_time'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bus_number': busNumber,
      'vehicle_number': vehicleNumber,
      'route_id': routeId,
      'destination': destination,
      'current_location': currentLocation.toJson(),
      'passenger_count': passengerCount,
      'capacity': capacity,
      'arrival_time': arrivalTime,
    };
  }
}