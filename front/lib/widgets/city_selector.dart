import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class CitySelector extends StatelessWidget {
  const CitySelector({super.key});

  static const List<String> cities = [
    'Pokhara',
    'Kathmandu',
    'Lalitpur',
    'Bhaktapur',
    'Bharatpur',
    'Butwal',
    'Dharan',
    'Biratnagar',
    'Hetauda',
    'Birgunj',
    'Dhangadhi',
    'Nepalgunj',
    'Itahari',
  ];

  void showCitySelector(BuildContext context) {
    showModalBottomSheet(
      context: context,

      backgroundColor: AppColors.background,

      isScrollControlled: true,

      useSafeArea: true,

      showDragHandle: true,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),

      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.40,
          maxChildSize: 0.90,

          expand: false,

          builder: (context, scrollController) {
            return Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                  ),

                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Select your city',

                          style: TextStyle(
                            fontFamily: 'GoogleSans',
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.8,
                            color: AppColors.primary,
                          ),
                        ),
                      ),

                      IconButton(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                        },

                        icon: const Icon(
                          Icons.close_rounded,
                        ),
                      ),
                    ],
                  ),
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 22,
                  ),

                  child: Text(
                    'Currently serving Pokhara.',

                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Expanded(
                  child: ListView.separated(
                    controller: scrollController,

                    padding: const EdgeInsets.fromLTRB(
                      20,
                      0,
                      20,
                      25,
                    ),

                    itemCount: cities.length,

                    separatorBuilder: (context, index) {
                      return const SizedBox(height: 10);
                    },

                    itemBuilder: (context, index) {
                      final city = cities[index];

                      final isAvailable =
                          city == 'Pokhara';

                      return Material(
                        color: isAvailable
                            ? AppColors.secondary
                            : AppColors.surface,

                        borderRadius:
                            BorderRadius.circular(16),

                        child: InkWell(
                          borderRadius:
                              BorderRadius.circular(16),

                          onTap: () {
                            Navigator.pop(sheetContext);

                            if (!isAvailable) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Sahayatri is coming '
                                    'soon to $city!',
                                  ),

                                  backgroundColor:
                                      AppColors.primary,

                                  behavior:
                                      SnackBarBehavior.floating,

                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(
                                      14,
                                    ),
                                  ),

                                  duration:
                                      const Duration(
                                    seconds: 2,
                                  ),
                                ),
                              );
                            }
                          },

                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 18,
                            ),

                            child: Row(
                              children: [
                                Icon(
                                  isAvailable
                                      ? Icons.location_on_rounded
                                      : Icons.location_on_outlined,

                                  color: isAvailable
                                      ? AppColors.primary
                                      : AppColors.textSecondary,

                                  size: 24,
                                ),

                                const SizedBox(width: 14),

                                Expanded(
                                  child: Text(
                                    city,

                                    style: TextStyle(
                                      fontFamily: 'GoogleSans',

                                      fontSize: 16,

                                      fontWeight: isAvailable
                                          ? FontWeight.w700
                                          : FontWeight.w500,

                                      color: isAvailable
                                          ? AppColors.primary
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ),

                                if (isAvailable)
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.primary,
                                    size: 24,
                                  )
                                else
                                  Container(
                                    padding:
                                        const EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 6,
                                    ),

                                    decoration: BoxDecoration(
                                      color:
                                          const Color(0xFFEDF1F7),

                                      borderRadius:
                                          BorderRadius.circular(
                                        20,
                                      ),
                                    ),

                                    child: const Text(
                                      'Coming Soon',

                                      style: TextStyle(
                                        fontFamily: 'GoogleSans',

                                        fontSize: 11,

                                        fontWeight:
                                            FontWeight.w600,

                                        color: AppColors.accent,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),

      child: InkWell(
        borderRadius: BorderRadius.circular(15),

        onTap: () {
          showCitySelector(context);
        },

        child: const Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 10,
          ),

          child: Row(
            mainAxisSize: MainAxisSize.min,

            children: [
              Icon(
                Icons.location_on_outlined,
                size: 21,
                color: AppColors.primary,
              ),

              SizedBox(width: 4),

              Text(
                'Pokhara',

                style: TextStyle(
                  fontFamily: 'GoogleSans',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),

              SizedBox(width: 3),

              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 21,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}