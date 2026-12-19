//AI

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../data/demo_buses.dart';
import '../models/bus_model.dart';
import '../models/location_model.dart';
import '../models/route_model.dart';

// ==========================================
// RIDE HISTORY MODEL
// ==========================================

class RideRecord {
  final BusModel bus;
  final DateTime time;

  RideRecord({
    required this.bus,
    required this.time,
  });
}

// ==========================================
// API EXCEPTION HANDLING
// ==========================================

class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

// ==========================================
// MAIN API SERVICE
// ==========================================

class ApiService {
  // ==========================================
  // BACKEND CONFIGURATION
  // ==========================================

  static const configuredBaseUrl =
      String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (configuredBaseUrl.isNotEmpty) {
      return configuredBaseUrl.replaceFirst(
        RegExp(r'/$'),
        '',
      );
    }

    if (!kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }

    return 'http://127.0.0.1:8000/api';
  }

  // ==========================================
  // HTTP GET REQUEST
  // ==========================================

  Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, String>? query,
  ]) async {
    final uri = Uri.parse(
      '$baseUrl/$path/',
    ).replace(
      queryParameters: query,
    );

    final response = await http.get(uri).timeout(
      const Duration(seconds: 10),
    );

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      throw ApiException(
        'Backend returned ${response.statusCode}.',
      );
    }

    final decoded = jsonDecode(
      utf8.decode(response.bodyBytes),
    );

    if (decoded is! Map<String, dynamic>) {
      throw const ApiException(
        'Backend returned an invalid response.',
      );
    }

    return decoded;
  }

  // ==========================================
  // FETCH BUSES FROM DJANGO
  // ==========================================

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
      throw const ApiException(
        'Backend returned no bus list.',
      );
    }

    return buses
        .whereType<Map>()
        .map(
          (bus) => Map<String, dynamic>.from(bus),
        )
        .toList();
  }

  // ==========================================
  // FETCH LOCATIONS FROM DJANGO
  // ==========================================

  Future<List<String>> fetchLocations() async {
    final data = await _get('locations');

    final locations = data['locations'];

    if (locations is! List) {
      throw const ApiException(
        'Backend returned no locations.',
      );
    }

    return locations.whereType<String>().toList();
  }

  // ==========================================
  // LOCAL SAVED BUSES
  // ==========================================

  static final List<BusModel> savedBuses = [];

  // ==========================================
  // LOCAL RIDE HISTORY
  // ==========================================

  static final List<RideRecord> history = [
    if (DemoBuses.buses.isNotEmpty)
      RideRecord(
        bus: DemoBuses.buses[0],

        time: DateTime.now().subtract(
          const Duration(days: 1),
        ),
      ),

    if (DemoBuses.buses.length > 1)
      RideRecord(
        bus: DemoBuses.buses[1],

        time: DateTime.now().subtract(
          const Duration(days: 2),
        ),
      ),
  ];

  // ==========================================
  // LOCAL REPORTS
  // ==========================================

  static final List<Map<String, String>> reports = [];

  // ==========================================
  // LOCAL NOTIFICATIONS
  // ==========================================

  static final List<String> notifications = [];

  // ==========================================
  // GET NEARBY DEMO BUSES
  // ==========================================

  static List<BusModel> getNearbyBuses() {
    return DemoBuses.buses;
  }

  // ==========================================
  // GET ROUTE BY ID
  // ==========================================

  static RouteModel getRoute(int routeId) {
    return DemoBuses.routes.firstWhere(
      (route) => route.id == routeId,
    );
  }

  // ==========================================
  // FIND BUSES BETWEEN TWO LOCATIONS
  // ==========================================

  static List<BusModel> findBuses(
    LocationModel from,
    LocationModel to,
  ) {
    return DemoBuses.buses.where((bus) {
      final route = getRoute(bus.routeId);

      final start = route.stops.indexWhere(
        (stop) => stop.id == from.id,
      );

      final end = route.stops.indexWhere(
        (stop) => stop.id == to.id,
      );

      return start >= 0 &&
          end >= 0 &&
          start != end;
    }).toList();
  }

  // ==========================================
  // GET INDIVIDUAL PASSENGER TRIP
  // ==========================================

  static RouteModel getTrip(
    BusModel bus,
    LocationModel from,
    LocationModel to,
  ) {
    final route = getRoute(bus.routeId);

    final start = route.stops.indexWhere(
      (stop) => stop.id == from.id,
    );

    final end = route.stops.indexWhere(
      (stop) => stop.id == to.id,
    );

    if (start < 0 || end < 0 || start == end) {
      throw ArgumentError('Invalid stops');
    }

    final selectedStops = start < end
        ? route.stops.sublist(start, end + 1)
        : route.stops
            .sublist(end, start + 1)
            .reversed
            .toList();

    // Approximate segment distance for demo data.

    final ratio = (start - end).abs() /
        (route.stops.length - 1);

    return RouteModel(
      id: route.id,

      routeName: route.routeName,

      origin: from,

      destination: to,

      stops: selectedStops,

      distanceKm: route.distanceKm * ratio,

      estimatedTime:
          (route.estimatedTime * ratio).ceil(),
    );
  }

  // ==========================================
  // SAVE AND REMOVE ROUTES
  // ==========================================

  static void toggleSaved(BusModel bus) {
    final index = savedBuses.indexWhere(
      (savedBus) => savedBus.id == bus.id,
    );

    if (index >= 0) {
      savedBuses.removeAt(index);
    } else {
      savedBuses.add(bus);
    }
  }

  static bool isSaved(BusModel bus) {
    return savedBuses.any(
      (savedBus) => savedBus.id == bus.id,
    );
  }

  // ==========================================
  // CONFIRM BOARDING
  // ==========================================

  static void confirmBoarding(BusModel bus) {
    history.insert(
      0,
      RideRecord(
        bus: bus,
        time: DateTime.now(),
      ),
    );

    notifications.insert(
      0,
      'Boarded bus ${bus.busNumber}',
    );

    // Local overcrowding alert

    if (bus.isOvercrowded) {
      notifications.insert(
        0,
        'Overcrowding detected on bus '
        '${bus.busNumber} near '
        '${bus.currentLocation.name}.',
      );
    }
  }

  // ==========================================
  // SUBMIT FARE COMPLAINTS AND LOST ITEMS
  // ==========================================

  static String submitReport({
    required BusModel bus,
    required String type,
    required String description,
  }) {
    final prefix = type == 'Lost item'
        ? 'LF'
        : 'FC';

    final reference =
        '$prefix-${1042 + reports.length}';

    reports.insert(
      0,
      {
        'reference': reference,

        'type': type,

        'bus': bus.busNumber,

        'vehicle_number': bus.vehicleNumber,

        'description': description,

        'time': DateTime.now().toIso8601String(),

        'recipient': type == 'Lost item'
            ? 'Driver of bus ${bus.busNumber}'
            : 'Transport authority',
      },
    );

    notifications.insert(
      0,
      '$reference saved locally.',
    );

    return reference;
  }
}