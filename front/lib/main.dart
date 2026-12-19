//Although most of of the UI integrated is AI, UI was designed by humans and it
//was really hard to train the model, debug and create every files correctly

import 'package:material_ui/material_ui.dart';

import 'theme/app_colors.dart';
import 'screens/login_screen.dart';
import 'screens/role_selection.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'Sahayatri',

      theme: ThemeData(
        useMaterial3: true,

        fontFamily: 'GoogleSans',

        scaffoldBackgroundColor: AppColors.background,

        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
        ).copyWith(
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: AppColors.surface,
          onSurface: AppColors.primary,
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.primary,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
        ),

        iconTheme: const IconThemeData(
          color: AppColors.primary,
          size: 24,
        ),

        dividerTheme: const DividerThemeData(
          color: AppColors.divider,
          thickness: 1,
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surface,

          contentPadding: const EdgeInsets.all(18),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),

        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.secondary,
          height: 72,
          elevation: 0,
        ),

        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
            letterSpacing: -1.2,
          ),

          headlineSmall: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),

          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),

          titleMedium: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),

          bodyMedium: TextStyle(
            fontSize: 14,
            color: AppColors.primary,
          ),

          bodySmall: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ),

      home: const RoleSelection(),
    );
  }
}