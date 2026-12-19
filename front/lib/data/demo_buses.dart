//ALL AI

import '../models/bus_model.dart';
import '../models/route_model.dart';
import 'pokhara_locations.dart';

class DemoBuses {
  static const List<BusModel> buses = [
    BusModel(
      id: 1,
      busNumber: '22',
      vehicleNumber: 'DEMO-1022',
      routeId: 1,
      destination: 'Mahendrapul',
      currentLocation: PokharaLocations.hallanChowk,
      passengerCount: 10,
      capacity: 35,
      arrivalTime: 4,
    ),

    BusModel(
      id: 2,
      busNumber: '14',
      vehicleNumber: 'DEMO-1014',
      routeId: 2,
      destination: 'Prithvi Chowk',
      currentLocation: PokharaLocations.damside,
      passengerCount: 23,
      capacity: 35,
      arrivalTime: 7,
    ),

    BusModel(
      id: 3,
      busNumber: '49',
      vehicleNumber: 'DEMO-1049',
      routeId: 3,
      destination: 'Bagar',
      currentLocation: PokharaLocations.zeroKM,
      passengerCount: 38,
      capacity: 35,
      arrivalTime: 11,
    ),
  ];

  static const List<RouteModel> routes = [
    RouteModel(
      id: 1,
      routeName: 'Via Zero KM',
      origin: PokharaLocations.lakeside,
      destination: PokharaLocations.mahendrapul,
      distanceKm: 6,
      estimatedTime: 18,

      stops: [
        PokharaLocations.lakeside,
        PokharaLocations.hallanChowk,
        PokharaLocations.zeroKM,
        PokharaLocations.mahendrapul,
      ],
    ),

    RouteModel(
      id: 2,
      routeName: 'Via Damside',
      origin: PokharaLocations.lakeside,
      destination: PokharaLocations.prithviChowk,
      distanceKm: 5,
      estimatedTime: 15,

      stops: [
        PokharaLocations.lakeside,
        PokharaLocations.damside,
        PokharaLocations.birauta,
        PokharaLocations.prithviChowk,
      ],
    ),

    RouteModel(
      id: 3,
      routeName: 'Via Mahendrapul',
      origin: PokharaLocations.lakeside,
      destination: PokharaLocations.bagar,
      distanceKm: 8,
      estimatedTime: 25,

      stops: [
        PokharaLocations.lakeside,
        PokharaLocations.zeroKM,
        PokharaLocations.mahendrapul,
        PokharaLocations.bagar,
      ],
    ),
  ];
}