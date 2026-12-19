import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;

import 'widgets/search_card.dart';
import 'widgets/passenger_map.dart';
import 'widgets/city_selector.dart';
import 'theme/app_colors.dart';
import 'widgets/app_logo.dart';

// =====================================================
// BUS MODEL
// =====================================================

class _Bus {
  final String id;
  final String routeId;
  final String name;
  final List<String> stops;
  final int minutes;
  final String status;
  final Color color;

  const _Bus({
    required this.id,
    required this.routeId,
    required this.name,
    required this.stops,
    required this.minutes,
    required this.status,
    required this.color,
  });
}

// =====================================================
// DEMONSTRATION BUS DATA
// =====================================================

const List<_Bus> _buses = [
  _Bus(
    id: '22',
    routeId: 'route-22',
    name: 'Lakeside Express',
    stops: [
      'Prithvi Chowk',
      'Srijana Chowk',
      'Zero Kilometer',
      'Hallan Chowk',
      'Lakeside',
    ],
    minutes: 4,
    status: 'Seats available',
    color: AppColors.available,
  ),
  _Bus(
    id: '14',
    routeId: 'route-14',
    name: 'Mahendrapul',
    stops: [
      'Prithvi Chowk',
      'Nayabazar',
      'Mahendrapul',
      'Chipledhunga',
    ],
    minutes: 7,
    status: 'Moderate',
    color: AppColors.moderate,
  ),
  _Bus(
    id: '49',
    routeId: 'route-49',
    name: 'Bagar – Birauta',
    stops: [
      'Bagar',
      'Mahendrapul',
      'Prithvi Chowk',
      'Birauta',
    ],
    minutes: 11,
    status: 'Crowded',
    color: AppColors.crowded,
  ),
  _Bus(
    id: '08',
    routeId: 'route-08',
    name: 'Lakeside – Bagar',
    stops: [
      'Lakeside',
      'Hallan Chowk',
      'Zero Kilometer',
      'Srijana Chowk',
      'Mahendrapul',
      'Bagar',
    ],
    minutes: 15,
    status: 'Seats available',
    color: AppColors.available,
  ),
];

