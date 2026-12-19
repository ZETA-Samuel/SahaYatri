import 'dart:convert';

import 'package:http/http.dart' as http;

import 'map_config.dart';
import 'vehicle_location.dart';

class VehicleApiService {
  final http.Client _client = http.Client();

  bool get isConfigured {
    return MapConfig.apiBaseUrl.trim().isNotEmpty;
  }

  Future<List<VehicleLocation>> getVehicles({
    String? routeId,
  }) async {
    if (!isConfigured) {
      return [];
    }

    final baseUrl = MapConfig.apiBaseUrl
        .replaceFirst(RegExp(r'/+$'), '');

    final uri = Uri.parse(
      '$baseUrl/api/vehicles/live/',
    ).replace(
      queryParameters: {
        if (routeId != null && routeId.isNotEmpty)
          'route_id': routeId,
      },
    );

    final response = await _client.get(
      uri,
      headers: {
        'Accept': 'application/json',
      },
    ).timeout(
      const Duration(seconds: 8),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Vehicle API error: ${response.statusCode}',
      );
    }

    final decoded = jsonDecode(
      utf8.decode(response.bodyBytes),
    );

    final dynamic items;

    if (decoded is List) {
      items = decoded;
    } else if (decoded is Map) {
      items = decoded['vehicles'] ??
          decoded['results'];
    } else {
      throw const FormatException(
        'Unexpected API response.',
      );
    }

    if (items is! List) {
      throw const FormatException(
        'Vehicle list is missing.',
      );
    }

    final vehicles = <VehicleLocation>[];

    for (final item in items) {
      if (item is! Map) continue;

      final vehicle = VehicleLocation.fromJson(
        Map<String, dynamic>.from(item),
      );

      if (routeId == null ||
          vehicle.routeId == routeId) {
        vehicles.add(vehicle);
      }
    }

    return vehicles;
  }

  void dispose() {
    _client.close();
  }
}