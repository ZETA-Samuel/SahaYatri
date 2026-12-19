//ALL AI

import 'package:material_ui/material_ui.dart';

import '../../models/location_model.dart';
import '../../models/bus_model.dart';
import '../../services/api_service.dart';
import '../../services/location_service.dart';
import '../../widgets/search_card.dart';
import '../../widgets/primary_button.dart';
import '../../theme/app_colors.dart';

import '../fare_complaint.dart';

class FindComplaintRide extends StatefulWidget {
  const FindComplaintRide({super.key});

  @override
  State<FindComplaintRide> createState() =>
      _FindComplaintRideState();
}

class _FindComplaintRideState
    extends State<FindComplaintRide> {
  LocationModel from =
      LocationService.getDemoLocation();

  LocationModel? to;

  TimeOfDay selectedTime = TimeOfDay.now();

  List<BusModel> results = [];

  bool searched = false;

  Future<void> selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );

    if (time != null && mounted) {
      setState(() {
        selectedTime = time;
        searched = false;
        results = [];
      });
    }
  }

  void searchBuses() {
    if (to == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select a destination.'),
        ),
      );

      return;
    }

    final buses = ApiService.findBuses(from, to!);

    final minutes =
        selectedTime.hour * 60 + selectedTime.minute;

    setState(() {
      searched = true;

      results = buses.where((bus) {
        if (selectedTime.hour < 6 ||
            selectedTime.hour >= 21) {
          return false;
        }

        final difference =
            (minutes - bus.id * 5) % 30;

        return difference <= 10 ||
            difference >= 20;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find a ride'),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),

        children: [
          const Text(
            'FARE COMPLAINT',

            style: TextStyle(
              color: AppColors.accent,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            'Find your ride',

            style: Theme.of(context)
                .textTheme
                .headlineLarge,
          ),

          const SizedBox(height: 12),

          const Text(
            'Search for a bus that matches '
            'where and when you travelled.',
          ),

          const SizedBox(height: 22),

          SearchCard(
            from: from,
            to: to,

            onChanged: (origin, destination) {
              setState(() {
                from = origin;
                to = destination;
                searched = false;
                results = [];
              });
            },
          ),

          const SizedBox(height: 15),

          Card(
            elevation: 0,
            color: Colors.white,

            child: ListTile(
              leading: const Icon(
                Icons.access_time_rounded,
              ),

              title: const Text(
                'Approximate pickup time',
              ),

              subtitle: Text(
                selectedTime.format(context),
              ),

              trailing: const Icon(
                Icons.keyboard_arrow_down,
              ),

              onTap: selectTime,
            ),
          ),

          const SizedBox(height: 18),

          PrimaryButton(
            text: 'Search buses',
            icon: Icons.search,
            onPressed: searchBuses,
          ),

          const SizedBox(height: 25),

          if (searched) ...[
            Text(
              'Matching buses',

              style: Theme.of(context)
                  .textTheme
                  .headlineSmall,
            ),

            const SizedBox(height: 10),

            Text(
              '${results.length} found • Demo schedule',
            ),

            if (results.isEmpty)
              const Text('No matching buses found.'),
          ],

          ...results.map((bus) {
            return Card(
              elevation: 0,
              color: Colors.white,

              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.secondary,

                  child: Text(bus.busNumber),
                ),

                title: Text(
                  '${from.name} → ${to!.name}',
                ),

                subtitle: Text(
                  '${bus.vehicleNumber} • '
                  '${selectedTime.format(context)}',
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
        ],
      ),
    );
  }
}