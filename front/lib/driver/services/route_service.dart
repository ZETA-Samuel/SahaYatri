import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class RouteService {
  static const LatLng start = LatLng(
    28.201496994905376,
    83.98735061876528,
  );

  static const LatLng end = LatLng(
    28.191099186149366,
    83.97718424043217,
  );

  static Future<List<LatLng>> getRoute() async {
    final url = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/'
      '${start.longitude},${start.latitude};'
      '${end.longitude},${end.latitude}'
      '?overview=full&geometries=geojson',
    );

    final response = await http.get(url).timeout(
      const Duration(seconds: 15),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch route');
    }

    final data = jsonDecode(response.body);

    if (data['code'] != 'Ok' ||
        (data['routes'] as List).isEmpty) {
      throw Exception('No route found');
    }

    final coordinates =
        data['routes'][0]['geometry']['coordinates'] as List;

    return coordinates.map<LatLng>((point) {
      return LatLng(
        (point[1] as num).toDouble(),
        (point[0] as num).toDouble(),
      );
    }).toList();
  }
}