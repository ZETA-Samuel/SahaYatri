import 'package:material_ui/material_ui.dart';

import 'widgets/search_card.dart';
import 'widgets/map_widget.dart';
import 'widgets/city_selector.dart';
import 'theme/app_colors.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  String? origin;
  String? destination;

  // DEMO BUS DATA
  final List<Map<String, dynamic>> buses = [
    {
      'number': '22',
      'name': 'Prithvi Chowk',
      'status': 'Seats available',
      'color': AppColors.available,
      'eta': '4 min',
      'stops': ['Lakeside', 'Damside', 'Prithvi Chowk'],
    },
    {
      'number': '14',
      'name': 'Mahendrapul',
      'status': 'Moderate',
      'color': AppColors.moderate,
      'eta': '7 min',
      'stops': ['Bagar', 'Nadipur', 'Mahendrapul'],
    },
    {
      'number': '49',
      'name': 'Lakeside',
      'status': 'Crowded',
      'color': AppColors.crowded,
      'eta': '11 min',
      'stops': ['Birauta', 'Damside', 'Lakeside'],
    },
    {
      'number': '08',
      'name': 'Bagar',
      'status': 'Seats available',
      'color': AppColors.available,
      'eta': '15 min',
      'stops': ['Hemja', 'Lamachaur', 'Bagar'],
    },
  ];

  // FIND ROUTES
  void findRoutes(String from, String to) {
    setState(() {
      origin = from;
      destination = to;
      selectedIndex = 1;
    });
  }

  // VIEW ALL BUSES
  void viewAllBuses() {
    setState(() {
      origin = null;
      destination = null;
      selectedIndex = 1;
    });
  }

  // INDIVIDUAL BUS CARD
  Widget busCard(Map<String, dynamic> bus) {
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
              bus['number'],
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
                  bus['name'],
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
                      color: bus['color'],
                    ),

                    const SizedBox(width: 6),

                    Flexible(
                      child: Text(
                        bus['status'],
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Arrival time
          Text(
            bus['eta'],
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

          // NEARBY BUS CARDS
          busList(buses.take(3).toList()),

          const SizedBox(height: 8),

          const Text(
            'Demo bus data',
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
    final filteredBuses = buses.where((bus) {
      if (origin == null || destination == null) {
        return true;
      }

      final stops = List<String>.from(bus['stops']);

      final fromIndex = stops.indexOf(origin!);
      final toIndex = stops.indexOf(destination!);

      return fromIndex != -1 && toIndex > fromIndex;
    }).toList();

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
        ],

        if (origin == 'Current location' ||
            destination == 'Current location')

          const Text(
            'GPS stop matching is not connected yet.',
          )

        else if (filteredBuses.isEmpty)

          const Text('No matching demo routes found.')

        else

          busList(filteredBuses),

        const SizedBox(height: 16),

        if (origin != null)
          TextButton(
            onPressed: viewAllBuses,
            child: const Text('View all routes'),
          ),

        const Text(
          'Demo routes and arrival times',
          style: TextStyle(
            color: AppColors.secondaryText,
          ),
        ),
      ],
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