//AI

import 'package:material_ui/material_ui.dart';

import '../../models/bus_model.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/primary_button.dart';

import 'lost_item_success.dart';

class LostItemForm extends StatefulWidget {
  final BusModel bus;

  const LostItemForm({
    super.key,
    required this.bus,
  });

  @override
  State<LostItemForm> createState() =>
      _LostItemFormState();
}

class _LostItemFormState extends State<LostItemForm> {
  final itemController = TextEditingController();

  final descriptionController =
      TextEditingController();

  final contactController = TextEditingController();

  @override
  void dispose() {
    itemController.dispose();
    descriptionController.dispose();
    contactController.dispose();

    super.dispose();
  }

  void submitReport() {
    if (itemController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty ||
        contactController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all fields.'),
        ),
      );

      return;
    }

    final reference = ApiService.submitReport(
      bus: widget.bus,

      type: 'Lost item',

      description:
          'Item: ${itemController.text}\n'
          'Description: ${descriptionController.text}\n'
          'Contact: ${contactController.text}',
    );

    Navigator.pushReplacement(
      context,

      MaterialPageRoute(
        builder: (_) => LostItemSuccess(
          bus: widget.bus,
          reference: reference,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final route = ApiService.getRoute(
      widget.bus.routeId,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Describe your item'),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),

        children: [
          const Text(
            'STEP 2 OF 2',

            style: TextStyle(
              color: AppColors.accent,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            'What did you lose?',

            style: Theme.of(context)
                .textTheme
                .headlineLarge,
          ),

          const SizedBox(height: 10),

          const Text(
            'Give enough details to help the driver '
            'recognize your item.',
          ),

          const SizedBox(height: 22),

          const Text(
            'SELECTED RIDE',

            style: TextStyle(
              fontSize: 12,
              color: AppColors.accent,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Card(
            elevation: 0,
            color: Colors.white,

            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.secondary,

                child: Text(widget.bus.busNumber),
              ),

              title: Text(
                '${route.origin.name} → '
                '${route.destination.name}',
              ),

              subtitle: Text(
                widget.bus.vehicleNumber,
              ),
            ),
          ),

          const SizedBox(height: 20),

          TextField(
            controller: itemController,

            decoration: const InputDecoration(
              labelText: 'Item name',
              hintText: 'e.g. Black backpack',
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: descriptionController,

            maxLines: 5,

            decoration: const InputDecoration(
              labelText: 'Item description',

              alignLabelWithHint: true,

              hintText:
                  'Include colour, identifying features '
                  'and where you left it.',
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: contactController,

            keyboardType: TextInputType.phone,

            decoration: const InputDecoration(
              labelText: 'Demo contact number',

              prefixIcon: Icon(
                Icons.phone_outlined,
              ),
            ),
          ),

          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.all(16),

            decoration: BoxDecoration(
              color: AppColors.secondary,

              borderRadius: BorderRadius.circular(16),
            ),

            child: const Text(
              'Intended for the bus driver. '
              'Use fictional contact information '
              'during the demonstration.',
            ),
          ),

          const SizedBox(height: 22),

          PrimaryButton(
            text: 'Save lost-item report',
            icon: Icons.send_outlined,
            onPressed: submitReport,
          ),
        ],
      ),
    );
  }
}