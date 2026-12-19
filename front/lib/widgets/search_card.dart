import 'package:material_ui/material_ui.dart';

import '../models/location_model.dart';
import '../services/location_service.dart';
import '../theme/app_colors.dart';

class SearchCard extends StatelessWidget {
  final LocationModel from;
  final LocationModel? to;

  final void Function(
    LocationModel,
    LocationModel?,
  ) onChanged;

  const SearchCard({
    super.key,
    required this.from,
    required this.to,
    required this.onChanged,
  });

  Future<void> selectLocation(
    BuildContext context,
    bool isOrigin,
  ) async {
    final result =
        await showModalBottomSheet<LocationModel>(
      context: context,
      showDragHandle: true,

      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,

            padding: const EdgeInsets.all(16),

            children: [
              Text(
                isOrigin
                    ? 'Select starting point'
                    : 'Select destination',

                style: Theme.of(context)
                    .textTheme
                    .headlineSmall,
              ),

              const SizedBox(height: 15),

              if (!isOrigin)
                ListTile(
                  leading: const Icon(Icons.clear),
                  title: const Text(
                    'Clear destination',
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    onChanged(from, null);
                  },
                ),

              ...LocationService.getLocations()
                  .map((location) {
                return ListTile(
                  enabled: location.id !=
                      (isOrigin ? to?.id : from.id),

                  leading: const Icon(
                    Icons.location_on_outlined,
                  ),

                  title: Text(location.name),

                  onTap: () {
                    Navigator.pop(context, location);
                  },
                );
              }),
            ],
          ),
        );
      },
    );

    if (result == null) return;

    if (isOrigin) {
      onChanged(result, to);
    } else {
      onChanged(from, result);
    }
  }

  Widget locationField(
    BuildContext context,
    bool isOrigin,
  ) {
    return InkWell(
      onTap: () {
        selectLocation(context, isOrigin);
      },

      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 12,
        ),

        child: Row(
          children: [
            Icon(
              isOrigin
                  ? Icons.my_location_rounded
                  : Icons.location_on_outlined,

              size: 26,
            ),

            const SizedBox(width: 15),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Text(
                    isOrigin ? 'From' : 'To',

                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    isOrigin
                        ? from.name
                        : to?.name ??
                            'Enter destination',

                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,

                      color: !isOrigin && to == null
                          ? AppColors.textSecondary
                          : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 6,
      ),

      decoration: BoxDecoration(
        color: AppColors.surface,

        borderRadius: BorderRadius.circular(20),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                locationField(context, true),

                const Divider(
                  height: 1,
                  indent: 42,
                ),

                locationField(context, false),
              ],
            ),
          ),

          IconButton(
            onPressed: to == null
                ? null
                : () {
                    onChanged(to!, from);
                  },

            icon: const Icon(
              Icons.swap_vert_rounded,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }
}