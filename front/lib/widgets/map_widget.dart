import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../theme/app_colors.dart';

class MapWidget extends StatefulWidget {
  const MapWidget({super.key});

  @override
  State<MapWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<MapWidget> {
  final MapController mapController = MapController();

  // Pokhara, Nepal
  static const LatLng pokhara = LatLng(
    28.2096,
    83.9856,
  );

  void recenterMap() {
    mapController.move(pokhara, 13.0);
  }

  @override
  void dispose() {
    mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),

      child: Stack(
        children: [
          FlutterMap(
            mapController: mapController,

            options: const MapOptions(
              initialCenter: pokhara,
              initialZoom: 13.0,
              minZoom: 5,
              maxZoom: 19,
            ),

            children: [
              // OpenStreetMap
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.sahayatri.app',
              ),

              // Pokhara reference marker
              MarkerLayer(
                markers: [
                  Marker(
                    point: pokhara,
                    width: 40,
                    height: 40,

                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.blue.withAlpha(50),
                        shape: BoxShape.circle,
                      ),

                      child: Center(
                        child: Container(
                          width: 18,
                          height: 18,

                          decoration: BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,

                            border: Border.all(
                              color: Colors.white,
                              width: 3,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Recenter button
          Positioned(
            bottom: 28,
            right: 12,

            child: Material(
              color: AppColors.surface,
              elevation: 3,
              borderRadius: BorderRadius.circular(12),

              child: IconButton(
                tooltip: 'Recenter on Pokhara',
                onPressed: recenterMap,

                icon: const Icon(
                  Icons.my_location,
                  color: AppColors.primary,
                  size: 25,
                ),
              ),
            ),
          ),

          // Map attribution
          const Positioned(
            bottom: 0,
            left: 0,

            child: ColoredBox(
              color: Colors.white,

              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 3,
                ),

                child: Text(
                  '© OpenStreetMap contributors',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}