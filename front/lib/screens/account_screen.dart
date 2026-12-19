//AI

import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../widgets/primary_button.dart';

import 'login_screen.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() =>
      _AccountScreenState();
}

class _AccountScreenState
    extends State<AccountScreen> {
  late final TextEditingController name;
  late final TextEditingController phone;

  @override
  void initState() {
    super.initState();

    name = TextEditingController(
      text: AuthService.passengerName,
    );

    phone = TextEditingController(
      text: AuthService.phoneNumber,
    );
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Passenger account'),
      ),

      body: ListView(
        padding: const EdgeInsets.all(22),

        children: [
          const Center(
            child: CircleAvatar(
              radius: 48,
              backgroundColor: AppColors.secondary,

              child: Icon(
                Icons.person_outline,
                size: 52,
              ),
            ),
          ),

          const SizedBox(height: 20),

          Center(
            child: Text(
              AuthService.passengerName,

              style: Theme.of(context)
                  .textTheme
                  .headlineSmall,
            ),
          ),

          const SizedBox(height: 30),

          TextField(
            controller: name,

            decoration: const InputDecoration(
              labelText: 'Full name',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: phone,

            keyboardType: TextInputType.phone,

            decoration: const InputDecoration(
              labelText: 'Mobile number',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
          ),

          const SizedBox(height: 18),

          SwitchListTile(
            title: const Text('Student passenger'),

            subtitle: const Text(
              'Valid student ID required '
              'for discounted fares.',
            ),

            value: AuthService.isStudent,

            onChanged: (value) {
              setState(() {
                AuthService.isStudent = value;
              });
            },
          ),

          const SizedBox(height: 20),

          PrimaryButton(
            text: 'Save changes',

            onPressed: () {
              setState(() {
                AuthService.passengerName =
                    name.text.trim();

                AuthService.phoneNumber =
                    phone.text.trim();
              });

              ScaffoldMessenger.of(context)
                  .showSnackBar(
                const SnackBar(
                  content: Text('Profile updated.'),
                ),
              );
            },
          ),

          const SizedBox(height: 15),

          PrimaryButton(
            text: 'Sign out',
            secondary: true,

            onPressed: () {
              AuthService.logout();

              ApiService.savedBuses.clear();
              ApiService.history.clear();
              ApiService.reports.clear();
              ApiService.notifications.clear();

              Navigator.pushAndRemoveUntil(
                context,

                MaterialPageRoute(
                  builder: (_) => const LoginScreen(),
                ),

                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}