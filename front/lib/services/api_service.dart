import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  // Override this for a physical device or a deployed backend:
  // flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api
  static const configuredBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (configuredBaseUrl.isNotEmpty) {
      return configuredBaseUrl.replaceFirst(RegExp(r'/$'), '');
    }

    // Android emulators reach the host machine through 10.0.2.2. Flutter web
    // and desktop can use localhost directly.
    return kIsWeb ? 'http://127.0.0.1:8000/api' : 'http://10.0.2.2:8000/api';
  }

  Future<Map<String, dynamic>> _get(String path, [Map<String, String>? query]) async {
    final uri = Uri.parse('$baseUrl/$path/').replace(queryParameters: query);
    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException('Backend returned ${response.statusCode}.');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const ApiException('Backend returned an invalid response.');
    }

    return decoded;
  }

  Future<List<Map<String, dynamic>>> fetchBuses({
    String? origin,
    String? destination,
  }) async {
    final query = <String, String>{};
    if (origin != null && destination != null) {
      query['from'] = origin;
      query['to'] = destination;
    }

    final data = await _get('buses', query);
    final buses = data['buses'];
    if (buses is! List) {
      throw const ApiException('Backend returned no bus list.');
    }

    return buses
        .whereType<Map>()
        .map((bus) => Map<String, dynamic>.from(bus))
        .toList();
  }

  Future<List<String>> fetchLocations() async {
    final data = await _get('locations');
    final locations = data['locations'];
    if (locations is! List) {
      throw const ApiException('Backend returned no locations.');
    }

    return locations.whereType<String>().toList();
  }
}
