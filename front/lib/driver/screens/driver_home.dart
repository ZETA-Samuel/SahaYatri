import 'package:material_ui/material_ui.dart';

import '../services/driver_services.dart';
import '../theme/driver_theme.dart';
import '../widgets/driver_widgets.dart';
import '../widgets/driver_map.dart';

import 'trip_updates.dart';
import 'report_details.dart';

class DriverHome extends StatelessWidget {
  final VoidCallback onViewInbox;
  final VoidCallback onViewRoutes;

  const DriverHome({
    super.key,
    required this.onViewInbox,
    required this.onViewRoutes,
  });

  void openUpdates(BuildContext context) {
    Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) => const TripUpdates(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = DriverService.instance;

    return ListenableBuilder(
      listenable: service,

      builder: (context, child) {
        final route = service.currentRoute;

        return ListView(
          padding: const EdgeInsets.all(18),

          children: [
            const DriverHeading(
              eyebrow: 'Pokhara transit',
              title: 'Driver home',

              subtitle:
                  'Track your trip and manage '
                  'passenger updates.',
            ),

            const DriverSection(
              title: 'Current trip',
            ),

            const SizedBox(height: 12),

            if (route == null)
              DriverCard(
                child: Column(
                  children: [
                    const Text(
                      'No published route available.',
                    ),

                    TextButton(
                      onPressed: onViewRoutes,
                      child: const Text('Manage routes'),
                    ),
                  ],
                ),
              )
            else
              DriverCard(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Row(
                      children: [
                        DriverNumber(
                          number: route.number,
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,

                            children: [
                              Text(
                                route.name,

                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),

                              Text(
                                '${route.direction} · Demo trip',

                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall,
                              ),
                            ],
                          ),
                        ),

                        const DriverBadge(
                          text: 'Demo',
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    DriverMap(
  key: ValueKey(route.id),
  stops: route.stops,
  routeId: route.id,
  height: 340,
),

                    const SizedBox(height: 15),

                    const Text(
                      'NEXT STOP · DEMO',

                      style: TextStyle(
                        fontSize: 10,
                        color: DriverColors.secondaryText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      route.stops.length > 1
                          ? route.stops[1]
                          : 'Not available',

                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 22),

            const DriverSection(
              title: 'Quick updates',
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: quickCard(
                    context,
                    Icons.people_outline,
                    'Crowd level',
                    service.crowdLevel,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: quickCard(
                    context,
                    Icons.warning_amber_rounded,
                    'Service alert',

                    service.delayMinutes == 0
                        ? 'No delay'
                        : '${service.delayMinutes} min delay',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            DriverSection(
              title: 'Passenger inbox',
              action: 'View all ›',
              onTap: onViewInbox,
            ),

            if (service.reports.isEmpty)
              const DriverCard(
                child: Text('No passenger reports.'),
              )
            else
              ...service.reports.take(2).map(
                (report) => Padding(
                  padding: const EdgeInsets.only(
                    bottom: 8,
                  ),

                  child: DriverCard(
                    padding: EdgeInsets.zero,

                    child: ListTile(
                      leading: const Icon(
                        Icons.inventory_2_outlined,
                        color: DriverColors.primary,
                      ),

                      title: Text(
                        report.title,

                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      subtitle: Text(
                        '${report.type} · Bus '
                        '${report.busNumber}',
                      ),

                      trailing: DriverBadge(
                        text: report.status,
                        warning: report.status == 'New',
                      ),

                      onTap: () {
                        Navigator.push(
                          context,

                          MaterialPageRoute(
                            builder: (_) => ReportDetails(
                              report: report,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 12),

            const DriverNotice(
              text:
                  'Manage trip updates only when '
                  'the vehicle is safely parked.',
            ),
          ],
        );
      },
    );
  }

  Widget quickCard(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),

      onTap: () => openUpdates(context),

      child: DriverCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Icon(
              icon,
              color: DriverColors.primary,
            ),

            const SizedBox(height: 10),

            Text(
              title,

              style: const TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              subtitle,

              style: const TextStyle(
                fontSize: 12,
                color: DriverColors.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}