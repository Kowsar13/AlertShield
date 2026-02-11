import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'threshold_settings.dart';

class ProfileScreen extends StatelessWidget {
  final ValueNotifier<ThemeMode> themeNotifier;

  const ProfileScreen({super.key, required this.themeNotifier});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Center(child: Icon(Icons.account_circle, size: 100)),
        const SizedBox(height: 16),
        Center(
          child: Text(
            user?.email ?? 'Unknown',
            style: const TextStyle(fontSize: 16),
          ),
        ),
        const SizedBox(height: 30),

        const Text(
          'Theme',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        RadioListTile(
          title: const Text('System'),
          value: ThemeMode.system,
          groupValue: themeNotifier.value,
          onChanged: (value) {
            themeNotifier.value = value!;
          },
        ),
        RadioListTile(
          title: const Text('Light'),
          value: ThemeMode.light,
          groupValue: themeNotifier.value,
          onChanged: (value) {
            themeNotifier.value = value!;
          },
        ),
        RadioListTile(
          title: const Text('Dark'),
          value: ThemeMode.dark,
          groupValue: themeNotifier.value,
          onChanged: (value) {
            themeNotifier.value = value!;
          },
        ),

        const Divider(height: 40),

        ListTile(
          leading: const Icon(Icons.settings),
          title: const Text('Threshold Settings'),
          trailing: const Icon(Icons.arrow_forward_ios),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ThresholdSettingsScreen(),
              ),
            );
          },
        ),
      ],
    );
  }
}
