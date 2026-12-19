//AI

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../services/api_service.dart';

import 'complaints/select_ride.dart';
import 'lost_items/select_ride.dart';

import 'ride_history.dart';
import 'saved_routes.dart';
import 'account_screen.dart';

class PassengerMenu extends StatelessWidget {
  const PassengerMenu({super.key});

  @override
  Widget build(BuildContext context) {
    void openPage(Widget page) {
      final navigator = Navigator.of(context);

      navigator.pop();

      navigator.push(
        MaterialPageRoute(
          builder: (_) => page,
        ),
      );
    }

    Widget menuItem({
      required IconData icon,
      required String title,
      required String subtitle,
      required VoidCallback onTap,
    }) {
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 4,
          vertical: 6,
        ),

        leading: Container(
          padding: const EdgeInsets.all(9),

          decoration: BoxDecoration(
            color: AppColors.secondary,

            borderRadius: BorderRadius.circular(12),
          ),

          child: Icon(
            icon,
            color: AppColors.primary,
            size: 22,
          ),
        ),

        title: Text(
          title,

          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text(
          subtitle,

          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),

        trailing: const Icon(
          Icons.chevron_right_rounded,
          size: 22,
        ),

        onTap: onTap,
      );
    }

    return Drawer(
      backgroundColor: AppColors.background,

      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),

          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'sahayatri.',

                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -1,
                    ),
                  ),
                ),

                IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },

                  icon: const Icon(Icons.close),
                ),
              ],
            ),

            const SizedBox(height: 25),

            const Text(
              'PASSENGER MENU',

              style: TextStyle(
                color: AppColors.accent,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              'How can I help?',

              style: Theme.of(context)
                  .textTheme
                  .headlineSmall,
            ),

            const SizedBox(height: 20),

            menuItem(
              icon: Icons.receipt_long_outlined,

              title: 'File a fare complaint',

              subtitle: 'Report an unfair fare.',

              onTap: () {
                openPage(
                  const SelectComplaintRide(),
                );
              },
            ),

            const Divider(),

            menuItem(
              icon: Icons.work_outline_rounded,

              title: 'Report a lost belonging',

              subtitle: 'Recover items left on a bus.',

              onTap: () {
                openPage(
                  const SelectLostItemRide(),
                );
              },
            ),

            const Divider(),

            menuItem(
              icon: Icons.history_rounded,

              title: 'My rides',

              subtitle: 'Review your past seven days.',

              onTap: () {
                openPage(
                  const RideHistory(),
                );
              },
            ),

            const Divider(),

            menuItem(
              icon: Icons.bookmark_border,

              title: 'Saved routes',

              subtitle: 'Open your regular trips.',

              onTap: () {
                openPage(
                  Scaffold(
                    appBar: AppBar(
                      title: const Text('Saved routes'),
                    ),

                    body: const SavedRoutes(),
                  ),
                );
              },
            ),

            const Divider(),

            menuItem(
              icon: Icons.person_outline,

              title: 'Passenger account',

              subtitle: 'Profile and preferences.',

              onTap: () {
                openPage(
                  const AccountScreen(),
                );
              },
            ),

            const Divider(),

            menuItem(
              icon: Icons.notifications_outlined,

              title: 'Notifications',

              subtitle: 'Ride and crowd updates.',

              onTap: () {
                openPage(
                  Scaffold(
                    appBar: AppBar(
                      title: const Text(
                        'Notifications',
                      ),
                    ),

                    body: ListView(
                      padding: const EdgeInsets.all(16),

                      children: [
                        if (ApiService
                            .notifications.isEmpty)
                          const Text(
                            'No notifications yet.',
                          ),

                        ...ApiService.notifications.map(
                          (message) => Card(
                            elevation: 0,
                            color: Colors.white,

                            child: ListTile(
                              leading: const Icon(
                                Icons.notifications_outlined,
                              ),

                              title: Text(message),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const Divider(),

            menuItem(
              icon: Icons.description_outlined,

              title: 'My reports',

              subtitle: 'View saved reports.',

              onTap: () {
                openPage(
                  Scaffold(
                    appBar: AppBar(
                      title: const Text('My reports'),
                    ),

                    body: ListView(
                      padding: const EdgeInsets.all(16),

                      children: [
                        if (ApiService.reports.isEmpty)
                          const Text('No reports yet.'),

                        ...ApiService.reports.map(
                          (report) => Card(
                            elevation: 0,
                            color: Colors.white,

                            child: ListTile(
                              title: Text(
                                report['type']!,
                              ),

                              subtitle: Text(
                                '${report['reference']}\n'
                                '${report['description']}',
                              ),

                              isThreeLine: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}