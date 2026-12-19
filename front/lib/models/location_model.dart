//ALL AI

import 'package:latlong2/latlong.dart';

class LocationModel {
  final int id;
  final String name;
  final double latitude;
  final double longitude;

  const LocationModel({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  LatLng get coordinates {
    return LatLng(latitude, longitude);
  }

  factory LocationModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return LocationModel(
      id: json['id'],
      name: json['name'],
      latitude: double.parse(
        json['latitude'].toString(),
      ),
      longitude: double.parse(
        json['longitude'].toString(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}