import 'package:material_ui/material_ui.dart';

import 'widgets/search_card.dart';
import 'widgets/map_widget.dart';
import 'widgets/city_selector.dart';
import 'theme/app_colors.dart';
import 'services/api_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  String? origin;
  String? destination;
  final ApiService apiService = ApiService();
  List<Map<String, dynamic>> buses = [];
  List<String> locations = [];
  bool isLoading = true;
  String? apiError;

  @override
  void initState() {
    super.initState();
    loadInitialData();
  }

  Future<void> loadInitialData() async {
    setState(() {
      isLoading = true;
      apiError = null;
    });

    try {
      final results = await Future.wait([
        apiService.fetchBuses(),
        apiService.fetchLocations(),
      ]);

      if (!mounted) return;
      setState(() {
        buses = results[0] as List<Map<String, dynamic>>;
        locations = results[1] as List<String>;
        isLoading = false;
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
  Future<void> findRoutes(String from, String to) async {
    try {
      final matchingBuses = await apiService.fetchBuses(
        origin: from,
        destination: to,
      );
      if (!mounted) return;
      setState(() {
        buses = matchingBuses;
        origin = from;
        destination = to;
        selectedIndex = 1;
        apiError = null;
      });
    } catch (error) {
      if (!mounted) return;
      showApiError(error);
    }
  }

  // VIEW ALL BUSES
  Future<void> viewAllBuses() async {
    try {
      final allBuses = await apiService.fetchBuses();
      if (!mounted) return;
      setState(() {
        buses = allBuses;
        origin = null;
        destination = null;
        selectedIndex = 1;
        apiError = null;
      });
    } catch (error) {
      if (!mounted) return;
      showApiError(error);
    }
  }

  void showApiError(Object error) {
    setState(() {
      apiError = error.toString();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not reach SahaYatri backend: $error')),
    );
  }

  // INDIVIDUAL BUS CARD
  Widget busCard(Map<String, dynamic> bus) {
    final statusColor = switch (bus['status_code'] as String?) {
      'moderate' => AppColors.moderate,
      'crowded' => AppColors.crowded,
      _ => AppColors.available,
    };
    final passengerTrip = bus['passenger_trip'] is Map
        ? Map<String, dynamic>.from(bus['passenger_trip'] as Map)
        : <String, dynamic>{};
    final fare = passengerTrip['fare_rupees'] ?? 250;
    final estimatedMinutes = passengerTrip['estimated_minutes'] ?? 18;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),

      child: Row(
        children: [
          // Bus number
          Container(
            width: 48,
            height: 40,

            alignment: Alignment.center,

            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(10),
            ),

            child: Text(
              bus['number'] as String? ?? '-',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),

          const SizedBox(width: 14),

          // Bus details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bus['name'] as String? ?? 'Unknown bus',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(height: 4),

                Row(
                  children: [
                    Icon(
                      Icons.circle,
                      size: 9,
                      color: statusColor,
                    ),

                    const SizedBox(width: 6),

                    Flexible(
                      child: Text(
                        bus['status'] as String? ?? 'Unknown status',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Text(
                      'Fare Rs. $fare',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Estimated $estimatedMinutes min',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Arrival time
          Text(
            bus['eta'] as String? ?? '—',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  // BUS LIST
  Widget busList(List<Map<String, dynamic>> items) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            busCard(items[i]),

            if (i < items.length - 1)
              const Divider(
                height: 1,
                indent: 14,
                endIndent: 14,
                color: AppColors.border,
              ),
          ],
        ],
      ),
    );
  }

  // HOME SCREEN
  Widget homeScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // WHERE TO HEADING
          const Text(
            'Where to?',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              wordSpacing: 1,
              height: 1.15,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(height: 16),

          // SEARCH CARD AND FIND ROUTES
          SearchCard(
            onFindRoutes: findRoutes,
            locations: locations,
          ),

          const SizedBox(height: 16),

          // INTERACTIVE MAP
          SizedBox(
            height: (MediaQuery.sizeOf(context).height * 0.30)
                .clamp(200.0, 350.0)
                .toDouble(),

            width: double.infinity,

            child: Stack(
              fit: StackFit.expand,

              children: [
                const MapWidget(),

                // NEARBY MAP LABEL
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
                        borderRadius: BorderRadius.circular(10),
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
              ],
            ),
          ),

          const SizedBox(height: 12),

          // NEARBY BUSES HEADING
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [
              const Expanded(
                child: Text(
                  'Nearby buses',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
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

                    SizedBox(width: 4),

                    Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(28),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (apiError != null && buses.isEmpty)
            _backendErrorCard()
          else
            busList(buses.take(3).toList()),

          const SizedBox(height: 8),

          const Text(
            'Live data from SahaYatri backend',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  // ROUTES SCREEN
  Widget routesScreen() {
    final filteredBuses = buses;

    return ListView(
      padding: const EdgeInsets.all(20),

      children: [
        const Text(
          'Routes',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),

        const SizedBox(height: 16),

        if (origin != null && destination != null) ...[
          Text(
            '$origin → $destination',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 16),
          _passengerTripSummary(),
          const SizedBox(height: 16),
        ],

        if (origin == 'Current location' ||
            destination == 'Current location')

          const Text(
            'GPS stop matching is not connected yet.',
          )

        else if (filteredBuses.isEmpty)

          const Text('No matching routes found.')

        else

          busList(filteredBuses),

        const SizedBox(height: 16),

        if (origin != null)
          TextButton(
            onPressed: viewAllBuses,
            child: const Text('View all routes'),
          ),

        const Text(
          'Routes and arrival times from SahaYatri backend',
          style: TextStyle(
            color: AppColors.secondaryText,
          ),
        ),
      ],
    );
  }

  Widget _backendErrorCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Backend unavailable',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text('Start Django with: python manage.py runserver'),
          const SizedBox(height: 10),
          TextButton(onPressed: loadInitialData, child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _passengerTripSummary() {
    final passengerTrip = buses.isNotEmpty && buses.first['passenger_trip'] is Map
        ? Map<String, dynamic>.from(buses.first['passenger_trip'] as Map)
        : <String, dynamic>{};
    final fare = passengerTrip['fare_rupees'] ?? 250;
    final distance = passengerTrip['distance_km'] ?? 5;
    final speed = passengerTrip['speed_kmh'] ?? 16.5;
    final estimatedMinutes = passengerTrip['estimated_minutes'] ?? 18;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Passenger trip estimate',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _tripMetric('Fare', 'Rs. $fare'),
              _tripMetric('Distance', '$distance km'),
              _tripMetric('Estimated time', '$estimatedMinutes min'),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Calculated at $speed km/hr average travel speed',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tripMetric(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: 3),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // SIDEBAR
      drawer: const Drawer(),

      // APP BAR
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(
              Icons.menu,
              size: 30,
            ),

            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),

        toolbarHeight: 65,
        elevation: 0.0,
        titleSpacing: 0,
        centerTitle: false,

        title: const Text(
          'sahayatri',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),

        actions: const [
          CitySelector(),
        ],
      ),

      // BODY
      body: IndexedStack(
        index: selectedIndex,

        children: [
          homeScreen(),
          routesScreen(),
          const Center(
            child: Text('Saved Page'),
          ),
        ],
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,

        selectedIndex: selectedIndex,

        onDestinationSelected: (int index) {
          setState(() {
            selectedIndex = index;
          });
        },

        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),

          NavigationDestination(
            icon: Icon(Icons.directions_bus_outlined),
            label: 'Routes',
          ),

          NavigationDestination(
            icon: Icon(Icons.bookmark_border_sharp),
            label: 'Saved',
          ),
        ],
      ),
    );
  }
}
