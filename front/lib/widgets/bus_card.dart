import 'package:material_ui/material_ui.dart';

import '../models/bus_model.dart';
import '../theme/app_colors.dart';

class BusCard extends StatelessWidget {
  final BusModel bus;
  final VoidCallback onTap;
  final String? destination;

  const BusCard({
    super.key,
    required this.bus,
    required this.onTap,
    this.destination,
  });

  Color get statusColor {
    switch (bus.crowdStatus) {
      case CrowdStatus.available:
        return AppColors.available;

      case CrowdStatus.moderate:
        return AppColors.moderate;

      case CrowdStatus.crowded:
        return AppColors.crowded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,

          borderRadius: BorderRadius.circular(15),

          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 14,
            ),

            child: Row(
              children: [
                Container(
                  width: 55,
                  height: 39,

                  alignment: Alignment.center,

                  decoration: BoxDecoration(
                    color: AppColors.secondary,

                    borderRadius:
                        BorderRadius.circular(10),
                  ),

                  child: Text(
                    bus.busNumber,

                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Text(
                        destination ??
                            bus.destination,

                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Row(
                        children: [
                          Icon(
                            Icons.circle,
                            size: 9,
                            color: statusColor,
                          ),

                          const SizedBox(width: 6),

                          Expanded(
                            child: Text(
                              bus.crowdLabel,

                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors
                                    .textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Text(
                  '${bus.arrivalTime} min',

                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),

        const Divider(height: 1),
      ],
    );
  }
}