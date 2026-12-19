//AI

import 'package:material_ui/material_ui.dart';

import '../services/api_service.dart';
import '../widgets/bus_card.dart';

import 'live_bus_screen.dart';

class SavedRoutes extends StatefulWidget {
  const SavedRoutes({super.key});

  @override
  State<SavedRoutes> createState() =>
      _SavedRoutesState();
}

class _SavedRoutesState extends State<SavedRoutes> {
  @override
  Widget build(BuildContext context) {
    final buses = ApiService.savedBuses;

    return ListView(
      padding: const EdgeInsets.all(20),

      children: [
        const Text('QUICK ACCESS'),

        const SizedBox(height: 10),

        Text(
          'Saved routes',

          style: Theme.of(context)
              .textTheme
              .headlineLarge,
        ),

        const SizedBox(height: 20),

        if (buses.isEmpty)
          const Column(
            children: [
              SizedBox(height: 100),

              Icon(
                Icons.bookmark_border,
                size: 70,
              ),

              SizedBox(height: 20),

              Text(
                'No saved routes yet',

                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),

              SizedBox(height: 8),

              Text(
                'Bookmark your favourite buses '
                'to find them here.',
                textAlign: TextAlign.center,
              ),
            ],
          ),

        ...buses.map((bus) {
          return BusCard(
            bus: bus,

            onTap: () async {
              await Navigator.push(
                context,

                MaterialPageRoute(
                  builder: (_) => LiveBusScreen(
                    bus: bus,
                  ),
                ),
              );

              if (mounted) {
                setState(() {});
              }
            },
          );
        }),
      ],
    );
  }
}