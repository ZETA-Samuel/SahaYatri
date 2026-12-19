//AI

import 'package:material_ui/material_ui.dart';

import 'models/location_model.dart';

import 'services/api_service.dart';
import 'services/location_service.dart';

import 'widgets/search_card.dart';
import 'widgets/map_widget.dart';
import 'widgets/city_selector.dart';
import 'widgets/bus_card.dart';
import 'widgets/primary_button.dart';


import 'screens/passenger_menu.dart';
import 'screens/route_results.dart';
import 'screens/live_bus_screen.dart';
import 'screens/saved_routes.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() =>
      _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  LocationModel from =
      LocationService.getDemoLocation();

  LocationModel? to;

  @override
  Widget build(BuildContext context) {
    final buses = ApiService.getNearbyBuses();

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 65,

        titleSpacing: 0,

        title: const Text(
          'sahayatri.',

          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
            letterSpacing: -1,
          ),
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

            child: selectedIndex == 1
                ? RouteResults(
                    from: from,
                    to: to,
                  )
                : selectedIndex == 2
                    ? const SavedRoutes()
                    : ListView(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 18,
                        ),

                        children: [
                          const SizedBox(height: 8),

                          Text(
                            'Where to?',

                            style: Theme.of(context)
                                .textTheme
                                .headlineLarge,
                          ),

                          const SizedBox(height: 18),

                          SearchCard(
                            from: from,
                            to: to,

                            onChanged: (origin, destination) {
                              setState(() {
                                from = origin;
                                to = destination;
                              });
                            },
                          ),

                          const SizedBox(height: 12),

                          PrimaryButton(
                            text: 'Find routes',

                            icon: Icons.near_me_outlined,

                            onPressed: () {
                              if (to == null) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Select a destination.',
                                    ),
                                  ),
                                );
                                return;
                              }

                              setState(() {
                                selectedIndex = 1;
                              });
                            },
                          ),

                          const SizedBox(height: 18),

                          MapWidget(
                            route: ApiService.getRoute(
                              buses.first.routeId,
                            ),

                            bus: buses.first,

                            height: MediaQuery.sizeOf(context)
                                .height * 0.29,
                          ),

                          const SizedBox(height: 15),

                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Nearby buses',

                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall,
                                ),
                              ),

                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    to = null;
                                    selectedIndex = 1;
                                  });
                                },

                                child: const Text(
                                  'View all ›',
                                ),
                              ),
                            ],
                          ),

                          Text(
                            'Demonstration bus data',

                            style: Theme.of(context)
                                .textTheme
                                .bodySmall,
                          ),

                          ...buses.map(
                            (bus) => BusCard(
                              bus: bus,

                              onTap: () {
                                Navigator.push(
                                  context,

                                  MaterialPageRoute(
                                    builder: (_) =>
                                        LiveBusScreen(
                                      bus: bus,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                          const SizedBox(height: 20),
                        ],
                      ),
          ),
        ),
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,

        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },

        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.near_me_outlined),
            selectedIcon: Icon(Icons.near_me),
            label: 'Plan',
          ),

          NavigationDestination(
            icon: Icon(Icons.directions_bus_outlined),
            selectedIcon: Icon(Icons.directions_bus),
            label: 'Routes',
          ),

          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
        ],
      ),
    );
  }
}