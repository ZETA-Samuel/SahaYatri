import 'package:material_ui/material_ui.dart';

import '../services/driver_services.dart';
import '../theme/driver_theme.dart';
import '../widgets/driver_widgets.dart';

class TripUpdates extends StatefulWidget {
  const TripUpdates({super.key});

  @override
  State<TripUpdates> createState() =>
      _TripUpdatesState();
}

class _TripUpdatesState extends State<TripUpdates> {
  final service = DriverService.instance;

  late String crowd;
  late int delay;

  late TextEditingController noteController;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    crowd = service.crowdLevel;
    delay = service.delayMinutes;

    noteController = TextEditingController(
      text: service.passengerNote,
    );
  }

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  Future<void> saveUpdate() async {
    if (isSaving) return;

    setState(() {
      isSaving = true;
    });

    try {
      await service.updateTrip(
        crowd: crowd,
        delay: delay,
        note: noteController.text.trim(),
      );

      if (!mounted) return;

      driverMessage(
        context,
        'Trip update saved locally.',
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      driverMessage(
        context,
        'Unable to save update.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Widget crowdOption({
    required String title,
    required String description,
    required Color color,
  }) {
    final selected = crowd == title;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),

      child: InkWell(
        borderRadius: BorderRadius.circular(12),

        onTap: () {
          setState(() {
            crowd = title;
          });
        },

        child: Container(
          padding: const EdgeInsets.all(14),

          decoration: BoxDecoration(
            color: selected
                ? DriverColors.accent
                : DriverColors.background,

            borderRadius: BorderRadius.circular(12),

            border: Border.all(
              color: selected
                  ? DriverColors.primary
                  : Colors.transparent,
            ),
          ),

          child: Row(
            children: [
              Icon(
                Icons.circle,
                color: color,
                size: 12,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Text(
                      title,

                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      description,

                      style: const TextStyle(
                        fontSize: 12,
                        color:
                            DriverColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),

              if (selected)
                const Icon(
                  Icons.check,
                  color: DriverColors.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final route = service.currentRoute;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver home'),
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),

          children: [
            const DriverHeading(
              eyebrow: 'Live service',
              title: 'Trip updates',

              subtitle:
                  'Manage crowd levels and service delays.',
            ),

            if (route != null)
              DriverCard(
                child: Row(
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
                              fontWeight: FontWeight.w700,
                            ),
                          ),

                          Text(
                            '${route.direction} · Demo trip',

                            style: const TextStyle(
                              fontSize: 12,

                              color: DriverColors
                                  .secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const DriverBadge(text: 'Demo'),
                  ],
                ),
              ),

            const SizedBox(height: 18),

            DriverCard(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  const DriverSection(
                    title: 'Crowd level',
                  ),

                  const SizedBox(height: 14),

                  crowdOption(
                    title: 'Seats available',

                    description:
                        'Passengers can find a seat.',

                    color: DriverColors.available,
                  ),

                  crowdOption(
                    title: 'Standing room',

                    description:
                        'Few or no seats remaining.',

                    color: DriverColors.moderate,
                  ),

                  crowdOption(
                    title: 'At capacity',

                    description:
                        'No room for more passengers.',

                    color: DriverColors.crowded,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            DriverCard(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  const DriverSection(
                    title: 'Service delay',
                  ),

                  const SizedBox(height: 14),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,

                    children: [0, 5, 10, 15].map(
                      (minutes) {
                        return ChoiceChip(
                          label: Text(
                            minutes == 0
                                ? 'No delay'
                                : '$minutes min',
                          ),

                          selected: delay == minutes,

                          selectedColor:
                              DriverColors.accent,

                          onSelected: (_) {
                            setState(() {
                              delay = minutes;
                            });
                          },
                        );
                      },
                    ).toList(),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    'Passenger note (optional)',

                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: noteController,
                    maxLines: 4,

                    decoration: const InputDecoration(
                      hintText:
                          'Add a reason for the delay...',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            const DriverNotice(
              text:
                  'Only update when safely parked. '
                  'Changes are currently stored locally.',
            ),

            const SizedBox(height: 18),

            DriverButton(
              text: isSaving
                  ? 'Saving...'
                  : 'Save trip update',

              icon: Icons.send_outlined,

              onPressed: isSaving
                  ? null
                  : saveUpdate,
            ),
          ],
        ),
      ),
    );
  }
}