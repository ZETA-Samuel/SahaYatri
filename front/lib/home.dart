//AI

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'services/api_service.dart';
import 'theme/app_colors.dart';

import 'widgets/city_selector.dart';

import 'screens/passenger_menu.dart';
import 'screens/saved_routes.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() =>
      _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiService apiService = ApiService();

  final MapController mapController = MapController();

  int selectedIndex = 0;

  String? origin;
  String? destination;

  String? searchedOrigin;
  String? searchedDestination;

  List<Map<String, dynamic>> buses = [];

  List<Map<String, dynamic>> routeResults = [];

  List<String> locations = [];

  bool isLoading = true;
  bool isSearching = false;

  String? apiError;

  static const Color secondaryText =
      Color(0xFF737B89);

  static const Color lightBlue =
      Color(0xFFD5E2F5);

  static const Color borderColor =
      Color(0xFFE3E5E9);

  static const LatLng pokharaCenter =
      LatLng(28.2096, 83.9856);

  // INITIALIZATION

  @override
  void initState() {
    super.initState();

    loadInitialData();
  }

  @override
  void dispose() {
    mapController.dispose();

    super.dispose();
  }

  // LOAD BACKEND DATA

  Future<void> loadInitialData() async {
    setState(() {
      isLoading = true;
      apiError = null;
    });

    try {
      final results = await Future.wait<Object>([
        apiService.fetchBuses(),
        apiService.fetchLocations(),
      ]);

      if (!mounted) return;

      setState(() {
        buses = List<Map<String, dynamic>>.from(
          results[0] as List,
        );

        locations = List<String>.from(
          results[1] as List,
        ).toSet().toList();

        if (origin != null &&
            !locations.contains(origin)) {
          origin = null;
        }

        if (destination != null &&
            !locations.contains(destination)) {
          destination = null;
        }

        isLoading = false;
        apiError = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        apiError = error.toString();
      });
    }
  }

  // FIND ROUTES

  Future<void> findRoutes() async {
    final from = origin;
    final to = destination;

    if (from == null || to == null) {
      showMessage(
        'Please select your starting point '
        'and destination.',
      );

      return;
    }

    if (from == to) {
      showMessage(
        'Starting point and destination '
        'must be different.',
      );

      return;
    }

    setState(() {
      isSearching = true;
    });

    try {
      final matchingBuses =
          await apiService.fetchBuses(
        origin: from,
        destination: to,
      );

      if (!mounted) return;

      setState(() {
        routeResults =
            List<Map<String, dynamic>>.from(
          matchingBuses,
        );

        searchedOrigin = from;
        searchedDestination = to;

        selectedIndex = 1;
        isSearching = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isSearching = false;
      });

      showMessage(
        'Unable to fetch routes. $error',
      );
    }
  }

  // VIEW ALL BUSES

  void viewAllBuses() {
    setState(() {
      routeResults = [];

      searchedOrigin = null;
      searchedDestination = null;

      selectedIndex = 1;
    });
  }

  // SNACKBAR

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),

          backgroundColor: AppColors.primary,

          behavior: SnackBarBehavior.floating,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  // MAIN SCREEN

  @override
  Widget build(BuildContext context) {
    return Scaffold(
   appBar: AppBar(
  toolbarHeight: 65,

  titleSpacing: 0,

  elevation: 0,

  scrolledUnderElevation: 0,

  backgroundColor: const Color(0xFFEFEADC),

  iconTheme: const IconThemeData(
    color: Color(0xFF021933),
    size: 27,
  ),

  title: Image.asset(
    'assets/images/sahayatri.webp',

    width: 165,
    height: 46,

    fit: BoxFit.contain,

    filterQuality: FilterQuality.high,

    semanticLabel: 'SahaYatri',
  ),

  actions: const [
    CitySelector(),
  ],
),

      drawer: const PassengerMenu(),

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 700,
            ),

            child: selectedIndex == 0
                ? homeScreen()
                : selectedIndex == 1
                    ? routesScreen()
                    : const SavedRoutes(),
          ),
        ),
      ),

      bottomNavigationBar: bottomNavigation(),
    );
  }

  // HOME SCREEN

  Widget homeScreen() {
    return RefreshIndicator(
      onRefresh: loadInitialData,

      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.fromLTRB(
          18,
          5,
          18,
          20,
        ),

        children: [
          const Text(
            'Where to?',

            style: TextStyle(
              fontFamily: 'GoogleSans',
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(height: 18),

          searchCard(),

          const SizedBox(height: 12),

          findRoutesButton(),

          const SizedBox(height: 18),

          buildMap(),

          const SizedBox(height: 16),

          Row(
            children: [
              const Expanded(
                child: Text(
                  'Nearby buses',

                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),

              TextButton(
                onPressed: viewAllBuses,

                child: const Row(
                  children: [
                    Text(
                      'View all',

                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    SizedBox(width: 3),

                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(28),

              child: Center(
                child: CircularProgressIndicator(),
              ),
            )
          else ...[
            if (apiError != null)
              backendErrorCard(),

            if (buses.isEmpty && apiError == null)
              const Padding(
                padding: EdgeInsets.all(20),

                child: Center(
                  child: Text(
                    'No nearby buses available.',
                  ),
                ),
              ),

            if (buses.isNotEmpty)
              busList(
                buses.take(3).toList(),
              ),
          ],

          const SizedBox(height: 15),
        ],
      ),
    );
  }

  // SEARCH CARD

  Widget searchCard() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 7,
      ),

      decoration: BoxDecoration(
        color: AppColors.surface,

        borderRadius: BorderRadius.circular(20),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                locationField(
                  isOrigin: true,
                ),

                const Divider(
                  height: 1,
                  indent: 42,
                  color: borderColor,
                ),

                locationField(
                  isOrigin: false,
                ),
              ],
            ),
          ),

          IconButton(
            onPressed:
                origin == null || destination == null
                    ? null
                    : () {
                        setState(() {
                          final temp = origin;

                          origin = destination;
                          destination = temp;
                        });
                      },

            icon: const Icon(
              Icons.swap_vert_rounded,
              size: 29,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  // LOCATION FIELD

  Widget locationField({
    required bool isOrigin,
  }) {
    final value = isOrigin
        ? origin
        : destination;

    return InkWell(
      onTap: () {
        selectLocation(isOrigin);
      },

      borderRadius: BorderRadius.circular(12),

      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 12,
        ),

        child: Row(
          children: [
            Icon(
              isOrigin
                  ? Icons.my_location_rounded
                  : Icons.location_on_outlined,

              size: 26,
              color: AppColors.primary,
            ),

            const SizedBox(width: 15),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Text(
                    isOrigin ? 'From' : 'To',

                    style: const TextStyle(
                      fontSize: 12,
                      color: secondaryText,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    value ??
                        (isOrigin
                            ? 'Select starting point'
                            : 'Enter destination'),

                    maxLines: 1,

                    overflow: TextOverflow.ellipsis,

                    style: TextStyle(
                      fontSize: 16,

                      fontWeight: FontWeight.w500,

                      color: value == null
                          ? secondaryText
                          : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // LOCATION SELECTION BOTTOM SHEET

  Future<void> selectLocation(
    bool isOrigin,
  ) async {
    if (isLoading) {
      showMessage('Loading locations...');
      return;
    }

    if (locations.isEmpty) {
      showMessage(
        'No locations available. '
        'Check your backend connection.',
      );

      return;
    }

    final selected =
        await showModalBottomSheet<String>(
      context: context,

      backgroundColor: AppColors.background,

      isScrollControlled: true,

      showDragHandle: true,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(26),
        ),
      ),

      builder: (sheetContext) {
        String query = '';

        return StatefulBuilder(
          builder: (context, updateSheet) {
            final filteredLocations =
                locations.where((location) {
              return location
                  .toLowerCase()
                  .contains(query.toLowerCase());
            }).toList();

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(
                    context,
                  ).bottom,
                ),

                child: SizedBox(
                  height:
                      MediaQuery.sizeOf(context).height *
                          0.60,

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 20,
                        ),

                        child: Text(
                          isOrigin
                              ? 'Select starting point'
                              : 'Select destination',

                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      Padding(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 20,
                        ),

                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Search locations',

                            prefixIcon: const Icon(
                              Icons.search,
                            ),

                            filled: true,

                            fillColor: AppColors.surface,

                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(
                                16,
                              ),

                              borderSide:
                                  BorderSide.none,
                            ),
                          ),

                          onChanged: (value) {
                            updateSheet(() {
                              query = value;
                            });
                          },
                        ),
                      ),

                      const SizedBox(height: 12),

                      Expanded(
                        child: filteredLocations.isEmpty
                            ? const Center(
                                child: Text(
                                  'No locations found.',
                                ),
                              )
                            : ListView.builder(
                                itemCount:
                                    filteredLocations
                                        .length,

                                itemBuilder:
                                    (context, index) {
                                  final location =
                                      filteredLocations[
                                          index];

                                  return ListTile(
                                    enabled: location !=
                                        (isOrigin
                                            ? destination
                                            : origin),

                                    leading: const Icon(
                                      Icons
                                          .location_on_outlined,
                                    ),

                                    title: Text(
                                      location,
                                    ),

                                    trailing: const Icon(
                                      Icons
                                          .chevron_right_rounded,
                                    ),

                                    onTap: () {
                                      Navigator.pop(
                                        sheetContext,
                                        location,
                                      );
                                    },
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (selected == null || !mounted) return;

    setState(() {
      if (isOrigin) {
        origin = selected;
      } else {
        destination = selected;
      }
    });
  }

  // FIND ROUTES BUTTON

  Widget findRoutesButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,

      child: FilledButton(
        onPressed: isSearching || isLoading
            ? null
            : findRoutes,

        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,

          foregroundColor: Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),

        child: isSearching
            ? const SizedBox(
                height: 22,
                width: 22,

                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Row(
                mainAxisAlignment:
                    MainAxisAlignment.center,

                children: [
                  Icon(
                    Icons.near_me_outlined,
                    size: 20,
                  ),

                  SizedBox(width: 9),

                  Text(
                    'Find routes',

                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // EXTRACT BUS COORDINATES

  LatLng? getBusCoordinates(
    Map<String, dynamic> bus,
  ) {
    final location = bus['current_location'];

    final latitude = double.tryParse(
      (bus['latitude'] ??
              bus['lat'] ??
              (location is Map
                  ? location['latitude']
                  : null))
          .toString(),
    );

    final longitude = double.tryParse(
      (bus['longitude'] ??
              bus['lng'] ??
              bus['lon'] ??
              (location is Map
                  ? location['longitude']
                  : null))
          .toString(),
    );

    if (latitude == null ||
        longitude == null ||
        !latitude.isFinite ||
        !longitude.isFinite ||
        latitude.abs() > 90 ||
        longitude.abs() > 180) {
      return null;
    }

    return LatLng(latitude, longitude);
  }

  // INTERACTIVE MAP

  Widget buildMap() {
    final markers = <Marker>[];

    for (final bus in buses) {
      final point = getBusCoordinates(bus);

      if (point == null) continue;

      markers.add(
        Marker(
          point: point,

          width: 48,
          height: 35,

          child: GestureDetector(
            onTap: () {
              showBusDetails(bus);
            },

            child: Container(
              alignment: Alignment.center,

              decoration: BoxDecoration(
                color: AppColors.primary,

                borderRadius:
                    BorderRadius.circular(10),

                border: Border.all(
                  color: Colors.white,
                  width: 2,
                ),
              ),

              child: Text(
                '${bus['number'] ?? 'Bus'}',

                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: (MediaQuery.sizeOf(context).height * 0.30)
          .clamp(200.0, 350.0)
          .toDouble(),

      width: double.infinity,

      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),

        child: Stack(
          fit: StackFit.expand,

          children: [
            FlutterMap(
              mapController: mapController,

              options: const MapOptions(
                initialCenter: pokharaCenter,
                initialZoom: 13,
              ),

              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',

                  userAgentPackageName:
                      'com.example.sahayatri',
                ),

                MarkerLayer(
                  markers: markers,
                ),
              ],
            ),

            Positioned(
              top: 12,
              left: 12,

              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),

                  decoration: BoxDecoration(
                    color: AppColors.surface,

                    borderRadius:
                        BorderRadius.circular(10),
                  ),

                  child: const Text(
                    'NEARBY MAP',

                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),

            Positioned(
              right: 12,
              bottom: 28,

              child: Material(
                color: Colors.white,

                elevation: 3,

                borderRadius:
                    BorderRadius.circular(12),

                child: IconButton(
                  onPressed: () {
                    mapController.move(
                      pokharaCenter,
                      13,
                    );
                  },

                  icon: const Icon(
                    Icons.gps_fixed_rounded,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),

            const Positioned(
              bottom: 0,
              left: 0,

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

  // CROWD STATUS COLOR

  Color getStatusColor(
    Map<String, dynamic> bus,
  ) {
    final status =
        bus['status_code']?.toString().toLowerCase();

    switch (status) {
      case 'moderate':
        return AppColors.moderate;

      case 'crowded':
      case 'overcrowded':
        return AppColors.crowded;

      case 'available':
      case 'low':
        return AppColors.available;

      default:
        return secondaryText;
    }
  }

  // PASSENGER TRIP DATA

  Map<String, dynamic> getTripData(
    Map<String, dynamic> bus,
  ) {
    final trip = bus['passenger_trip'];

    if (trip is Map) {
      return Map<String, dynamic>.from(trip);
    }

    return {};
  }

  // INDIVIDUAL BUS CARD

  Widget busCard(Map<String, dynamic> bus) {
    final statusColor = getStatusColor(bus);

    final trip = getTripData(bus);

    final fare = trip['fare_rupees'];

    final estimatedMinutes =
        trip['estimated_minutes'];

    return InkWell(
      onTap: () {
        showBusDetails(bus);
      },

      borderRadius: BorderRadius.circular(16),

      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),

        child: Row(
          children: [
            Container(
              width: 50,
              height: 40,

              alignment: Alignment.center,

              decoration: BoxDecoration(
                color: lightBlue,

                borderRadius:
                    BorderRadius.circular(10),
              ),

              child: Text(
                '${bus['number'] ?? '-'}',

                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Text(
                    '${bus['name'] ?? 'Unknown bus'}',

                    maxLines: 2,

                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 9,
                        color: statusColor,
                      ),

                      const SizedBox(width: 6),

                      Expanded(
                        child: Text(
                          '${bus['status'] ?? 'Unknown status'}',

                          style: const TextStyle(
                            fontSize: 12,
                            color: secondaryText,
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (fare != null ||
                      estimatedMinutes != null) ...[
                    const SizedBox(height: 7),

                    Wrap(
                      spacing: 12,
                      runSpacing: 4,

                      children: [
                        if (fare != null)
                          Text(
                            'NPR $fare',

                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight:
                                  FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),

                        if (estimatedMinutes != null)
                          Text(
                            '$estimatedMinutes min ride',

                            style: const TextStyle(
                              fontSize: 12,
                              color: secondaryText,
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(width: 8),

            Text(
              '${bus['eta'] ?? '—'}',

              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // BUS LIST

  Widget busList(
    List<Map<String, dynamic>> items,
  ) {
    return Material(
      color: AppColors.surface,

      borderRadius: BorderRadius.circular(18),

      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            busCard(items[i]),

            if (i < items.length - 1)
              const Divider(
                height: 1,
                indent: 14,
                endIndent: 14,
                color: borderColor,
              ),
          ],
        ],
      ),
    );
  }

  // BUS DETAILS

  void showBusDetails(
    Map<String, dynamic> bus,
  ) {
    final trip = getTripData(bus);

    final fare = double.tryParse(
      trip['fare_rupees'].toString(),
    );

    showModalBottomSheet(
      context: context,

      showDragHandle: true,

      backgroundColor: AppColors.background,

      isScrollControlled: true,

      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  'BUS ${bus['number'] ?? '-'}',

                  style: const TextStyle(
                    color: secondaryText,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  '${bus['name'] ?? 'Bus details'}',

                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(height: 20),

                detailRow(
                  'Arrival time',
                  '${bus['eta'] ?? 'Unavailable'}',
                ),

                detailRow(
                  'Crowd status',
                  '${bus['status'] ?? 'Unavailable'}',
                ),

                if (trip['distance_km'] != null)
                  detailRow(
                    'Distance',
                    '${trip['distance_km']} km',
                  ),

                if (trip['estimated_minutes'] != null)
                  detailRow(
                    'Travel time',
                    '${trip['estimated_minutes']} min',
                  ),

                if (fare != null) ...[
                  detailRow(
                    'Standard fare',
                    'NPR ${fare.toStringAsFixed(2)}',
                  ),

                  detailRow(
                    'Student fare',
                    'NPR ${(fare * 0.55).toStringAsFixed(2)}',
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    '45% student discount with a '
                    'valid student ID.',

                    style: TextStyle(
                      fontSize: 13,
                      color: secondaryText,
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 50,

                  child: FilledButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },

                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget detailRow(
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 9,
      ),

      child: Row(
        children: [
          Expanded(
            child: Text(
              label,

              style: const TextStyle(
                color: secondaryText,
              ),
            ),
          ),

          Flexible(
            child: Text(
              value,

              textAlign: TextAlign.right,

              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ROUTES SCREEN

  Widget routesScreen() {
    final hasSearch =
        searchedOrigin != null &&
        searchedDestination != null;

    final items = hasSearch
        ? routeResults
        : buses;

    return ListView(
      padding: const EdgeInsets.all(20),

      children: [
        const Text(
          'TRIP PLANNER',

          style: TextStyle(
            color: secondaryText,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 10),

        const Text(
          'Choose a route',

          style: TextStyle(
            fontSize: 29,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            color: AppColors.primary,
          ),
        ),

        const SizedBox(height: 10),

        const Text(
          'Compare pickup times, crowding and fares.',

          style: TextStyle(
            color: secondaryText,
          ),
        ),

        const SizedBox(height: 22),

        if (hasSearch) ...[
          Container(
            padding: const EdgeInsets.all(18),

            decoration: BoxDecoration(
              color: AppColors.surface,

              borderRadius:
                  BorderRadius.circular(18),
            ),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                const Text(
                  'YOUR JOURNEY',

                  style: TextStyle(
                    fontSize: 11,
                    color: secondaryText,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  '$searchedOrigin → '
                  '$searchedDestination',

                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
        ],

        if (isLoading)
          const Center(
            child: CircularProgressIndicator(),
          )
        else if (apiError != null &&
            items.isEmpty)
          backendErrorCard()
        else if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(20),

            child: Text(
              'No matching routes found.',
            ),
          )
        else ...[
          if (hasSearch &&
              getTripData(items.first).isNotEmpty)
            passengerTripSummary(items.first),

          const SizedBox(height: 15),

          busList(items),
        ],

        const SizedBox(height: 18),

        if (hasSearch)
          TextButton(
            onPressed: viewAllBuses,

            child: const Text('View all routes'),
          ),
      ],
    );
  }

  // PASSENGER TRIP SUMMARY

  Widget passengerTripSummary(
    Map<String, dynamic> bus,
  ) {
    final trip = getTripData(bus);

    final fare = double.tryParse(
      trip['fare_rupees'].toString(),
    );

    final distance = trip['distance_km'];

    final speed = trip['speed_kmh'];

    final estimatedMinutes =
        trip['estimated_minutes'];

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: lightBlue,

        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Text(
            'Trip estimate • Bus '
            '${bus['number'] ?? '-'}',

            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(height: 16),

          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              tripMetric(
                'Fare',

                fare == null
                    ? '—'
                    : 'NPR ${fare.toStringAsFixed(2)}',
              ),

              tripMetric(
                'Distance',

                distance == null
                    ? '—'
                    : '$distance km',
              ),

              tripMetric(
                'Travel time',

                estimatedMinutes == null
                    ? '—'
                    : '$estimatedMinutes min',
              ),
            ],
          ),

          if (fare != null) ...[
            const SizedBox(height: 15),

            Text(
              'Student fare: NPR '
              '${(fare * 0.55).toStringAsFixed(2)}',

              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Valid student ID required.',

              style: TextStyle(
                fontSize: 12,
                color: secondaryText,
              ),
            ),
          ],

          if (speed != null) ...[
            const SizedBox(height: 12),

            Text(
              'Average travel speed: $speed km/h',

              style: const TextStyle(
                fontSize: 12,
                color: secondaryText,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget tripMetric(
    String label,
    String value,
  ) {
    return Expanded(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Text(
            label,

            style: const TextStyle(
              fontSize: 12,
              color: secondaryText,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            value,

            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  // BACKEND ERROR

  Widget backendErrorCard() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: AppColors.surface,

        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 35,
            color: secondaryText,
          ),

          const SizedBox(height: 12),

          const Text(
            'Unable to connect',

            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Check your internet connection '
            'and try again.',
          ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: loadInitialData,

            icon: const Icon(Icons.refresh),

            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  // BOTTOM NAVIGATION

  Widget bottomNavigation() {
    return NavigationBar(
      backgroundColor: AppColors.surface,

      indicatorColor: lightBlue,

      elevation: 0,

      height: 72,

      selectedIndex: selectedIndex,

      onDestinationSelected: (index) {
        setState(() {
          selectedIndex = index;
        });
      },

      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.near_me_outlined),

          selectedIcon: Icon(
            Icons.near_me_rounded,
          ),

          label: 'Plan',
        ),

        NavigationDestination(
          icon: Icon(
            Icons.directions_bus_outlined,
          ),

          selectedIcon: Icon(
            Icons.directions_bus_rounded,
          ),

          label: 'Routes',
        ),

        NavigationDestination(
          icon: Icon(Icons.bookmark_border),

          selectedIcon: Icon(
            Icons.bookmark_rounded,
          ),

          label: 'Saved',
        ),
      ],
    );
  }
}