//AI

import 'package:material_ui/material_ui.dart';

import '../../models/bus_model.dart';
import '../../theme/app_colors.dart';
import '../../widgets/primary_button.dart';

class LostItemSuccess extends StatelessWidget {
  final BusModel bus;
  final String reference;

  const LostItemSuccess({
    super.key,
    required this.bus,
    required this.reference,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report saved'),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),

        children: [
          Container(
            padding: const EdgeInsets.all(24),

            decoration: BoxDecoration(
              color: AppColors.lightGreen,

              borderRadius: BorderRadius.circular(22),
            ),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: AppColors.available,
                  size: 55,
                ),

                const SizedBox(height: 20),

                Text(
                  'Lost-item report saved',

                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall,
                ),

                const SizedBox(height: 12),

                Text(
                  'Your report for bus '
                  '${bus.busNumber} has been '
                  'saved locally.',
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          Text(
            'Report details',

            style: Theme.of(context)
                .textTheme
                .headlineSmall,
          ),

          const SizedBox(height: 16),

          Card(
            elevation: 0,
            color: Colors.white,

            child: Column(
              children: [
                ListTile(
                  title: const Text('Bus number'),
                  trailing: Text(bus.busNumber),
                ),

                const Divider(height: 1),

                ListTile(
                  title: const Text('Vehicle number'),
                  trailing: Text(bus.vehicleNumber),
                ),

                const Divider(height: 1),

                ListTile(
                  title: const Text('Reference ID'),

                  trailing: Text(
                    reference,

                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(16),

            decoration: BoxDecoration(
              color: AppColors.secondary,

              borderRadius: BorderRadius.circular(16),
            ),

            child: const Text(
              'Keep your reference ID for follow-up. '
              'Driver notifications require backend '
              'integration.',
            ),
          ),

          const SizedBox(height: 25),

          PrimaryButton(
            text: 'Back to home',

            onPressed: () {
              Navigator.popUntil(
                context,
                (route) => route.isFirst,
              );
            },
          ),
        ],
      ),
    );
  }
}