//AI

import 'package:material_ui/material_ui.dart';

import '../models/bus_model.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../widgets/primary_button.dart';


class FareComplaint extends StatefulWidget {
  final BusModel bus;

  const FareComplaint({
    super.key,
    required this.bus,
  });

  @override
  State<FareComplaint> createState() =>
      _FareComplaintState();
}

class _FareComplaintState extends State<FareComplaint> {
  final amount = TextEditingController();
  final details = TextEditingController();

  @override
  void dispose() {
    amount.dispose();
    details.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final route = ApiService.getRoute(
      widget.bus.routeId,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Write a complaint'),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),

        children: [
          const Text(
            'STEP 2 OF 2',

            style: TextStyle(
              color: AppColors.accent,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            'What happened?',

            style: Theme.of(context)
                .textTheme
                .headlineLarge,
          ),

          const SizedBox(height: 10),

          const Text(
            'Tell us how you were overcharged.',
          ),

          const SizedBox(height: 20),

          Card(
            color: Colors.white,
            elevation: 0,

            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.secondary,

                child: Text(
                  widget.bus.busNumber,

                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),

              title: Text(
                '${route.origin.name} → '
                '${route.destination.name}',
              ),

              subtitle: Text(widget.bus.vehicleNumber),
            ),
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(16),

            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(16),
            ),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                const Text(
                  'Full-route standard fare',

                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'NPR ${route.standardFare.toStringAsFixed(2)}',

                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: AppColors.available,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Student fare: NPR '
                  '${route.studentFare.toStringAsFixed(2)}',
                ),

                const SizedBox(height: 5),

                const Text(
                  '45% discount with a valid student ID.',

                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          TextField(
            controller: amount,

            keyboardType:
                const TextInputType.numberWithOptions(
              decimal: true,
            ),

            decoration: const InputDecoration(
              labelText: 'Amount charged (optional)',
              prefixText: 'NPR ',
              hintText: 'Enter the amount you paid',
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: details,

            maxLines: 5,

            decoration: const InputDecoration(
              labelText: 'Complaint details',
              alignLabelWithHint: true,

              hintText:
                  'Describe what happened and whether '
                  'you showed a valid student ID.',
            ),
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(16),

            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(16),
            ),

            child: const Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 22,
                ),

                SizedBox(width: 12),

                Expanded(
                  child: Text(
                    'Intended recipient: Transport '
                    'authority. Demo reports are '
                    'stored locally.',
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          PrimaryButton(
            text: 'Save complaint',
            icon: Icons.send_outlined,

            onPressed: () {
              if (details.text.trim().isEmpty) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Enter complaint details.',
                    ),
                  ),
                );

                return;
              }

              final reference =
                  ApiService.submitReport(
                bus: widget.bus,
                type: 'Fare complaint',

                description:
                    '${details.text}\n'
                    'Amount charged: ${amount.text}',
              );

              Navigator.pushReplacement(
                context,

                MaterialPageRoute(
                  builder: (_) => ComplaintSuccess(
                    reference: reference,
                    bus: widget.bus,
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class ComplaintSuccess extends StatelessWidget {
  final String reference;
  final BusModel bus;

  const ComplaintSuccess({
    super.key,
    required this.reference,
    required this.bus,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complaint saved'),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),

        children: [
          Container(
            padding: const EdgeInsets.all(24),

            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(20),
            ),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: AppColors.available,
                  size: 55,
                ),

                const SizedBox(height: 20),

                const Text(
                  'Fare complaint saved',

                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Your complaint has been '
                  'recorded locally.',
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Report details',

            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          Card(
            elevation: 0,
            color: Colors.white,

            child: Column(
              children: [
                ListTile(
                  title: const Text('Bus number'),
                  trailing: Text(bus.busNumber),
                ),

                const Divider(),

                ListTile(
                  title: const Text('Vehicle number'),
                  trailing: Text(bus.vehicleNumber),
                ),

                const Divider(),

                ListTile(
                  title: const Text('Reference ID'),
                  trailing: Text(reference),
                ),
              ],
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