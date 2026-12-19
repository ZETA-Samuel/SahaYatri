import 'package:material_ui/material_ui.dart';

import 'driver/driver_shell.dart';
import 'driver/theme/driver_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const SahaYatriDriverApp());
}

class SahaYatriDriverApp extends StatelessWidget {
  const SahaYatriDriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SahaYatri Driver',

      debugShowCheckedModeBanner: false,

      theme: DriverTheme.theme,

      home: const DriverShell(),
    );
  }
}