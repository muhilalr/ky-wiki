import 'package:flutter/material.dart';

/// Placeholder LoginScreen — akan diisi UI lengkap di tahap screens.
/// Cukup untuk memastikan router bisa compile dan redirect berjalan.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
          '🔐 Login Screen\n(placeholder — coming soon)',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
