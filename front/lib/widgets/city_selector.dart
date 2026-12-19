import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class CitySelector extends StatelessWidget {
  const CitySelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),

      child: Row(
        mainAxisSize: MainAxisSize.min,

        children: const [
          Icon(
            Icons.location_on_outlined,
            size: 21,
            color: AppColors.primary,
          ),

          SizedBox(width: 4),

          Text(
            'Pokhara',

            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}