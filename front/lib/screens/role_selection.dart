import 'package:material_ui/material_ui.dart';

import '../driver/driver_shell.dart';
import 'login_screen.dart';
import 'widgets/app_logo.dart';

class RoleSelection extends StatelessWidget {
  const RoleSelection({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 420,
              ),

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  const Text(
                    'SahaYatri',

                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Travel smarter. Together.',

                    style: TextStyle(fontSize: 16),
                  ),

                  const SizedBox(height: 40),

                  const Text(
                    'How will you use SahaYatri?',

                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 20),

                  roleCard(
                    context: context,

                    title: 'Passenger',

                    description:
                        'Find buses, track routes '
                        'and plan your journey.',

                    icon: Icons.person_outline,

                    color: const Color(0xFF021933),

                    page: const LoginScreen(),
                  ),

                  const SizedBox(height: 14),

                  roleCard(
                    context: context,

                    title: 'Driver',

                    description:
                        'Manage routes, passenger reports '
                        'and trip updates.',

                    icon: Icons.directions_bus_outlined,

                    color: const Color(0xFF176B50),

                    page: const DriverShell(),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Driver access is currently '
                    'available in demonstration mode.',

                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget roleCard({
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required Widget page,
  }) {
    return Material(
      color: Colors.white,

      borderRadius: BorderRadius.circular(18),

      child: InkWell(
        borderRadius: BorderRadius.circular(18),

        onTap: () {
          Navigator.push(
            context,

            MaterialPageRoute(
              builder: (_) => page,
            ),
          );
        },

        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),

                decoration: BoxDecoration(
                  color: color.withAlpha(20),

                  borderRadius:
                      BorderRadius.circular(14),
                ),

                child: Icon(
                  icon,
                  color: color,
                  size: 28,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Text(
                      title,

                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      description,

                      style: const TextStyle(
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}