//ALL AI

import '../models/location_model.dart';

class PokharaLocations {
  static const lakeside = LocationModel(
    id: 1,
    name: 'Lakeside',
    latitude: 28.2096,
    longitude: 83.9595,
  );

  static const hallanChowk = LocationModel(
    id: 2,
    name: 'Hallan Chowk',
    latitude: 28.2151,
    longitude: 83.9586,
  );

  static const zeroKM = LocationModel(
    id: 3,
    name: 'Zero KM',
    latitude: 28.2124,
    longitude: 83.9725,
  );

  static const prithviChowk = LocationModel(
    id: 4,
    name: 'Prithvi Chowk',
    latitude: 28.2015,
    longitude: 83.9863,
  );

  static const mahendrapul = LocationModel(
    id: 5,
    name: 'Mahendrapul',
    latitude: 28.2252,
    longitude: 83.9904,
  );

  static const bagar = LocationModel(
    id: 6,
    name: 'Bagar',
    latitude: 28.2370,
    longitude: 83.9850,
  );

  static const damside = LocationModel(
    id: 7,
    name: 'Damside',
    latitude: 28.1958,
    longitude: 83.9705,
  );

  static const birauta = LocationModel(
    id: 8,
    name: 'Birauta',
    latitude: 28.1900,
    longitude: 83.9760,
  );

  static const List<LocationModel> all = [
    lakeside,
    hallanChowk,
    zeroKM,
    prithviChowk,
    mahendrapul,
    bagar,
    damside,
    birauta,
  ];
}