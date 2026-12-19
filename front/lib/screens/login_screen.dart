//AI

import 'package:material_ui/material_ui.dart';

import '../home.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../widgets/primary_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final phone = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();

  bool register = false;
  bool hidePassword = true;

  void openHome() {
    Navigator.pushReplacement(
      context,

      MaterialPageRoute(
        builder: (_) => const HomePage(),
      ),
    );
  }

  @override
  void dispose() {
    phone.dispose();
    password.dispose();
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),

          children: [
            const SizedBox(height: 22),

            const Text(
              'sahayatri.',

              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: -1,
              ),
            ),

            const SizedBox(height: 25),

            Container(
              padding: const EdgeInsets.all(24),

              decoration: BoxDecoration(
                color: AppColors.primary,

                borderRadius:
                    BorderRadius.circular(24),
              ),

              child: const Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Text(
                    'PASSENGER',

                    style: TextStyle(
                      color: AppColors.secondary,
                    ),
                  ),

                  SizedBox(height: 22),

                  Icon(
                    Icons.directions_bus_outlined,
                    color: Colors.white,
                    size: 38,
                  ),

                  SizedBox(height: 20),

                  Text(
                    'Know your ride.\nBefore you go.',

                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  SizedBox(height: 12),

                  Text(
                    'Plan your local bus trips in Pokhara.',

                    style: TextStyle(
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            Text(
              register ? 'Create account' : 'Sign in',

              style: Theme.of(context)
                  .textTheme
                  .headlineLarge,
            ),

            const SizedBox(height: 8),

            const Text(
              'Demo mode · Use fictional credentials.',
            ),

            const SizedBox(height: 20),

            if (register) ...[
              TextField(
                controller: name,

                decoration: const InputDecoration(
                  labelText: 'Full name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),

              const SizedBox(height: 14),
            ],

            TextField(
              controller: phone,

              keyboardType: TextInputType.phone,

              decoration: const InputDecoration(
                labelText: 'Mobile number',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),

            const SizedBox(height: 14),

            TextField(
              controller: password,

              obscureText: hidePassword,

              decoration: InputDecoration(
                labelText: 'Password',

                prefixIcon: const Icon(
                  Icons.lock_outline,
                ),

                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      hidePassword = !hidePassword;
                    });
                  },

                  icon: Icon(
                    hidePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            PrimaryButton(
              text: register
                  ? 'Create account'
                  : 'Sign in',

              onPressed: () {
                if (phone.text.trim().isEmpty ||
                    password.text.isEmpty ||
                    (register &&
                        name.text.trim().isEmpty)) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Please complete all fields.',
                      ),
                    ),
                  );
                  return;
                }

                if (register) {
                  AuthService.passengerName =
                      name.text.trim();
                }

                AuthService.login(phone.text);

                openHome();
              },
            ),

            const SizedBox(height: 12),

            PrimaryButton(
              text: 'Explore as guest',
              secondary: true,

              onPressed: () {
                AuthService.continueAsGuest();
                openHome();
              },
            ),

            TextButton(
              onPressed: () {
                setState(() {
                  register = !register;
                });
              },

              child: Text(
                register
                    ? 'Already have an account? Sign in'
                    : 'Create an account',
              ),
            ),
          ],
        ),
      ),
    );
  }
}