
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../data/demo_buses.dart';
import '../models/bus_model.dart';
import '../models/location_model.dart';
import '../models/route_model.dart';

class ApiService {
  // Session-only state for the existing demo screens.
  static final savedBuses = <BusModel>[];
  static final history = <({BusModel bus, DateTime time})>[];
  static final notifications = <String>[];
  static final reports = <Map<String, String>>[];

  static void toggleSaved(BusModel bus) {
    if (!savedBuses.remove(bus)) savedBuses.add(bus);
  }

  static void confirmBoarding(BusModel bus) {
    history.insert(0, (bus: bus, time: DateTime.now()));
  }

  static String submitReport({
    required BusModel bus,
    required String type,
    required String description,
  }) {
    final ref = 'LOCAL-${DateTime.now().microsecondsSinceEpoch}';
    reports.insert(0, {
      'reference': ref, 'type': type, 'description': description,
      'vehicle': bus.vehicleNumber,
    });
    notifications.insert(0, '$type saved for this session ($ref)');
    return ref;
  }

  static RouteModel getRoute(int id) =>
      DemoBuses.routes.firstWhere((route) => route.id == id);

  static List<BusModel> getNearbyBuses() => [...DemoBuses.buses]
    ..sort((a, b) => a.arrivalTime.compareTo(b.arrivalTime));

  static List<BusModel> findBuses(LocationModel from, LocationModel to) =>
      getNearbyBuses().where((bus) =>
          getRoute(bus.routeId).connectsLocations(from.id, to.id)).toList();

  static RouteModel getTrip(BusModel bus, LocationModel from, LocationModel to) {
    final route = getRoute(bus.routeId);
    if (!route.connectsLocations(from.id, to.id)) return route;
    final start = route.stops.indexWhere((s) => s.id == from.id);
    final end = route.stops.indexWhere((s) => s.id == to.id);
    // Demo estimate assumes equal spacing between consecutive stops.
    final fraction = (end - start) / (route.stops.length - 1);
    return RouteModel(
      id: route.id, routeName: route.routeName, origin: from, destination: to,
      stops: route.stops.sublist(start, end + 1),
      distanceKm: route.distanceKm * fraction,
      estimatedTime: (route.estimatedTime * fraction).ceil(),
    );
  }

  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ==================== GET REQUEST ====================

  static Future<Map<String, dynamic>> _get(
    String endpoint, {
    Map<String, String>? query,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint')
        .replace(queryParameters: query);

    final response = await http
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 10));

    return _handleResponse(response);
  }

  // ==================== POST REQUEST ====================

  static Future<Map<String, dynamic>> _post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl$endpoint'),
          headers: headers,
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 10));

    return _handleResponse(response);
  }

  // ==================== RESPONSE HANDLER ====================

  static Map<String, dynamic> _handleResponse(
    http.Response response,
  ) {
    dynamic data;

    try {
      data = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      throw Exception(
        'Invalid server response (${response.statusCode})',
      );
    }

    if (data is! Map<String, dynamic>) {
      throw Exception('Unexpected response format');
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    throw Exception(
      data['errors'] ??
          data['error'] ??
          data['message'] ??
          'Request failed (${response.statusCode})',
    );
  }

  // ==================== HEALTH CHECK ====================

  static Future<bool> checkHealth() async {
    final data = await _get('/api/health/');
    return data['status'] == 'ok';
  }

  // ==================== BUS LOCATIONS ====================

  static Future<List<String>> getLocations() async {
    final data = await _get('/api/locations/');

    return List<String>.from(data['locations']);
  }

  // ==================== BUSES & ROUTE FILTER ====================

  static Future<List<Map<String, dynamic>>> getBuses({
    String? origin,
    String? destination,
  }) async {
    final data = await _get(
      '/api/buses/',
      query: {
        if (origin != null) 'from': origin,
        if (destination != null) 'to': destination,
      },
    );

    return List<Map<String, dynamic>>.from(data['buses']);
  }

  // ==================== USER REGISTRATION ====================

  static Future<Map<String, dynamic>> signup({
    required String username,
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    return _post('/api/signup/', {
      'username': username.trim(),
      'first_name': firstName.trim(),
      'last_name': lastName.trim(),
      'email': email.trim(),
      'password1': password,
      'password2': confirmPassword,
    });
  }
}
