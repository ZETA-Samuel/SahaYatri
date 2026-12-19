//AI

import '../data/demo_buses.dart';
import '../models/bus_model.dart';
import '../models/location_model.dart';
import '../models/route_model.dart';

class RideRecord {
  final BusModel bus;
  final DateTime time;

  RideRecord({
    required this.bus,
    required this.time,
  });
}

class ApiService {
  static final List<BusModel> savedBuses = [];

  static final List<RideRecord> history = [
    RideRecord(
      bus: DemoBuses.buses[0],
      time: DateTime.now().subtract(
        const Duration(days: 1),
      ),
    ),

    RideRecord(
      bus: DemoBuses.buses[1],
      time: DateTime.now().subtract(
        const Duration(days: 2),
      ),
    ),
  ];

  static final List<Map<String, String>> reports = [];

  static final List<String> notifications = [];

  static List<BusModel> getNearbyBuses() {
    return DemoBuses.buses;
  }

  static RouteModel getRoute(int routeId) {
    return DemoBuses.routes.firstWhere(
      (route) => route.id == routeId,
    );
  }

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

    // Approximate segment distance for the demo.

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

  static void toggleSaved(BusModel bus) {
    if (savedBuses.contains(bus)) {
      savedBuses.remove(bus);
    } else {
      savedBuses.add(bus);
    }
  }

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

    if (bus.isOvercrowded) {
      notifications.insert(
        0,
        'Overcrowding detected on bus '
        '${bus.busNumber} near '
        '${bus.currentLocation.name}.',
      );
    }
  }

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

    reports.insert(0, {
      'reference': reference,
      'type': type,
      'bus': bus.busNumber,
      'description': description,
      'recipient': type == 'Lost item'
          ? 'Driver of bus ${bus.busNumber}'
          : 'Transport authority',
    });

    notifications.insert(
      0,
      '$reference saved locally.',
    );

    return reference;
  }
}