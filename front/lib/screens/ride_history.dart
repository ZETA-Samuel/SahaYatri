//AI

import 'package:material_ui/material_ui.dart';

import '../services/api_service.dart';
import '../theme/app_colors.dart';

import 'fare_complaint.dart';
import 'lost_items/lost_item_form.dart';

class RideHistory extends StatelessWidget {
  const RideHistory({super.key});

  @override
  Widget build(BuildContext context) {
    final history = ApiService.history.where((ride) {
      return DateTime.now().difference(ride.time) <
          const Duration(days: 7);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My rides'),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),

        children: [
          const Text(
            'PAST 7 DAYS',

            style: TextStyle(
              color: AppColors.accent,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            'Your recent rides',

            style: Theme.of(context)
                .textTheme
                .headlineLarge,
          ),

          const SizedBox(height: 22),

          if (history.isEmpty)
            const Center(
              child: Text('No recent rides found.'),
            ),

          ...history.map((ride) {
            final bus = ride.bus;

            final route = ApiService.getRoute(
              bus.routeId,
            );

            return Card(
              color: Colors.white,
              elevation: 0,

              margin: const EdgeInsets.only(
                bottom: 16,
              ),

              child: Padding(
                padding: const EdgeInsets.all(14),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,

                      leading: CircleAvatar(
                        backgroundColor:
                            AppColors.secondary,

                        child: Text(bus.busNumber),
                      ),

                      title: Text(
                        '${route.origin.name} → '
                        '${route.destination.name}',
                      ),

                      subtitle: Text(
                        '${ride.time.day}/'
                        '${ride.time.month}/'
                        '${ride.time.year} • '
                        '${ride.time.hour}:'
                        '${ride.time.minute.toString().padLeft(2, '0')}',
                      ),
                    ),

                    const Divider(),

                    Text(
                      'Full-route fare: NPR '
                      '${route.standardFare.toStringAsFixed(2)}',

                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 8,

                      children: [
                        TextButton.icon(
                          icon: const Icon(
                            Icons.receipt_long_outlined,
                            size: 18,
                          ),

                          label: const Text(
                            'Fare complaint',
                          ),

                          onPressed: () {
                            Navigator.push(
                              context,

                              MaterialPageRoute(
                                builder: (_) =>
                                    FareComplaint(
                                  bus: bus,
                                ),
                              ),
                            );
                          },
                        ),

                        TextButton.icon(
                          icon: const Icon(
                            Icons.work_outline,
                            size: 18,
                          ),

                          label: const Text(
                            'Lost item',
                          ),

                          onPressed: () {
                            Navigator.push(
                              context,

                              MaterialPageRoute(
                                builder: (_) =>
                                    LostItemForm(
                                  bus: bus,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}