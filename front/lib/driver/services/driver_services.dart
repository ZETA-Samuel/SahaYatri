import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/driver_route.dart';
import '../models/driver_report.dart';

class DriverService extends ChangeNotifier {
  DriverService._();

  static final DriverService instance =
      DriverService._();

  final SharedPreferencesAsync _preferences =
      SharedPreferencesAsync();

  bool initialized = false;

  String crowdLevel = 'Seats available';
  int delayMinutes = 0;
  String passengerNote = '';

  String? activeRouteId;

  List<DriverRoute> routes = [
    const DriverRoute(
      id: 'route-22',
      number: '22',
      name: 'Lakeside Express',
      direction: 'Outbound',
      stops: [
        'Prithvi Chowk',
        'Srijana Chowk',
        'Zero Kilometer',
        'Hallan Chowk',
        'Lakeside',
      ],
      published: true,
    ),

    const DriverRoute(
      id: 'route-14',
      number: '14',
      name: 'Mahendrapul',
      direction: 'Outbound',
      stops: [
        'Prithvi Chowk',
        'Nayabazar',
        'Mahendrapul',
        'Chipledhunga',
      ],
      published: true,
    ),

    const DriverRoute(
      id: 'route-49',
      number: '49',
      name: 'Bagar – Birauta',
      direction: 'Inbound',
      stops: [
        'Bagar',
        'Mahendrapul',
        'Prithvi Chowk',
        'Birauta',
      ],
      published: false,
    ),
  ];

  List<DriverReport> reports = [
    DriverReport(
      id: 'LF-1042',
      title: 'Black backpack',
      type: 'Lost item',
      passenger: 'Demo passenger',
      busNumber: '22',
      route: 'Prithvi Chowk – Lakeside',
      message:
          'I left a black backpack near the rear '
          'door. Please let me know if it is found.',
      time: 'Today, 9:24 AM',
    ),

    DriverReport(
      id: 'LF-1043',
      title: 'Blue water bottle',
      type: 'Lost item',
      passenger: 'Demo passenger',
      busNumber: '22',
      route: 'Prithvi Chowk – Lakeside',
      message:
          'I left my blue water bottle on the bus.',
      time: 'Today, 8:30 AM',
    ),

    DriverReport(
      id: 'FC-1044',
      title: 'Skipped stop',
      type: 'Complaint',
      passenger: 'Demo passenger',
      busNumber: '22',
      route: 'Prithvi Chowk – Lakeside',
      message:
          'The bus passed my requested stop.',
      time: 'Yesterday',
      status: 'Open',
    ),
  ];

  DriverRoute? get currentRoute {
    for (final route in routes) {
      if (route.id == activeRouteId &&
          route.published) {
        return route;
      }
    }

    for (final route in routes) {
      if (route.published) return route;
    }

    return null;
  }

  int get unreadCount {
    return reports.where(
      (report) => report.status == 'New',
    ).length;
  }

  Future<void> initialize() async {
    if (initialized) return;

    final saved = await _preferences.getString(
      'sahayatri_driver_data',
    );

    if (saved != null) {
      final data = jsonDecode(saved)
          as Map<String, dynamic>;

      routes = (data['routes'] as List)
          .map(
            (item) => DriverRoute.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();

      reports = (data['reports'] as List)
          .map(
            (item) => DriverReport.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();

      crowdLevel =
          data['crowdLevel'] as String? ??
          'Seats available';

      delayMinutes =
          data['delayMinutes'] as int? ?? 0;

      passengerNote =
          data['passengerNote'] as String? ?? '';

      activeRouteId =
          data['activeRouteId'] as String?;
    }

    initialized = true;
    notifyListeners();
  }

  Future<void> save() async {
    await _preferences.setString(
      'sahayatri_driver_data',

      jsonEncode({
        'routes': routes
            .map((route) => route.toJson())
            .toList(),

        'reports': reports
            .map((report) => report.toJson())
            .toList(),

        'crowdLevel': crowdLevel,
        'delayMinutes': delayMinutes,
        'passengerNote': passengerNote,
        'activeRouteId': activeRouteId,
      }),
    );
  }

  Future<void> saveRoute(
    DriverRoute route,
  ) async {
    final index = routes.indexWhere(
      (item) => item.id == route.id,
    );

    if (index == -1) {
      routes.add(route);
    } else {
      routes[index] = route;
    }

    await save();
    notifyListeners();
  }

  Future<void> selectRoute(
    DriverRoute route,
  ) async {
    if (!route.published) return;

    activeRouteId = route.id;

    await save();
    notifyListeners();
  }

  Future<void> updateReport({
    required DriverReport report,
    required String status,
    required String reply,
  }) async {
    report.status = status;
    report.reply = reply;

    await save();
    notifyListeners();
  }

  Future<void> updateTrip({
    required String crowd,
    required int delay,
    required String note,
  }) async {
    crowdLevel = crowd;
    delayMinutes = delay;
    passengerNote = note;

    await save();
    notifyListeners();
  }
}