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

import '../theme/driver_theme.dart';

class DriverMap extends StatefulWidget {
  final List<String> stops;
  final String? routeId;
  final double height;

  const DriverMap({
    super.key,
    required this.stops,
    this.routeId,
    this.height = 340,
  });

  @override
  State<DriverMap> createState() => _DriverMapState();
}

class _DriverMapState extends State<DriverMap>
    with WidgetsBindingObserver {
  final MapController _mapController =
      MapController();

  final VehicleApiService _vehicleService =
      VehicleApiService();

  StreamSubscription<Position>? _locationSubscription;

  Timer? _vehicleTimer;

  LatLng? _currentPosition;

  List<VehicleLocation> _vehicles = [];

  String? _packageName;

  String? _gpsError;

  String? _networkError;

  bool _isLoadingLocation = false;

  bool _tracking = false;

  bool _followLocation = false;

  bool _mapReady = false;

  bool _fetchingVehicles = false;

  bool _foreground = true;

  int _locationSession = 0;

  int _routeSession = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _loadPackageName();

    _startVehiclePolling();
  }

  Future<void> _loadPackageName() async {
    try {
      final package = await PackageInfo.fromPlatform();

      if (!mounted) return;

      setState(() {
        _packageName = package.packageName;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _packageName = 'SahaYatriDriver';
      });
    }
  }

  @override
  void didUpdateWidget(
    covariant DriverMap oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.routeId != widget.routeId ||
        oldWidget.stops.join('|') !=
            widget.stops.join('|')) {
      _routeSession++;

      _vehicles = [];

      _followLocation = false;

      _networkError = null;

      _startVehiclePolling();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _mapReady) {
          _fitRoute();
        }
      });
    }
  }

  @override
  void didChangeAppLifecycleState(
    AppLifecycleState state,
  ) {
    if (state == AppLifecycleState.resumed) {
      _foreground = true;

      _startVehiclePolling();
    }

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _foreground = false;

      _vehicleTimer?.cancel();

      _stopTracking();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    _locationSession++;
    _routeSession++;

    _locationSubscription?.cancel();
    _vehicleTimer?.cancel();

    _vehicleService.dispose();
    _mapController.dispose();

    super.dispose();
  }

  // ROUTE COORDINATES

  List<LatLng> get _routePoints {
    return widget.stops
        .map(MapConfig.findStop)
        .whereType<LatLng>()
        .toList();
  }

  int get _missingStops {
    return widget.stops.length -
        _routePoints.length;
  }

  // LOAD VEHICLES FROM DJANGO

  void _startVehiclePolling() {
    _vehicleTimer?.cancel();

    if (!_vehicleService.isConfigured ||
        !_foreground) {
      return;
    }

    _fetchVehicles();

    _vehicleTimer = Timer.periodic(
      MapConfig.refreshInterval,
      (_) => _fetchVehicles(),
    );
  }

  Future<void> _fetchVehicles() async {
    if (_fetchingVehicles ||
        !_foreground ||
        !_vehicleService.isConfigured) {
      return;
    }

    _fetchingVehicles = true;

    final session = _routeSession;

    try {
      final vehicles =
          await _vehicleService.getVehicles(
        routeId: widget.routeId,
      );

      if (!mounted ||
          session != _routeSession) {
        return;
      }

      setState(() {
        _vehicles = vehicles;
        _networkError = null;
      });
    } catch (_) {
      if (!mounted ||
          session != _routeSession) {
        return;
      }

      setState(() {
        _networkError =
            'Bus feed unavailable';
      });
    } finally {
      _fetchingVehicles = false;
    }
  }

  // START PHONE GPS TRACKING

  Future<void> _startTracking() async {
    if (_isLoadingLocation || _tracking) {
      return;
    }

    final session = ++_locationSession;

    setState(() {
      _isLoadingLocation = true;
      _gpsError = null;
    });

    try {
      final position =
          await LocationService.getCurrentLocation();

      if (!mounted ||
          session != _locationSession ||
          !_foreground) {
        return;
      }

      final point = LatLng(
        position.latitude,
        position.longitude,
      );

      setState(() {
        _currentPosition = point;
        _tracking = true;
        _followLocation = true;
      });

      if (_mapReady) {
        _mapController.move(point, 16);
      }

      await _locationSubscription?.cancel();

      if (!mounted ||
          session != _locationSession ||
          !_foreground) {
        return;
      }

      _locationSubscription =
          LocationService.positionStream().listen(
        (position) {
          if (!mounted ||
              session != _locationSession) {
            return;
          }

          final newPoint = LatLng(
            position.latitude,
            position.longitude,
          );

          setState(() {
            _currentPosition = newPoint;
          });

          if (_followLocation && _mapReady) {
            _mapController.move(
              newPoint,
              _mapController.camera.zoom,
            );
          }
        },

        onError: (Object error) {
          if (!mounted ||
              session != _locationSession) {
            return;
          }

          _stopTracking();

          setState(() {
            _gpsError = error.toString();
          });
        },
      );
    } catch (error) {
      if (!mounted ||
          session != _locationSession) {
        return;
      }

      setState(() {
        _gpsError = error.toString();
        _tracking = false;
      });
    } finally {
      if (mounted &&
          session == _locationSession) {
        setState(() {
          _isLoadingLocation = false;
        });
      }
    }
  }

  // STOP GPS TRACKING

  void _stopTracking() {
    _locationSession++;

    _locationSubscription?.cancel();
    _locationSubscription = null;

    if (!mounted) return;

    setState(() {
      _tracking = false;
      _followLocation = false;
      _isLoadingLocation = false;
      _currentPosition = null;
    });
  }

  // CENTER ON CURRENT LOCATION

  void _recenter() {
    if (_currentPosition == null) {
      _startTracking();
      return;
    }

    setState(() {
      _followLocation = true;
    });

    if (_mapReady) {
      _mapController.move(
        _currentPosition!,
        16,
      );
    }
  }

  // SHOW COMPLETE ROUTE

  void _fitRoute() {
    if (!_mapReady) return;

    final points = _routePoints;

    setState(() {
      _followLocation = false;
    });

    if (points.isEmpty) {
      _mapController.move(
        MapConfig.pokharaCenter,
        MapConfig.initialZoom,
      );

      return;
    }

    if (points.length == 1 ||
        points.every((point) =>
            point == points.first)) {
      _mapController.move(
        points.first,
        15,
      );

      return;
    }

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(points),

        padding: const EdgeInsets.fromLTRB(
          42,
          55,
          65,
          45,
        ),

        maxZoom: 16,
      ),
    );
  }

  // ZOOM CONTROLS

  void _zoomIn() {
    if (!_mapReady) return;

    final camera = _mapController.camera;

    _mapController.move(
      camera.center,
      (camera.zoom + 1)
          .clamp(
            MapConfig.minimumZoom,
            MapConfig.maximumZoom,
          )
          .toDouble(),
    );
  }

  void _zoomOut() {
    if (!_mapReady) return;

    final camera = _mapController.camera;

    _mapController.move(
      camera.center,
      (camera.zoom - 1)
          .clamp(
            MapConfig.minimumZoom,
            MapConfig.maximumZoom,
          )
          .toDouble(),
    );
  }

  // BUS STOP MARKERS

  List<Marker> _buildStopMarkers() {
    final markers = <Marker>[];

    for (int index = 0;
        index < widget.stops.length;
        index++) {
      final name = widget.stops[index];

      final point = MapConfig.findStop(name);

      if (point == null) continue;

      markers.add(
        Marker(
          point: point,

          width: 30,
          height: 30,

          child: GestureDetector(
            onTap: () {
              _showStopDetails(name, index);
            },

            child: Container(
              alignment: Alignment.center,

              decoration: BoxDecoration(
                color: Colors.white,

                shape: BoxShape.circle,

                border: Border.all(
                  color: DriverColors.primary,
                  width: 2.5,
                ),

                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                  ),
                ],
              ),

              child: Text(
                '${index + 1}',

                style: const TextStyle(
                  color: DriverColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return markers;
  }

  // CURRENT PHONE LOCATION MARKER

  Marker _buildLocationMarker() {
    return Marker(
      point: _currentPosition!,

      width: 55,
      height: 55,

      child: Container(
        alignment: Alignment.center,

        decoration: BoxDecoration(
          color: const Color(0x333B82F6),
          shape: BoxShape.circle,
        ),

        child: Container(
          width: 21,
          height: 21,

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
                blurRadius: 4,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // LIVE BUS MARKERS

  List<Marker> _buildVehicleMarkers() {
    return _vehicles.map((vehicle) {
      final stale = vehicle.isStale;

      return Marker(
        point: vehicle.coordinates,

        width: 72,
        height: 38,

        child: GestureDetector(
          onTap: () {
            _showVehicleDetails(vehicle);
          },

          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 5,
              vertical: 4,
            ),

            decoration: BoxDecoration(
              color: stale
                  ? Colors.grey
                  : DriverColors.primary,

              borderRadius:
                  BorderRadius.circular(10),

              border: Border.all(
                color: Colors.white,
                width: 2,
              ),

              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 5,
                ),
              ],
            ),

            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment.center,

              children: [
                const Icon(
                  Icons.directions_bus,
                  size: 17,
                  color: Colors.white,
                ),

                const SizedBox(width: 3),

                Flexible(
                  child: Text(
                    vehicle.busNumber,

                    maxLines: 1,

                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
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

  // STOP INFORMATION

  void _showStopDetails(
    String name,
    int index,
  ) {
    showModalBottomSheet(
      context: context,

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
                  Icons.location_on_outlined,
                  color: DriverColors.primary,
                  size: 32,
                ),

                const SizedBox(height: 12),

                Text(
                  name,

                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Stop ${index + 1} '
                  'of ${widget.stops.length}',
                ),

                const SizedBox(height: 8),

                const Text(
                  'Approximate demonstration location.',
                ),

                const SizedBox(height: 18),
              ],
            ),
          ),
        );
      },
    );
  }

  // BUS INFORMATION

  void _showVehicleDetails(
    VehicleLocation vehicle,
  ) {
    showModalBottomSheet(
      context: context,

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
                  Icons.directions_bus,
                  size: 34,
                  color: DriverColors.primary,
                ),

                const SizedBox(height: 12),

                Text(
                  'Bus ${vehicle.busNumber}',

                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  'Vehicle ID: ${vehicle.vehicleId}',
                ),

                const SizedBox(height: 8),

                Text(
                  'Speed: '
                  '${vehicle.speed.toStringAsFixed(1)} km/h',
                ),

                const SizedBox(height: 8),

                Text(
                  'Crowd: ${vehicle.crowdLevel}',
                ),

                const SizedBox(height: 8),

                Text(
                  vehicle.isStale
                      ? 'Last known location'
                      : 'Recently updated',
                ),

                const SizedBox(height: 8),

                Text(
                  'Updated: '
                  '${vehicle.updatedAt.toLocal()}',
                ),

                const SizedBox(height: 18),
              ],
            ),
          ),
        );
      },
    );
  }

  // MAP CONTROL BUTTON

  Widget _mapButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Container(
      width: 38,
      height: 38,

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(10),

        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
          ),
        ],
      ),

      child: IconButton(
        tooltip: tooltip,

        padding: EdgeInsets.zero,

        onPressed: onPressed,

        icon: Icon(
          icon,
          size: 21,
          color: DriverColors.primary,
        ),
      ),
    );
  }

  // MAP STATUS

  String get _mapStatus {
    if (_networkError != null) {
      return _networkError!;
    }

    if (_vehicleService.isConfigured) {
      final active = _vehicles
          .where((vehicle) => !vehicle.isStale)
          .length;

      return '$active recent buses';
    }

    if (_tracking) {
      return 'Phone GPS active';
    }

    return 'Map preview';
  }

  // BUILD USER INTERFACE

  @override
  Widget build(BuildContext context) {
    final points = _routePoints;

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        ClipRRect(
          borderRadius:
              BorderRadius.circular(16),

          child: SizedBox(
            height: widget.height,
            width: double.infinity,

            child: _packageName == null
                ? const Center(
                    child:
                        CircularProgressIndicator(),
                  )
                : Stack(
                    children: [

                      // ACTUAL INTERACTIVE MAP

                      FlutterMap(
                        mapController:
                            _mapController,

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
                            _mapReady = true;

                            WidgetsBinding.instance
                                .addPostFrameCallback(
                              (_) {
                                if (mounted) {
                                  _fitRoute();
                                }
                              },
                            );
                          },

                          onPositionChanged:
                              (camera, hasGesture) {
                            if (hasGesture &&
                                _followLocation) {
                              setState(() {
                                _followLocation = false;
                              });
                            }
                          },
                        ),

                        children: [

                          // OPENSTREETMAP TILES

                          TileLayer(
                            urlTemplate:
                                MapConfig.tileUrl,

                            userAgentPackageName:
                                _packageName!,

                            maxNativeZoom: 19,
                          ),

                          // ROUTE LINE

                          if (points.length >= 2 &&
                              _missingStops == 0)
                            PolylineLayer(
                              polylines: [
                                Polyline(
                                  points: points,

                                  strokeWidth: 5,

                                  color:
                                      DriverColors.primary,

                                  borderStrokeWidth: 2,

                                  borderColor:
                                      Colors.white,
                                ),
                              ],
                            ),

                          // STOP MARKERS

                          MarkerLayer(
                            markers:
                                _buildStopMarkers(),
                          ),

                          // BUS MARKERS

                          MarkerLayer(
                            markers:
                                _buildVehicleMarkers(),
                          ),

                          // PHONE LOCATION

                          if (_currentPosition != null)
                            MarkerLayer(
                              markers: [
                                _buildLocationMarker(),
                              ],
                            ),
                        ],
                      ),

                      // STATUS LABEL

                      Positioned(
                        top: 12,
                        left: 12,
                        right: 65,

                        child: Align(
                          alignment:
                              Alignment.centerLeft,

                          child: Container(
                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),

                            decoration: BoxDecoration(
                              color: Colors.white,

                              borderRadius:
                                  BorderRadius.circular(10),
                            ),

                            child: Text(
                              _mapStatus,

                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight:
                                    FontWeight.w700,
                                color:
                                    DriverColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // MAP CONTROLS

                      Positioned(
                        top: 12,
                        right: 12,

                        child: Column(
                          children: [
                            _mapButton(
                              icon: Icons.add,

                              tooltip: 'Zoom in',

                              onPressed: _zoomIn,
                            ),

                            const SizedBox(height: 7),

                            _mapButton(
                              icon: Icons.remove,

                              tooltip: 'Zoom out',

                              onPressed: _zoomOut,
                            ),

                            const SizedBox(height: 7),

                            _mapButton(
                              icon:
                                  Icons.my_location,

                              tooltip:
                                  'My location',

                              onPressed: _recenter,
                            ),

                            const SizedBox(height: 7),

                            _mapButton(
                              icon:
                                  Icons.route_outlined,

                              tooltip:
                                  'Show route',

                              onPressed: _fitRoute,
                            ),
                          ],
                        ),
                      ),

                      // REQUIRED MAP ATTRIBUTION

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
                              horizontal: 6,
                              vertical: 4,
                            ),

                            child: const Text(
                              '© OpenStreetMap contributors',

                              style: TextStyle(
                                fontSize: 10,
                                color:
                                    DriverColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),

        const SizedBox(height: 12),

        // GPS BUTTON

        SizedBox(
          width: double.infinity,

          child: FilledButton.icon(
            onPressed: _isLoadingLocation
                ? null
                : _tracking
                    ? _stopTracking
                    : _startTracking,

            icon: Icon(
              _tracking
                  ? Icons.gps_off
                  : Icons.gps_fixed,
            ),

            label: Text(
              _isLoadingLocation
                  ? 'Finding location...'
                  : _tracking
                      ? 'Stop phone GPS'
                      : 'Show my live location',
            ),
          ),
        ),

        // UNKNOWN STOP WARNING

        if (_missingStops > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),

            child: Text(
              '$_missingStops stops have no '
              'coordinates. Route line hidden.',

              style: const TextStyle(
                fontSize: 12,
                color: DriverColors.secondaryText,
              ),
            ),
          ),

        // GPS ERROR HANDLING

        if (_gpsError != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  _gpsError!,

                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                  ),
                ),

                Wrap(
                  children: [
                    TextButton(
                      onPressed:
                          LocationService.openLocationSettings,

                      child:
                          const Text('GPS settings'),
                    ),

                    TextButton(
                      onPressed:
                          LocationService.openAppSettings,

                      child:
                          const Text('App settings'),
                    ),
                  ],
                ),
              ],
            ),
          ),

        const SizedBox(height: 6),

        const Text(
          'Approximate stops · Straight-line route preview',

          style: TextStyle(
            fontSize: 11,
            color: DriverColors.secondaryText,
          ),
        ),
      ],
    );
  }
}