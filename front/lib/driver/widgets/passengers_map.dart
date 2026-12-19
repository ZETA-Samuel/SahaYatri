import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../map/map_config.dart';
import '../../map/location_service.dart';
import '../../map/vehicle_location.dart';
import '../../map/vehicle_api_service.dart';

class PassengerMap extends StatefulWidget {
  final double height;
  final String? routeId;
  final List<String> stops;

  const PassengerMap({
    super.key,
    this.height = 420,
    this.routeId,
    this.stops = const [],
  });

  @override
  State<PassengerMap> createState() =>
      _PassengerMapState();
}

class _PassengerMapState extends State<PassengerMap>
    with WidgetsBindingObserver {
  // COLORS

  static const navy = Color(0xFF0C1D35);
  static const cream = Color(0xFFF3F0EC);
  static const lightBlue = Color(0xFFD4E3F3);

  static const available = Color(0xFF42B883);
  static const moderate = Color(0xFFEAB308);
  static const crowded = Color(0xFFC93648);

  // CONTROLLERS

  final MapController mapController =
      MapController();

  final VehicleApiService vehicleService =
      VehicleApiService();

  StreamSubscription<Position>? locationSubscription;

  Timer? vehicleTimer;

  // MAP DATA

  LatLng? userLocation;

  List<VehicleLocation> vehicles = [];

  String? packageName;

  String? locationError;

  bool mapReady = false;

  bool loadingLocation = false;

  bool fetchingVehicles = false;

  bool followUser = false;

  bool networkError = false;

  bool foreground = true;

  int locationSession = 0;

  int routeSession = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    loadPackageName();

    startVehicleUpdates();
  }

  // GET APPLICATION PACKAGE NAME

  Future<void> loadPackageName() async {
    try {
      final info = await PackageInfo.fromPlatform();

      if (!mounted) return;

      setState(() {
        packageName = info.packageName;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        packageName = 'SahaYatriPassenger';
      });
    }
  }

  // HANDLE ROUTE CHANGES

  @override
  void didUpdateWidget(
    covariant PassengerMap oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.routeId != widget.routeId ||
        oldWidget.stops.join('|') !=
            widget.stops.join('|')) {
      routeSession++;

      vehicles = [];
      followUser = false;
      networkError = false;

      startVehicleUpdates();

      WidgetsBinding.instance.addPostFrameCallback(
        (_) {
          if (mounted && mapReady) {
            showRoute();
          }
        },
      );
    }
  }

  // HANDLE APP LIFECYCLE

  @override
  void didChangeAppLifecycleState(
    AppLifecycleState state,
  ) {
    if (state == AppLifecycleState.resumed) {
      foreground = true;

      startVehicleUpdates();
    }

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      foreground = false;

      vehicleTimer?.cancel();

      stopLocation();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    locationSession++;
    routeSession++;

    locationSubscription?.cancel();
    vehicleTimer?.cancel();

    vehicleService.dispose();
    mapController.dispose();

    super.dispose();
  }

  // REAL-TIME PHONE LOCATION

  Future<void> getUserLocation() async {
    if (loadingLocation) return;

    if (userLocation != null &&
        locationSubscription != null) {
      followUser = true;

      if (mapReady) {
        mapController.move(userLocation!, 16);
      }

      return;
    }

    final session = ++locationSession;

    setState(() {
      loadingLocation = true;
      locationError = null;
    });

    try {
      final position =
          await LocationService.getCurrentLocation();

      if (!mounted ||
          session != locationSession ||
          !foreground) {
        return;
      }

      final point = LatLng(
        position.latitude,
        position.longitude,
      );

      setState(() {
        userLocation = point;
        followUser = true;
      });

      if (mapReady) {
        mapController.move(point, 16);
      }

      await locationSubscription?.cancel();

      if (!mounted ||
          session != locationSession ||
          !foreground) {
        return;
      }

      locationSubscription =
          LocationService.positionStream().listen(
        (position) {
          if (!mounted ||
              session != locationSession) {
            return;
          }

          final newPosition = LatLng(
            position.latitude,
            position.longitude,
          );

          setState(() {
            userLocation = newPosition;
          });

          if (followUser && mapReady) {
            mapController.move(
              newPosition,
              mapController.camera.zoom,
            );
          }
        },

        onError: (Object error) {
          if (!mounted ||
              session != locationSession) {
            return;
          }

          stopLocation();

          setState(() {
            locationError = error.toString();
          });
        },
      );
    } catch (error) {
      if (!mounted ||
          session != locationSession) {
        return;
      }

      setState(() {
        locationError = error.toString();
      });
    } finally {
      if (mounted &&
          session == locationSession) {
        setState(() {
          loadingLocation = false;
        });
      }
    }
  }

  // STOP LOCATION TRACKING

  void stopLocation() {
    locationSession++;

    locationSubscription?.cancel();
    locationSubscription = null;

    if (!mounted) return;

    setState(() {
      userLocation = null;
      followUser = false;
      loadingLocation = false;
    });
  }

  // DJANGO VEHICLE TRACKING

  void startVehicleUpdates() {
    vehicleTimer?.cancel();

    if (!vehicleService.isConfigured ||
        !foreground) {
      return;
    }

    fetchVehicles();

    vehicleTimer = Timer.periodic(
      MapConfig.refreshInterval,

      (_) {
        fetchVehicles();
      },
    );
  }

  Future<void> fetchVehicles() async {
    if (fetchingVehicles ||
        !foreground ||
        !vehicleService.isConfigured) {
      return;
    }

    fetchingVehicles = true;

    final session = routeSession;

    try {
      final result =
          await vehicleService.getVehicles(
        routeId: widget.routeId,
      );

      if (!mounted || session != routeSession) {
        return;
      }

      setState(() {
        vehicles = result;
        networkError = false;
      });
    } catch (_) {
      if (!mounted || session != routeSession) {
        return;
      }

      setState(() {
        networkError = true;
      });
    } finally {
      fetchingVehicles = false;
    }
  }

  // CROWD INDICATOR COLOR

  Color crowdColor(String level) {
    switch (level.toLowerCase().trim()) {
      case 'seats available':
      case 'available':
      case 'low':
        return available;

      case 'standing room':
      case 'moderate':
      case 'medium':
        return moderate;

      case 'at capacity':
      case 'crowded':
      case 'high':
      case 'full':
        return crowded;

      default:
        return Colors.grey;
    }
  }

  // ROUTE COORDINATES

  List<LatLng> get routePoints {
    return widget.stops
        .map(MapConfig.findStop)
        .whereType<LatLng>()
        .toList();
  }

  // SHOW FULL ROUTE

  void showRoute() {
    if (!mapReady) return;

    final points = routePoints;

    followUser = false;

    if (points.isEmpty) {
      mapController.move(
        MapConfig.pokharaCenter,
        MapConfig.initialZoom,
      );

      return;
    }

    if (points.length == 1 ||
        points.every((p) => p == points.first)) {
      mapController.move(points.first, 15);
      return;
    }

    mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(points),

        padding: const EdgeInsets.fromLTRB(
          45,
          65,
          65,
          55,
        ),

        maxZoom: 16,
      ),
    );
  }

  // BUS STOP MARKERS

  List<Marker> buildStopMarkers() {
    final markers = <Marker>[];

    final stopNames = widget.stops.isEmpty
        ? MapConfig.stopCoordinates.keys.toList()
        : widget.stops;

    for (final name in stopNames) {
      final point = MapConfig.findStop(name);

      if (point == null) continue;

      markers.add(
        Marker(
          point: point,

          width: 30,
          height: 30,

          child: GestureDetector(
            onTap: () {
              showStopDetails(name, point);
            },

            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,

                shape: BoxShape.circle,

                border: Border.all(
                  color: navy,
                  width: 2,
                ),

                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                  ),
                ],
              ),

              child: const Icon(
                Icons.directions_bus_outlined,
                size: 17,
                color: navy,
              ),
            ),
          ),
        ),
      );
    }

    return markers;
  }

  // USER LOCATION MARKER

  Marker buildUserMarker() {
    return Marker(
      point: userLocation!,

      width: 58,
      height: 58,

      child: Container(
        alignment: Alignment.center,

        decoration: const BoxDecoration(
          color: Color(0x333B82F6),
          shape: BoxShape.circle,
        ),

        child: Container(
          width: 22,
          height: 22,

          decoration: BoxDecoration(
            color: const Color(0xFF2979FF),

            shape: BoxShape.circle,

            border: Border.all(
              color: Colors.white,
              width: 3,
            ),

            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 5,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // LIVE BUS MARKERS

  List<Marker> buildBusMarkers() {
    return vehicles.map((vehicle) {
      return Marker(
        point: vehicle.coordinates,

        width: 76,
        height: 40,

        child: GestureDetector(
          onTap: () {
            showBusDetails(vehicle);
          },

          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 5,
              vertical: 5,
            ),

            decoration: BoxDecoration(
              color: vehicle.isStale
                  ? Colors.grey
                  : navy,

              borderRadius:
                  BorderRadius.circular(12),

              border: Border.all(
                color: Colors.white,
                width: 2,
              ),

              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 5,
                  offset: Offset(0, 2),
                ),
              ],
            ),

            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment.center,

              children: [
                const Icon(
                  Icons.directions_bus,
                  size: 16,
                  color: Colors.white,
                ),

                const SizedBox(width: 4),

                Flexible(
                  child: Text(
                    vehicle.busNumber,

                    maxLines: 1,

                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),

                const SizedBox(width: 4),

                Container(
                  width: 8,
                  height: 8,

                  decoration: BoxDecoration(
                    shape: BoxShape.circle,

                    color: vehicle.isStale
                        ? Colors.white54
                        : crowdColor(
                            vehicle.crowdLevel,
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }

  // BUS DETAILS POPUP

  void showBusDetails(
    VehicleLocation vehicle,
  ) {
    final distance = userLocation == null
        ? null
        : Geolocator.distanceBetween(
            userLocation!.latitude,
            userLocation!.longitude,
            vehicle.latitude,
            vehicle.longitude,
          );

    showModalBottomSheet(
      context: context,

      backgroundColor: cream,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(26),
        ),
      ),

      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Center(
                  child: Container(
                    height: 4,
                    width: 45,

                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,

                      borderRadius:
                          BorderRadius.circular(20),
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                Row(
                  children: [
                    Container(
                      padding:
                          const EdgeInsets.all(15),

                      decoration: BoxDecoration(
                        color: lightBlue,

                        borderRadius:
                            BorderRadius.circular(16),
                      ),

                      child: const Icon(
                        Icons.directions_bus,
                        color: navy,
                        size: 30,
                      ),
                    ),

                    const SizedBox(width: 15),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [
                          Text(
                            'Bus ${vehicle.busNumber}',

                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight:
                                  FontWeight.w800,
                              color: navy,
                            ),
                          ),

                          Text(
                            vehicle.isStale
                                ? 'Last known location'
                                : 'Recently updated',

                            style: const TextStyle(
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                informationRow(
                  Icons.people_outline,
                  'Crowd level',
                  vehicle.crowdLevel,
                ),

                const SizedBox(height: 18),

                informationRow(
                  Icons.speed,
                  'Speed',
                  '${vehicle.speed.toStringAsFixed(1)} km/h',
                ),

                const SizedBox(height: 18),

                if (distance != null)
                  informationRow(
                    Icons.near_me_outlined,

                    'Straight-line distance',

                    distance < 1000
                        ? '${distance.round()} m'
                        : '${(distance / 1000).toStringAsFixed(2)} km',
                  ),

                const SizedBox(height: 18),

                informationRow(
                  Icons.access_time,
                  'Last update',
                  vehicle.updatedAt
                      .toLocal()
                      .toString()
                      .split('.')
                      .first,
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,

                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: navy,

                      minimumSize:
                          const Size(0, 50),
                    ),

                    onPressed: () {
                      Navigator.pop(context);

                      followUser = false;

                      if (mapReady && mounted) {
                        mapController.move(
                          vehicle.coordinates,
                          16,
                        );
                      }
                    },

                    icon: const Icon(
                      Icons.location_on_outlined,
                    ),

                    label: const Text(
                      'Show bus on map',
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

  // STOP DETAILS POPUP

  void showStopDetails(
    String name,
    LatLng point,
  ) {
    final distance = userLocation == null
        ? null
        : Geolocator.distanceBetween(
            userLocation!.latitude,
            userLocation!.longitude,
            point.latitude,
            point.longitude,
          );

    showModalBottomSheet(
      context: context,

      backgroundColor: cream,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(26),
        ),
      ),

      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                const Icon(
                  Icons.directions_bus_outlined,
                  color: navy,
                  size: 36,
                ),

                const SizedBox(height: 14),

                Text(
                  name,

                  style: const TextStyle(
                    color: navy,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Bus stop · Approximate demo location',
                ),

                const SizedBox(height: 14),

                if (distance != null)
                  Text(
                    'Straight-line distance: '
                    '${(distance / 1000).toStringAsFixed(2)} km',
                  ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,

                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: navy,
                      minimumSize:
                          const Size(0, 48),
                    ),

                    onPressed: () {
                      Navigator.pop(context);

                      followUser = false;

                      if (mapReady && mounted) {
                        mapController.move(point, 17);
                      }
                    },

                    child: const Text(
                      'View stop on map',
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

  // INFORMATION ROW

  Widget informationRow(
    IconData icon,
    String title,
    String value,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          color: navy,
          size: 22,
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Text(
            title,

            style: const TextStyle(
              color: navy,
              fontSize: 14,
            ),
          ),
        ),

        Flexible(
          child: Text(
            value,

            textAlign: TextAlign.right,

            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: navy,
            ),
          ),
        ),
      ],
    );
  }

  // MAP BUTTONS

  Widget mapButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Container(
      height: 42,
      width: 42,

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(12),

        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),

      child: IconButton(
        tooltip: tooltip,
        padding: EdgeInsets.zero,

        onPressed: onPressed,

        icon: Icon(
          icon,
          size: 22,
          color: navy,
        ),
      ),
    );
  }

  // ZOOM FUNCTION

  void changeZoom(double amount) {
    if (!mapReady) return;

    final camera = mapController.camera;

    mapController.move(
      camera.center,

      (camera.zoom + amount)
          .clamp(
            MapConfig.minimumZoom,
            MapConfig.maximumZoom,
          )
          .toDouble(),
    );
  }

  // MAP STATUS

  String get mapStatus {
    if (networkError) {
      return 'Bus feed unavailable';
    }

    if (!vehicleService.isConfigured) {
      return 'Bus feed not connected';
    }

    final active = vehicles
        .where((vehicle) => !vehicle.isStale)
        .length;

    return '$active active buses';
  }

  // MAIN MAP DESIGN

  @override
  Widget build(BuildContext context) {
    final points = routePoints;

    return Column(
      mainAxisSize: MainAxisSize.min,

      children: [
        ClipRRect(
          borderRadius:
              BorderRadius.circular(22),

          child: SizedBox(
            width: double.infinity,
            height: widget.height,

            child: packageName == null
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : Stack(
                    children: [

                      // INTERACTIVE STREET MAP

                      FlutterMap(
                        mapController: mapController,

                        options: MapOptions(
                          initialCenter:
                              MapConfig.pokharaCenter,

                          initialZoom:
                              MapConfig.initialZoom,

                          minZoom:
                              MapConfig.minimumZoom,

                          maxZoom:
                              MapConfig.maximumZoom,

                          onMapReady: () {
                            mapReady = true;

                            WidgetsBinding.instance
                                .addPostFrameCallback(
                              (_) {
                                if (mounted &&
                                    widget.stops.isNotEmpty) {
                                  showRoute();
                                }
                              },
                            );
                          },

                          onPositionChanged:
                              (camera, hasGesture) {
                            if (hasGesture) {
                              followUser = false;
                            }
                          },
                        ),

                        children: [

                          // MAP TILES

                          TileLayer(
                            urlTemplate:
                                MapConfig.tileUrl,

                            userAgentPackageName:
                                packageName!,

                            maxNativeZoom: 19,
                          ),

                          // SELECTED ROUTE

                          if (points.length >= 2 &&
                              points.length ==
                                  widget.stops.length)
                            PolylineLayer(
                              polylines: [
                                Polyline(
                                  points: points,

                                  strokeWidth: 5,

                                  color: navy,

                                  borderStrokeWidth: 2,

                                  borderColor:
                                      Colors.white,
                                ),
                              ],
                            ),

                          // BUS STATIONS

                          MarkerLayer(
                            markers:
                                buildStopMarkers(),
                          ),

                          // LIVE BUSES

                          MarkerLayer(
                            markers:
                                buildBusMarkers(),
                          ),

                          // PASSENGER LOCATION

                          if (userLocation != null)
                            MarkerLayer(
                              markers: [
                                buildUserMarker(),
                              ],
                            ),
                        ],
                      ),

                      // TOP STATUS LABEL

                      Positioned(
                        top: 14,
                        left: 14,
                        right: 70,

                        child: Align(
                          alignment:
                              Alignment.centerLeft,

                          child: Container(
                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),

                            decoration: BoxDecoration(
                              color: Colors.white,

                              borderRadius:
                                  BorderRadius.circular(12),

                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 6,
                                ),
                              ],
                            ),

                            child: Row(
                              mainAxisSize:
                                  MainAxisSize.min,

                              children: [
                                Icon(
                                  Icons.circle,

                                  size: 9,

                                  color: networkError
                                      ? crowded
                                      : vehicleService
                                                  .isConfigured &&
                                              vehicles.any(
                                                (v) =>
                                                    !v.isStale,
                                              )
                                          ? available
                                          : Colors.grey,
                                ),

                                const SizedBox(width: 7),

                                Flexible(
                                  child: Text(
                                    mapStatus,

                                    style: const TextStyle(
                                      color: navy,
                                      fontSize: 11,
                                      fontWeight:
                                          FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // ZOOM CONTROLS

                      Positioned(
                        top: 14,
                        right: 14,

                        child: Column(
                          children: [
                            mapButton(
                              icon: Icons.add,

                              tooltip: 'Zoom in',

                              onPressed: () {
                                changeZoom(1);
                              },
                            ),

                            const SizedBox(height: 8),

                            mapButton(
                              icon: Icons.remove,

                              tooltip: 'Zoom out',

                              onPressed: () {
                                changeZoom(-1);
                              },
                            ),

                            const SizedBox(height: 8),

                            mapButton(
                              icon: Icons.route_outlined,

                              tooltip: 'Show route',

                              onPressed: showRoute,
                            ),
                          ],
                        ),
                      ),

                      // CURRENT LOCATION BUTTON

                      Positioned(
                        bottom: 32,
                        right: 14,

                        child: loadingLocation
                            ? const SizedBox(
                                width: 38,
                                height: 38,

                                child:
                                    CircularProgressIndicator(),
                              )
                            : mapButton(
                                icon: Icons.my_location,

                                tooltip: 'My location',

                                onPressed:
                                    getUserLocation,
                              ),
                      ),

                      // STOP GPS BUTTON

                      if (userLocation != null)
                        Positioned(
                          bottom: 32,
                          left: 12,

                          child: mapButton(
                            icon: Icons.gps_off,

                            tooltip: 'Stop location',

                            onPressed: stopLocation,
                          ),
                        ),

                      // OPENSTREETMAP ATTRIBUTION

                      Positioned(
                        bottom: 0,
                        left: 0,

                        child: GestureDetector(
                          onTap: () async {
                            await launchUrl(
                              Uri.parse(
                                MapConfig.attributionUrl,
                              ),
                            );
                          },

                          child: Container(
                            color: Colors.white,

                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 4,
                            ),

                            child: const Text(
                              '© OpenStreetMap contributors',

                              style: TextStyle(
                                fontSize: 10,
                                color: navy,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),

        // LOCATION ERROR MESSAGE

        if (locationError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),

            child: Column(
              children: [
                Text(
                  locationError!,

                  style: const TextStyle(
                    color: crowded,
                    fontSize: 12,
                  ),
                ),

                Wrap(
                  children: [
                    TextButton(
                      onPressed:
                          LocationService.openLocationSettings,

                      child: const Text(
                        'GPS settings',
                      ),
                    ),

                    TextButton(
                      onPressed:
                          LocationService.openAppSettings,

                      child: const Text(
                        'App settings',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}