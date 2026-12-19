//AI

import 'package:material_ui/material_ui.dart';

import '../models/location_model.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../widgets/bus_card.dart';
import '../widgets/primary_button.dart';

import 'live_bus_screen.dart';

class RouteResults extends StatelessWidget {
  final LocationModel from;
  final LocationModel? to;

  const RouteResults({
    super.key,
    required this.from,
    this.to,
  });

  @override
  Widget build(BuildContext context) {
    final buses = to == null
        ? ApiService.getNearbyBuses()
        : ApiService.findBuses(from, to!);

    return ListView(
      padding: const EdgeInsets.all(20),

      children: [
        const Text('TRIP PLANNER'),

        const SizedBox(height: 8),

        Text(
          'Choose a route',

          style: Theme.of(context)
              .textTheme
              .headlineLarge,
        ),

        const SizedBox(height: 8),

        const Text(
          'Compare journey times, crowding and fares.',
        ),

        const SizedBox(height: 20),

        if (to != null)
          Text(
            '${from.name} → ${to!.name}',

            style: Theme.of(context)
                .textTheme
                .titleMedium,
          ),

        const SizedBox(height: 15),

        if (buses.isEmpty)
          const Text(
            'No direct buses available. '
            'Try another destination.',
          ),

        ...buses.map((bus) {
          final route = to == null
              ? ApiService.getRoute(bus.routeId)
              : ApiService.getTrip(bus, from, to!);

          void openBus() {
            Navigator.push(
              context,

              MaterialPageRoute(
                builder: (_) => LiveBusScreen(
                  bus: bus,
                  route: route,
                ),
              ),
            );
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 18),

            padding: const EdgeInsets.all(16),

            decoration: BoxDecoration(
              color: Colors.white,

              borderRadius: BorderRadius.circular(20),
            ),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                BusCard(
                  bus: bus,
                  destination: route.destination.name,
                  onTap: openBus,
                ),

                const SizedBox(height: 14),

                Text(route.routeName),

                const SizedBox(height: 10),

                Text(
                  '${route.distanceKm.toStringAsFixed(1)} km'
                  ' • ${route.estimatedTime} min',
                ),

                const SizedBox(height: 18),

                Text(
                  'Standard fare     '
                  'NPR ${route.standardFare.toStringAsFixed(2)}',

                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Student fare       '
                  'NPR ${route.studentFare.toStringAsFixed(2)}',

                  style: const TextStyle(
                    color: AppColors.available,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  '45% discount with a valid student ID.',

                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 18),

                PrimaryButton(
                  text: 'View route & live bus',
                  onPressed: openBus,
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}