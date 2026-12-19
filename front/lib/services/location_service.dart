//AI

import '../data/pokhara_locations.dart';
import '../models/location_model.dart';

class LocationService {
  static List<LocationModel> getLocations() {
    return PokharaLocations.all;
  }

  static LocationModel getDemoLocation() {
    return PokharaLocations.lakeside;
  }

  static List<LocationModel> searchLocations(
    String query,
  ) {
    return PokharaLocations.all.where((location) {
      return location.name.toLowerCase().contains(
        query.toLowerCase(),
      );
    }).toList();
  }
}