import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../shell/app_shell.dart';
import 'login_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.initializing) {
      return const Scaffold(
        backgroundColor: AppColors.bgPrimary,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome_rounded, color: AppColors.neonPurple, size: 48),
              SizedBox(height: 16),
              CircularProgressIndicator(color: AppColors.neonPurple),
            ],
          ),
        ),
      );
    }

    return auth.isLoggedIn ? const AppShell() : const LoginScreen();
  }
}
