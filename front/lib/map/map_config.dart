import 'package:latlong2/latlong.dart';

class MapConfig {
  MapConfig._();

  // INITIAL MAP CENTER

  static const LatLng pokharaCenter = LatLng(
    28.2096,
    83.9856,
  );

  // MAP SETTINGS

  static const double initialZoom = 13.0;
  static const double minimumZoom = 3.0;
  static const double maximumZoom = 19.0;

  // OPENSTREETMAP TILE SERVER

  static const String tileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  static const String attributionUrl =
      'https://www.openstreetmap.org/copyright';

  // DJANGO CONFIGURATION
  // Leave empty until the backend is ready.

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static const Duration refreshInterval =
      Duration(seconds: 3);

  // APPROXIMATE DEMONSTRATION STOP COORDINATES
  // Replace these with surveyed bus stop coordinates.

  static const Map<String, LatLng> stopCoordinates = {
    'Prithvi Chowk': LatLng(
      28.1994,
      83.9854,
    ),

    'Srijana Chowk': LatLng(
      28.2070,
      83.9767,
    ),

    'Zero Kilometer': LatLng(
      28.2105,
      83.9696,
    ),

    'Hallan Chowk': LatLng(
      28.2135,
      83.9583,
    ),

    'Lakeside': LatLng(
      28.2094,
      83.9580,
    ),

    'Mahendrapul': LatLng(
      28.2250,
      83.9900,
    ),

    'Chipledhunga': LatLng(
      28.2220,
      83.9860,
    ),

    'Nayabazar': LatLng(
      28.2130,
      83.9910,
    ),

    'Bagar': LatLng(
      28.2370,
      83.9860,
    ),

    'Birauta': LatLng(
      28.1860,
      83.9780,
    ),
  };

  static LatLng? findStop(String name) {
    final normalizedName = name.trim().toLowerCase();

    for (final entry in stopCoordinates.entries) {
      if (entry.key.toLowerCase() == normalizedName) {
        return entry.value;
      }
    }

    return null;
  }
}