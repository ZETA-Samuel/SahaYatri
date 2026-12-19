import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/bus_model.dart';
import '../models/route_model.dart';
import '../theme/app_colors.dart';

class MapWidget extends StatefulWidget {
  final RouteModel route;
  final BusModel? bus;
  final double height;

  const MapWidget({
    super.key,
    required this.route,
    this.bus,
    this.height = 260,
  });

  @override
  State<MapWidget> createState() =>
      _MapWidgetState();
}

class _MapWidgetState extends State<MapWidget> {
  final MapController controller = MapController();

  List<LatLng> get points {
    return widget.route.stops.map(
      (stop) => stop.coordinates,
    ).toList();
  }

  CameraFit get cameraFit {
    return CameraFit.coordinates(
      coordinates: [
        ...points,
        if (widget.bus != null)
          widget.bus!.currentLocation.coordinates,
      ],

      padding: const EdgeInsets.all(45),
      maxZoom: 16,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,

      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),

        child: Stack(
          children: [
            FlutterMap(
              mapController: controller,

              options: MapOptions(
                initialCameraFit: cameraFit,
              ),

              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',

                  userAgentPackageName:
                      'com.example.sahayatri',
                ),

                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: points,
                      color: AppColors.primary,
                      strokeWidth: 4,
                    ),
                  ],
                ),

                MarkerLayer(
                  markers: [
                    for (int i = 0;
                        i < points.length;
                        i++)

                      Marker(
                        point: points[i],

                        width: 30,
                        height: 30,

                        child: Center(
                          child: Container(
                            height: i == 0 ? 19 : 13,
                            width: i == 0 ? 19 : 13,

                            decoration: BoxDecoration(
                              shape: BoxShape.circle,

                              color: i == 0
                                  ? Colors.blue
                                  : Colors.white,

                              border: Border.all(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ),

                    if (widget.bus != null)
                      Marker(
                        point: widget.bus!
                            .currentLocation
                            .coordinates,

                        width: 44,
                        height: 30,

                        child: Container(
                          alignment: Alignment.center,

                          decoration: BoxDecoration(
                            color: AppColors.primary,

                            borderRadius:
                                BorderRadius.circular(9),
                          ),

                          child: Text(
                            widget.bus!.busNumber,

                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),

            Positioned(
              right: 12,
              bottom: 28,

              child: Material(
                color: Colors.white,

                elevation: 3,

                borderRadius: BorderRadius.circular(12),

                child: IconButton(
                  onPressed: () {
                    controller.fitCamera(cameraFit);
                  },

                  icon: const Icon(
                    Icons.gps_fixed_rounded,
                  ),
                ),
              ),
            ),

            const Positioned(
              left: 0,
              bottom: 0,

              child: ColoredBox(
                color: Colors.white,

                child: Text(
                  ' © OpenStreetMap contributors '
                  '· openstreetmap.org/copyright ',

                  style: TextStyle(
                    fontSize: 9,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}