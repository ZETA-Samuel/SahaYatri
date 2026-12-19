import 'package:latlong2/latlong.dart';

class VehicleLocation {
  final String vehicleId;
  final String routeId;
  final String busNumber;

  final double latitude;
  final double longitude;

  final double speed;

  final String crowdLevel;

  final DateTime updatedAt;

  const VehicleLocation({
    required this.vehicleId,
    required this.routeId,
    required this.busNumber,
    required this.latitude,
    required this.longitude,
    required this.speed,
    required this.crowdLevel,
    required this.updatedAt,
  });

  LatLng get coordinates {
    return LatLng(latitude, longitude);
  }

  bool get isStale {
    return DateTime.now()
        .toUtc()
        .difference(updatedAt.toUtc())
        .inSeconds > 30;
  }

  factory VehicleLocation.fromJson(
    Map<String, dynamic> json,
  ) {
    final latitude = double.parse(
      json['latitude'].toString(),
    );

    final longitude = double.parse(
      json['longitude'].toString(),
    );

    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      throw const FormatException(
        'Invalid vehicle coordinates.',
      );
    }

    if (json['vehicle_id'] == null ||
        json['route_id'] == null ||
        json['updated_at'] == null) {
      throw const FormatException(
        'Missing vehicle information.',
      );
    }

    return VehicleLocation(
      vehicleId: json['vehicle_id'].toString(),

      routeId: json['route_id'].toString(),

      busNumber:
          json['bus_number']?.toString() ?? 'Bus',

      latitude: latitude,

      longitude: longitude,

      speed: double.tryParse(
            json['speed']?.toString() ?? '',
          ) ??
          0,

      crowdLevel:
          json['crowd_level']?.toString() ??
          'Unknown',

      updatedAt: DateTime.parse(
        json['updated_at'].toString(),
      ).toUtc(),
    );
  }
}