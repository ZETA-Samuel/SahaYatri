import 'package:material_ui/material_ui.dart';

import 'theme/driver_theme.dart';
import 'services/driver_services.dart';

import 'screens/driver_home.dart';
import 'screens/my_routes.dart';
import 'screens/passenger_inbox.dart';

class DriverShell extends StatefulWidget {
  const DriverShell({super.key});

  @override
  State<DriverShell> createState() =>
      _DriverShellState();
}

class _DriverShellState extends State<DriverShell> {
  int selectedIndex = 0;

  late final Future<void> initialization;

  @override
  void initState() {
    super.initState();

    initialization =
        DriverService.instance.initialize();
  }

  void changePage(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: DriverTheme.theme,

      child: FutureBuilder<void>(
        future: initialization,

        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Scaffold(
              appBar: AppBar(
                title: const Text('SahaYatri Driver'),
              ),

              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),

                  child: Text(
                    'Unable to load driver data.\n'
                    '${snapshot.error}',
                  ),
                ),
              ),
            );
          }

          if (snapshot.connectionState !=
              ConnectionState.done) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          return Scaffold(
            appBar: AppBar(
              titleSpacing: 18,

              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),

                    decoration: BoxDecoration(
                      color: DriverColors.primary,

                      borderRadius:
                          BorderRadius.circular(10),
                    ),

                    child: const Icon(
                      Icons.directions_bus_outlined,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),

                  const SizedBox(width: 10),

                  const Text(
                    'SahaYatri',

                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                    ),
                  ),
                ],
              ),

              actions: [
                Container(
                  margin: const EdgeInsets.only(
                    right: 18,
                  ),

                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),

                  decoration: BoxDecoration(
                    color: DriverColors.accent,

                    borderRadius:
                        BorderRadius.circular(8),
                  ),

                  child: const Text(
                    'DRIVER',

                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: DriverColors.primary,
                    ),
                  ),
                ),
              ],
            ),

            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 700,
                  ),

                  child: IndexedStack(
                    index: selectedIndex,

                    children: [
                      DriverHome(
                        onViewInbox: () => changePage(2),

                        onViewRoutes: () => changePage(1),
                      ),

                      const MyRoutes(),

                      const PassengerInbox(),
                    ],
                  ),
                ),
              ),
            ),

            bottomNavigationBar: ListenableBuilder(
              listenable: DriverService.instance,

              builder: (context, child) {
                final unread =
                    DriverService.instance.unreadCount;

                return NavigationBar(
                  selectedIndex: selectedIndex,

                  onDestinationSelected: changePage,

                  destinations: [
                    const NavigationDestination(
                      icon: Icon(Icons.home_outlined),

                      selectedIcon: Icon(Icons.home),

                      label: 'Today',
                    ),

                    const NavigationDestination(
                      icon: Icon(
                        Icons.directions_bus_outlined,
                      ),

                      selectedIcon: Icon(
                        Icons.directions_bus,
                      ),

                      label: 'Routes',
                    ),

                    NavigationDestination(
                      icon: Badge(
                        isLabelVisible: unread > 0,

                        label: Text('$unread'),

                        child: const Icon(
                          Icons.inbox_outlined,
                        ),
                      ),

                      selectedIcon: const Icon(
                        Icons.inbox,
                      ),

                      label: 'Inbox',
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}