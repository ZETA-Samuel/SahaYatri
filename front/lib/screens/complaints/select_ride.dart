//ALL AI

import 'package:material_ui/material_ui.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';

import 'find_ride.dart';
import '../fare_complaint.dart';

class SelectComplaintRide extends StatelessWidget {
  const SelectComplaintRide({super.key});

  @override
  Widget build(BuildContext context) {
    final history = ApiService.history.where((ride) {
      return DateTime.now().difference(ride.time) <
          const Duration(days: 7);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fare complaints'),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),

        children: [
          const Text(
            'STEP 1 OF 2',

            style: TextStyle(
              fontSize: 12,
              color: AppColors.accent,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            'Which ride was it?',

            style: Theme.of(context)
                .textTheme
                .headlineLarge,
          ),

          const SizedBox(height: 12),

          const Text(
            'Choose the ride where you were '
            'charged an unfair fare.',
          ),

          const SizedBox(height: 22),

          Card(
            color: Colors.white,
            elevation: 0,

            child: ListTile(
              leading: const Icon(Icons.search),

              title: const Text(
                'Search by route and time',
              ),

              subtitle: const Text(
                'Enter pickup, destination and time.',
              ),

              trailing: const Icon(
                Icons.chevron_right,
              ),

              onTap: () {
                Navigator.push(
                  context,

                  MaterialPageRoute(
                    builder: (_) =>
                        const FindComplaintRide(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 25),

          Row(
            children: [
              Expanded(
                child: Text(
                  'Ride history',

                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall,
                ),
              ),

              const Text(
                'PAST 7 DAYS',

                style: TextStyle(
                  color: AppColors.accent,
                  fontSize: 12,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          if (history.isEmpty)
            const Text('No recent rides found.'),

          ...history.map((ride) {
            final bus = ride.bus;

            final route = ApiService.getRoute(
              bus.routeId,
            );

            return Card(
              elevation: 0,
              color: Colors.white,

              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.secondary,

                  child: Text(
                    bus.busNumber,

                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                title: Text(
                  '${route.origin.name} → '
                  '${route.destination.name}',
                ),

                subtitle: Text(
                  '${ride.time.day}/${ride.time.month} '
                  '${ride.time.hour}:'
                  '${ride.time.minute.toString().padLeft(2, '0')}',
                ),

                trailing: const Icon(
                  Icons.chevron_right,
                ),

                onTap: () {
                  Navigator.push(
                    context,

                    MaterialPageRoute(
                      builder: (_) => FareComplaint(
                        bus: bus,
                      ),
                    ),
                  );
                },
              ),
            );
          }),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(16),

            decoration: BoxDecoration(
              color: AppColors.secondary,

              borderRadius: BorderRadius.circular(16),
            ),

            child: const Text(
              'Your complaint is intended for the '
              'transport authority. Delivery is '
              'disabled in demo mode.',
            ),
          ),
        ],
      ),
    );
  }
}