import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

class CitySelector extends StatelessWidget {
  const CitySelector({super.key});

  static const List<String> cities = [
    'Pokhara',
    'Kathmandu',
    'Lalitpur',
    'Bhaktapur',
    'Chitwan',
    'Butwal',
    'Dharan',
    'Biratnagar',
    'Birgunj',
    'Hetauda',
    'Nepalgunj',
  ];

  void showCitySelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      isScrollControlled: true,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(26),
        ),
      ),

      builder: (context) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.55,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(24, 0, 24, 16),

                  child: Text(
                    'Select city',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),

                const Divider(height: 1),

                Expanded(
                  child: ListView.builder(
                    itemCount: cities.length,

                    itemBuilder: (context, index) {
                      final city = cities[index];
                      final isAvailable = city == 'Pokhara';

                      return ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 4,
                        ),

                        leading: Icon(
                          Icons.location_on_outlined,
                          color: isAvailable
                              ? AppColors.primary
                              : AppColors.secondaryText,
                        ),

                        title: Text(
                          city,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                            color: isAvailable
                                ? AppColors.primary
                                : AppColors.secondaryText,
                          ),
                        ),

                        trailing: isAvailable
                            ? const Icon(
                                Icons.check_circle,
                                color: AppColors.available,
                              )
                            : Container(
                                padding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),

                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius:
                                      BorderRadius.circular(8),
                                ),

                                child: const Text(
                                  'Coming soon',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                              ),

                        enabled: isAvailable,

                        onTap: isAvailable
                            ? () => Navigator.pop(context)
                            : null,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),

      onTap: () => showCitySelector(context),

      child: const Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),

        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 24,
            ),

            SizedBox(width: 5),

            Text(
              'Pokhara',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),

            SizedBox(width: 3),

            Icon(
              Icons.keyboard_arrow_down,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}