import 'package:material_ui/material_ui.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  final List<Widget> pages = const [
    Center(child: Text('Home Page')),
    Center(child: Text('Routes Page')),
    Center(child: Text('Saved Page')),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const Drawer(),

      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.sort, size: 30),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),

        toolbarHeight: 65,
        elevation: 0.0,
        titleSpacing: 0,
        centerTitle: false,

        title: const Text(
          'sahayatri.',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),

        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Row(
              children: [
                Icon(Icons.location_on_outlined, size: 24),
                SizedBox(width: 5),
                Text('Pokhara', style: TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ],
      ),

      body: IndexedStack(index: selectedIndex, children: pages),

      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        selectedIndex: selectedIndex,

        onDestinationSelected: (int index) {
          setState(() {
            selectedIndex = index;
          });
        },

        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),

          NavigationDestination(
            icon: Icon(Icons.directions_bus_outlined),
            label: 'Routes',
          ),

          NavigationDestination(
            icon: Icon(Icons.bookmark_border_sharp),
            label: 'Saved',
          ),
        ],
      ),
    );
  }
}
