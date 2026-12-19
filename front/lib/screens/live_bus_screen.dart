//AI

import 'package:material_ui/material_ui.dart';

import '../models/bus_model.dart';
import '../models/route_model.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../widgets/map_widget.dart';
import '../widgets/primary_button.dart';

class LiveBusScreen extends StatefulWidget {
  final BusModel bus;
  final RouteModel? route;

  const LiveBusScreen({
    super.key,
    required this.bus,
    this.route,
  });

  @override
  State<LiveBusScreen> createState() =>
      _LiveBusScreenState();
}

class _LiveBusScreenState
    extends State<LiveBusScreen> {

  bool boarded = false;

  void confirmBoarding() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,

      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                const Text('BOARDING CHECK'),

                const SizedBox(height: 12),

                Text(
                  'Are you on bus '
                  '${widget.bus.busNumber}?',

                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall,
                ),

                const SizedBox(height: 12),

                const Text(
                  'Confirm only if you have boarded '
                  'this bus.',
                ),

                const SizedBox(height: 20),

                PrimaryButton(
                  text: "Yes, I'm on board",

                  onPressed: () {
                    ApiService.confirmBoarding(
                      widget.bus,
                    );

                    setState(() {
                      boarded = true;
                    });

                    Navigator.pop(sheetContext);
                  },
                ),

                const SizedBox(height: 12),

                PrimaryButton(
                  text: 'No, not on this bus',

                  secondary: true,

                  onPressed: () {
                    Navigator.pop(sheetContext);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bus = widget.bus;

    final route = widget.route ??
        ApiService.getRoute(bus.routeId);

    final saved = ApiService.savedBuses.contains(bus);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live bus'),

        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                ApiService.toggleSaved(bus);
              });
            },

            icon: Icon(
              saved
                  ? Icons.bookmark
                  : Icons.bookmark_border,
            ),
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),

        children: [
          Text(
            'BUS ${bus.busNumber} • DEMO TRACKING',
          ),

          const SizedBox(height: 10),

          Text(
            'Towards ${route.destination.name}',

            style: Theme.of(context)
                .textTheme
                .headlineLarge,
          ),

          const SizedBox(height: 20),

          MapWidget(
            route: route,
            bus: bus,
          ),

          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.all(18),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  'Arrives at ${route.origin.name}',

                  style: Theme.of(context)
                      .textTheme
                      .titleMedium,
                ),

                const SizedBox(height: 8),

                Text(
                  '${bus.arrivalTime} min',

                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall,
                ),

                const SizedBox(height: 8),

                Text(
                  '${bus.passengerCount}'
                  ' / ${bus.capacity} passengers',
                ),

                Text(bus.crowdLabel),
              ],
            ),
          ),

          if (bus.isOvercrowded) ...[
            const SizedBox(height: 15),

            Container(
              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: AppColors.lightRed,
                borderRadius: BorderRadius.circular(15),
              ),

              child: const Text(
                'Overcrowding detected. '
                'Consider another bus.',

                style: TextStyle(
                  color: AppColors.crowded,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],

          const SizedBox(height: 20),

          Text(
            'Stop-to-stop times',

            style: Theme.of(context)
                .textTheme
                .headlineSmall,
          ),

          ...route.stops.asMap().entries.map((entry) {
            final index = entry.key;
            final stop = entry.value;

            final minutes = route.stops.length > 1
                ? (route.estimatedTime /
                        (route.stops.length - 1))
                    .round()
                : 0;

            return ListTile(
              leading: const Icon(
                Icons.radio_button_checked,
              ),

              title: Text(stop.name),

              subtitle: Text(
                index == 0
                    ? 'Pickup stop'
                    : 'Approx. $minutes min '
                        'from previous stop',
              ),
            );
          }),

          const SizedBox(height: 18),

          PrimaryButton(
            text: boarded
                ? 'Boarding confirmed'
                : 'Confirm boarding',

            onPressed: () {
              if (!boarded) {
                confirmBoarding();
              }
            },
          ),
        ],
      ),
    );
  }
}