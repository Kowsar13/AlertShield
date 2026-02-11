import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_screens.dart';
import 'dashboard.dart';

class AuthGate extends StatelessWidget {
  final ValueNotifier<ThemeMode> themeNotifier;

  const AuthGate({super.key, required this.themeNotifier});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return DashboardScreen(themeNotifier: themeNotifier);
        }

        return const IntroScreen();
      },
    );
  }
}