// =====================================================
// HOME PAGE
// =====================================================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<ScaffoldState> scaffoldKey =
      GlobalKey<ScaffoldState>();

  final ScrollController homeScrollController =
      ScrollController();

  final GlobalKey mapKey = GlobalKey();

  int selectedIndex = 0;

  String? origin;
  String? destination;

  _Bus? selectedBus;

  final Set<String> savedRoutes = {};

  // =====================================================
  // HARD-CODED ROUTE COORDINATES
  // =====================================================

  static const LatLng startPoint = LatLng(
    28.201496994905376,
    83.98735061876528,
  );

  static const LatLng endPoint = LatLng(
    28.191099186149366,
    83.97718424043217,
  );

  List<LatLng> routePoints = [];

  bool isLoadingRoute = false;
  bool showDemoRoute = false;

  String? routeError;

  double routeDistance = 0;
  double routeDuration = 0;

  int routeVersion = 0;

  // =====================================================
  // DISPOSE
  // =====================================================

  @override
  void dispose() {
    homeScrollController.dispose();
    super.dispose();
  }

  // =====================================================
  // NAVIGATION
  // =====================================================

  void changePage(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  void openDrawer() {
    scaffoldKey.currentState?.openDrawer();
  }

  void openPageFromDrawer(int index) {
    Navigator.pop(context);
    changePage(index);
  }

  // =====================================================
  // GET ACTUAL ROAD ROUTE FROM OSRM
  // =====================================================

  Future<void> fetchRoadRoute() async {
    if (isLoadingRoute) return;

    // Reuse previously downloaded road coordinates.
    if (routePoints.isNotEmpty) {
      setState(() {
        showDemoRoute = true;
        routeVersion++;
        routeError = null;
      });

      return;
    }

    setState(() {
      isLoadingRoute = true;
      routeError = null;
    });

    try {
      final url = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving/'
        '${startPoint.longitude},${startPoint.latitude};'
        '${endPoint.longitude},${endPoint.latitude}'
        '?overview=full&geometries=geojson&steps=false',
      );

      final response = await http.get(url).timeout(
        const Duration(seconds: 15),
      );

      if (response.statusCode != 200) {
        throw Exception('Routing server unavailable');
      }

      final data = jsonDecode(response.body);

      if (data['code'] != 'Ok' ||
          (data['routes'] as List).isEmpty) {
        throw Exception('No road route found');
      }

      final route = data['routes'][0];

      final coordinates =
          route['geometry']['coordinates'] as List;

      final points = coordinates.map<LatLng>((point) {
        return LatLng(
          (point[1] as num).toDouble(),
          (point[0] as num).toDouble(),
        );
      }).toList();

      if (points.length < 2) {
        throw Exception('Invalid route coordinates');
      }

      if (!mounted) return;

      setState(() {
        routePoints = points;

        routeDistance =
            (route['distance'] as num).toDouble() / 1000;

        routeDuration =
            (route['duration'] as num).toDouble() / 60;

        routeVersion++;
        routeError = null;
      });
    } catch (e) {
      debugPrint('Route error: $e');

      if (!mounted) return;

      setState(() {
        routeError =
            'Unable to load route. Check your internet connection.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoadingRoute = false;
        });
      }
    }
  }

  // =====================================================
  // FIND ROUTE BUTTON
  // =====================================================

  void findRoute(String from, String to) {
    FocusScope.of(context).unfocus();

    setState(() {
      origin = from;
      destination = to;

      selectedBus = null;

      // Remain on the home page.
      selectedIndex = 0;

      showDemoRoute = true;
    });

    // Always use the fixed coordinates.
    fetchRoadRoute();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final mapContext = mapKey.currentContext;

      if (mapContext != null) {
        Scrollable.ensureVisible(
          mapContext,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
          alignment: 0.1,
        );
      }
    });
  }

  // =====================================================
  // CLEAR ROUTE
  // =====================================================

  void clearSelectedRoute() {
    setState(() {
      selectedBus = null;

      showDemoRoute = false;

      origin = null;
      destination = null;

      routeError = null;
    });
  }

  // =====================================================
  // ROAD MAP
  // =====================================================

  Widget buildRoadMap(double height) {
    return Container(
      height: height,
      width: double.infinity,

      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),

      clipBehavior: Clip.antiAlias,

      child: Stack(
        children: [
          // OPENSTREETMAP

          FlutterMap(
            key: ValueKey(routeVersion),

            options: MapOptions(
              initialCenter: const LatLng(
                28.196298,
                83.982267,
              ),

              initialZoom: 14.5,

              initialCameraFit: routePoints.isNotEmpty
                  ? CameraFit.bounds(
                      bounds: LatLngBounds.fromPoints([
                        ...routePoints,
                        startPoint,
                        endPoint,
                      ]),
                      padding: const EdgeInsets.fromLTRB(
                        45,
                        65,
                        45,
                        55,
                      ),
                    )
                  : null,

              minZoom: 5,
              maxZoom: 19,
            ),

            children: [
              // MAP TILES

              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',

                userAgentPackageName:
                    'com.sahayatri.passenger',

                maxNativeZoom: 19,
              ),

              // ROAD PATH

              if (routePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: routePoints,

                      strokeWidth: 6,

                      color: const Color(0xFF2563EB),

                      borderStrokeWidth: 2,

                      borderColor: Colors.white,
                    ),
                  ],
                ),

              // START AND END MARKERS

              MarkerLayer(
                markers: [
                  Marker(
                    point: startPoint,

                    width: 36,
                    height: 36,

                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.green,

                        shape: BoxShape.circle,

                        border: Border.all(
                          color: Colors.white,
                          width: 4,
                        ),

                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 5,
                          ),
                        ],
                      ),

                      child: const Icon(
                        Icons.trip_origin,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),

                  Marker(
                    point: endPoint,

                    width: 46,
                    height: 46,

                    alignment: Alignment.topCenter,

                    child: const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 46,
                    ),
                  ),
                ],
              ),

              // MAP ATTRIBUTION

              const Align(
                alignment: Alignment.bottomRight,

                child: ColoredBox(
                  color: Colors.white,

                  child: Padding(
                    padding: EdgeInsets.all(4),

                    child: Text(
                      '© OpenStreetMap contributors · OSRM',

                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // DEMO LABEL

          Positioned(
            top: 12,
            left: 12,

            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),

              decoration: BoxDecoration(
                color: AppColors.primary,

                borderRadius: BorderRadius.circular(12),
              ),

              child: const Text(
                'Demo route',

                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ),

          // CLOSE ROUTE BUTTON

          Positioned(
            top: 12,
            right: 12,

            child: Material(
              color: Colors.white,

              elevation: 3,

              shape: const CircleBorder(),

              child: IconButton(
                onPressed: clearSelectedRoute,

                icon: const Icon(
                  Icons.close,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),

          // LOADING INDICATOR

          if (isLoadingRoute)
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: Colors.white,

                  borderRadius: BorderRadius.circular(16),
                ),

                child: const Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    CircularProgressIndicator(
                      color: AppColors.primary,
                    ),

                    SizedBox(height: 12),

                    Text('Finding road route...'),
                  ],
                ),
              ),
            ),

          // ERROR AND RETRY BUTTON

          if (routeError != null && !isLoadingRoute)
            Center(
              child: Container(
                margin: const EdgeInsets.all(30),

                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: Colors.white,

                  borderRadius: BorderRadius.circular(16),
                ),

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    const Icon(
                      Icons.wifi_off,
                      size: 36,
                      color: AppColors.primary,
                    ),

                    const SizedBox(height: 10),

                    Text(
                      routeError!,
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 10),

                    FilledButton(
                      onPressed: fetchRoadRoute,

                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // =====================================================
  // ROUTE DISTANCE AND TRAVEL TIME
  // =====================================================

  Widget routeInformation() {
    return Container(
      margin: const EdgeInsets.only(top: 12),

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: AppColors.surface,

        borderRadius: BorderRadius.circular(18),
      ),

      child: Row(
        children: [
          const Icon(
            Icons.route,
            color: AppColors.primary,
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Text(
              '${routeDistance.toStringAsFixed(2)} km',

              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),

          const Icon(
            Icons.access_time_rounded,
            color: AppColors.primary,
          ),

          const SizedBox(width: 8),

          Text(
            '~${routeDuration.ceil()} min',

            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // BUS ROUTE FILTERING
  // =====================================================

  String normalizeStop(String name) {
    final value = name.trim().toLowerCase();

    if (value == 'mahendrapul' ||
        value == 'mahendrapool') {
      return 'mahendrapul';
    }

    return value;
  }

  List<_Bus> get matchingRoutes {
    if (origin == null || destination == null) {
      return _buses;
    }

    return _buses.where((bus) {
      final stops = bus.stops.map(normalizeStop).toList();

      final start = stops.indexOf(
        normalizeStop(origin!),
      );

      final end = stops.indexOf(
        normalizeStop(destination!),
      );

      return start >= 0 && end > start;
    }).toList();
  }

  void showAllRoutes() {
    setState(() {
      origin = null;
      destination = null;

      selectedIndex = 1;
    });
  }

  // =====================================================
  // SHOW BUS ON ORIGINAL PASSENGER MAP
  // =====================================================

  void showBusOnMap(_Bus bus) {
    setState(() {
      selectedBus = bus;

      showDemoRoute = false;

      selectedIndex = 0;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final mapContext = mapKey.currentContext;

      if (mapContext != null) {
        Scrollable.ensureVisible(
          mapContext,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  // =====================================================
  // SAVED ROUTES
  // =====================================================

  void toggleSavedRoute(_Bus bus) {
    final alreadySaved = savedRoutes.contains(bus.id);

    setState(() {
      if (alreadySaved) {
        savedRoutes.remove(bus.id);
      } else {
        savedRoutes.add(bus.id);
      }
    });

    showMessage(
      alreadySaved
          ? 'Route removed from saved routes.'
          : 'Route saved successfully.',
    );
  }

  // =====================================================
  // SNACKBAR
  // =====================================================

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),

          behavior: SnackBarBehavior.floating,

          backgroundColor: AppColors.primary,

          duration: const Duration(seconds: 2),
        ),
      );
  }

  // =====================================================
  // SECTION HEADING
  // =====================================================

  Widget sectionHeading({
    required String title,
    String? action,
    VoidCallback? onPressed,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,

            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: AppColors.primary,
            ),
          ),
        ),

        if (action != null)
          TextButton(
            onPressed: onPressed,

            child: Row(
              mainAxisSize: MainAxisSize.min,

              children: [
                Text(
                  action,

                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),

                const Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
      ],
    );
  }

  // =====================================================
  // BUS NUMBER BADGE
  // =====================================================

  Widget busNumber(String number) {
    return Container(
      width: 48,
      height: 46,

      alignment: Alignment.center,

      decoration: BoxDecoration(
        color: AppColors.accent,

        borderRadius: BorderRadius.circular(13),
      ),

      child: Text(
        number,

        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w800,
          fontSize: 18,
        ),
      ),
    );
  }

  // =====================================================
  // CROWD INDICATOR
  // =====================================================

  Widget crowdIndicator(_Bus bus) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,

          decoration: BoxDecoration(
            color: bus.color,
            shape: BoxShape.circle,
          ),
        ),

        const SizedBox(width: 6),

        Flexible(
          child: Text(
            bus.status,

            maxLines: 1,
            overflow: TextOverflow.ellipsis,

            style: const TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
            ),
          ),
        ),
      ],
    );
  }

  // =====================================================
  // BUS LIST ITEM
  // =====================================================

  Widget busItem(_Bus bus) {
    return InkWell(
      onTap: () => showBusDetails(bus),

      borderRadius: BorderRadius.circular(16),

      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),

        child: Row(
          children: [
            busNumber(bus.id),

            const SizedBox(width: 13),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Text(
                    bus.name,

                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),

                  const SizedBox(height: 5),

                  crowdIndicator(bus),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Column(
              crossAxisAlignment:
                  CrossAxisAlignment.end,

              children: [
                Text(
                  '${bus.minutes} min',

                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(height: 4),

                const Text(
                  'Demo ETA',

                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // BUS LIST
  // =====================================================

  Widget busList(List<_Bus> buses) {
    return Material(
      color: AppColors.surface,

      borderRadius: BorderRadius.circular(20),

      clipBehavior: Clip.antiAlias,

      child: Column(
        children: [
          for (int i = 0; i < buses.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
              ),

            busItem(buses[i]),
          ],
        ],
      ),
    );
  }

  // =====================================================
  // BUS DETAILS BOTTOM SHEET
  // =====================================================

  void showBusDetails(_Bus bus) {
    showModalBottomSheet(
      context: context,

      isScrollControlled: true,

      backgroundColor: AppColors.surface,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),

      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,

                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,

                      borderRadius:
                          BorderRadius.circular(20),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    busNumber(bus.id),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [
                          Text(
                            bus.name,

                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),

                          const SizedBox(height: 5),

                          crowdIndicator(bus),
                        ],
                      ),
                    ),

                    IconButton(
                      onPressed: () {
                        Navigator.pop(sheetContext);

                        toggleSavedRoute(bus);
                      },

                      icon: Icon(
                        savedRoutes.contains(bus.id)
                            ? Icons.bookmark
                            : Icons.bookmark_border,

                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.all(16),

                  decoration: BoxDecoration(
                    color: AppColors.accent,

                    borderRadius:
                        BorderRadius.circular(16),
                  ),

                  child: Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        color: AppColors.primary,
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Text(
                          'Demo arrival in ${bus.minutes} minutes',

                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'Route stops',

                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(height: 14),

                for (int i = 0; i < bus.stops.length; i++)
                  Padding(
                    padding:
                        const EdgeInsets.only(bottom: 14),

                    child: Row(
                      children: [
                        Icon(
                          i == 0
                              ? Icons.trip_origin
                              : i == bus.stops.length - 1
                                  ? Icons.location_on
                                  : Icons.circle_outlined,

                          size: 20,
                          color: AppColors.primary,
                        ),

                        const SizedBox(width: 14),

                        Expanded(
                          child: Text(
                            bus.stops[i],

                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 14),

                SizedBox(
                  width: double.infinity,

                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,

                      foregroundColor: Colors.white,

                      minimumSize: const Size(0, 52),

                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(14),
                      ),
                    ),

                    onPressed: () {
                      Navigator.pop(sheetContext);

                      showBusOnMap(bus);
                    },

                    icon: const Icon(Icons.map_outlined),

                    label: const Text(
                      'View route on map',
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // =====================================================
  // SELECTED BUS CARD
  // =====================================================

  Widget selectedRouteCard(_Bus bus) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: AppColors.surface,

        borderRadius: BorderRadius.circular(16),
      ),

      child: Row(
        children: [
          busNumber(bus.id),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  bus.name,

                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  '${bus.stops.length} stops',

                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: clearSelectedRoute,

            icon: const Icon(
              Icons.close,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // HOME SCREEN
  // =====================================================

  Widget homeScreen() {
    final screenHeight =
        MediaQuery.sizeOf(context).height;

    final mapHeight = (screenHeight * 0.43)
        .clamp(300.0, 480.0)
        .toDouble();

    return SingleChildScrollView(
      controller: homeScrollController,

      padding: const EdgeInsets.fromLTRB(
        16,
        4,
        16,
        24,
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.stretch,

        children: [
          const Text(
            'Where to?',

            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.7,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(height: 14),

          // SEARCH CARD

          SearchCard(
            onFind: (from, to, position) {
              findRoute(from, to);
            },
          ),

          const SizedBox(height: 16),

          if (selectedBus != null)
            selectedRouteCard(selectedBus!),

          // INTERACTIVE MAP

          Container(
            key: mapKey,

            child: showDemoRoute
                ? buildRoadMap(mapHeight)
                : PassengerMap(
                    key: ValueKey(
                      selectedBus?.routeId ?? 'all-buses',
                    ),

                    height: mapHeight,

                    routeId: selectedBus?.routeId,

                    stops: selectedBus?.stops ??
                        const <String>[],
                  ),
          ),

          // ROUTE INFORMATION

          if (showDemoRoute &&
              routePoints.isNotEmpty &&
              !isLoadingRoute)
            routeInformation(),

          const SizedBox(height: 16),

          // NEARBY BUSES

          sectionHeading(
            title: 'Nearby buses',
            action: 'View all',
            onPressed: showAllRoutes,
          ),

          const SizedBox(height: 4),

          const Text(
            'Demo routes, crowd levels and arrival times',

            style: TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
            ),
          ),

          const SizedBox(height: 10),

          busList(
            _buses.take(3).toList(),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // ROUTES SCREEN
  // =====================================================

  Widget routesScreen() {
    final results = matchingRoutes;

    return ListView(
      padding: const EdgeInsets.all(18),

      children: [
        const Text(
          'Routes',

          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Explore available bus routes.',

          style: TextStyle(
            fontSize: 14,
            color: AppColors.secondaryText,
          ),
        ),

        const SizedBox(height: 22),

        if (origin != null &&
            destination != null) ...[
          Container(
            padding: const EdgeInsets.all(18),

            decoration: BoxDecoration(
              color: AppColors.surface,

              borderRadius:
                  BorderRadius.circular(18),
            ),

            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.trip_origin,
                      color: AppColors.primary,
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Text(
                        origin!,

                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const Divider(height: 30),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: AppColors.primary,
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Text(
                        destination!,

                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              TextButton(
                onPressed: () => changePage(0),

                child: const Text('Edit trip'),
              ),

              const Spacer(),

              TextButton(
                onPressed: showAllRoutes,

                child: const Text('Show all routes'),
              ),
            ],
          ),

          const SizedBox(height: 12),
        ],

        if (results.isEmpty)
          Column(
            children: [
              const SizedBox(height: 50),

              const Icon(
                Icons.search_off_rounded,
                size: 64,
                color: AppColors.secondaryText,
              ),

              const SizedBox(height: 15),

              const Text(
                'No direct bus route found',

                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 18),

              FilledButton(
                onPressed: showAllRoutes,

                child: const Text('Show all routes'),
              ),
            ],
          )
        else ...[
          Text(
            '${results.length} demo routes available',

            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(height: 14),

          busList(results),
        ],
      ],
    );
  }

  // =====================================================
  // SAVED ROUTES
  // =====================================================

  Widget savedScreen() {
    final saved = _buses
        .where((bus) => savedRoutes.contains(bus.id))
        .toList();

    return ListView(
      padding: const EdgeInsets.all(18),

      children: [
        const Text(
          'Saved routes',

          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Quick access to your favourite routes.',

          style: TextStyle(
            fontSize: 14,
            color: AppColors.secondaryText,
          ),
        ),

        const SizedBox(height: 24),

        if (saved.isEmpty)
          Column(
            children: [
              const SizedBox(height: 80),

              Container(
                padding: const EdgeInsets.all(24),

                decoration: const BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                ),

                child: const Icon(
                  Icons.bookmark_border_rounded,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'No saved routes yet',

                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Open a bus route and tap the '
                'bookmark icon to save it.',

                textAlign: TextAlign.center,

                style: TextStyle(
                  color: AppColors.secondaryText,
                ),
              ),

              const SizedBox(height: 22),

              FilledButton(
                onPressed: showAllRoutes,

                child: const Text('Explore routes'),
              ),
            ],
          )
        else
          busList(saved),
      ],
    );
  }

  // =====================================================
  // SIDEBAR
  // =====================================================

  Widget passengerDrawer() {
    return Drawer(
      backgroundColor: AppColors.surface,

      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),

          children: [
            Container(
              padding: const EdgeInsets.all(22),

              decoration: BoxDecoration(
                color: AppColors.accent,

                borderRadius: BorderRadius.circular(20),
              ),

              child: const Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  CircleAvatar(
                    radius: 28,

                    backgroundColor: AppColors.primary,

                    child: Icon(
                      Icons.person_outline,
                      size: 32,
                      color: Colors.white,
                    ),
                  ),

                  SizedBox(height: 16),

                  Text(
                    'Passenger',

                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),

                  SizedBox(height: 4),

                  Text(
                    'SahaYatri',

                    style: TextStyle(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            ListTile(
              leading: const Icon(Icons.home_outlined),

              title: const Text('Home'),

              selected: selectedIndex == 0,

              onTap: () => openPageFromDrawer(0),
            ),

            ListTile(
              leading: const Icon(
                Icons.directions_bus_outlined,
              ),

              title: const Text('Bus routes'),

              selected: selectedIndex == 1,

              onTap: () {
                Navigator.pop(context);
                showAllRoutes();
              },
            ),

            ListTile(
              leading: const Icon(Icons.bookmark_border),

              title: const Text('Saved routes'),

              selected: selectedIndex == 2,

              onTap: () => openPageFromDrawer(2),
            ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.info_outline),

              title: const Text('About SahaYatri'),

              onTap: () {
                Navigator.pop(context);

                showAboutDialog(
                  context: context,

                  applicationName: 'SahaYatri',

                  applicationVersion: '1.0.0',

                  children: const [
                    Text(
                      'A public transportation companion '
                      'for finding routes, tracking buses '
                      'and checking crowd availability.',
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // APP BAR
  // =====================================================

  PreferredSizeWidget buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.background,

      elevation: 0,
      scrolledUnderElevation: 0,

      toolbarHeight: 65,

      titleSpacing: 0,

      centerTitle: false,

      leading: IconButton(
        onPressed: openDrawer,

        tooltip: 'Open menu',

        icon: const Icon(
          Icons.menu_rounded,
          size: 30,
          color: AppColors.primary,
        ),
      ),

      title: const Text(
        'sahayatri.',

        style: TextStyle(
          fontSize: 27,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
          color: AppColors.primary,
        ),
      ),

      actions: const [
        CitySelector(),
        SizedBox(width: 8),
      ],
    );
  }

  // =====================================================
  // BOTTOM NAVIGATION
  // =====================================================

 Widget buildBottomNavigation() {
  return NavigationBar(
    backgroundColor: AppColors.surface,

    indicatorColor: AppColors.accent,

    elevation: 0,

    height: 72,

    selectedIndex: selectedIndex,

    onDestinationSelected: changePage,

    labelBehavior:
        NavigationDestinationLabelBehavior.alwaysShow,

    destinations: const [
      // HOME

      NavigationDestination(
        icon: Icon(
          Icons.home_outlined,
          size: 28,
          color: AppColors.primary,
        ),

        selectedIcon: Icon(
          Icons.home_rounded,
          size: 28,
          color: AppColors.primary,
        ),

        label: 'Home',
      ),

      // ROUTES

      NavigationDestination(
        icon: Icon(
          Icons.directions_bus_outlined,
          size: 27,
          color: AppColors.primary,
        ),

        selectedIcon: Icon(
          Icons.directions_bus_rounded,
          size: 27,
          color: AppColors.primary,
        ),

        label: 'Routes',
      ),

      // SAVED

      NavigationDestination(
        icon: Icon(
          Icons.bookmark_border_rounded,
          size: 27,
          color: AppColors.primary,
        ),

        selectedIcon: Icon(
          Icons.bookmark_rounded,
          size: 27,
          color: AppColors.primary,
        ),

        label: 'Saved',
      ),
    ],
  );
}

  // =====================================================
  // MAIN BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,

      backgroundColor: AppColors.background,

      drawer: passengerDrawer(),

      PreferredSizeWidget buildAppBar() {
  return AppBar(
    backgroundColor: AppColors.background,

    elevation: 0,
    scrolledUnderElevation: 0,

    toolbarHeight: 70,

    titleSpacing: 0,

    centerTitle: false,

    leading: IconButton(
      onPressed: openDrawer,

      tooltip: 'Open menu',

      icon: const Icon(
        Icons.menu_rounded,
        size: 29,
        color: AppColors.primary,
      ),
    ),

    title: const AppLogo(
      logoSize: 38,
      fontSize: 25,
      vertical: false,
      showTagline: false,
    ),

    actions: const [
      CitySelector(),

      SizedBox(width: 10),
    ],
  );
}

      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,

          children: [
            homeScreen(),
            routesScreen(),
            savedScreen(),
          ],
        ),
      ),

      bottomNavigationBar:
          buildBottomNavigation(),
    );
  }
}