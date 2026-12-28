import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../routes.dart';
import '../services/auth_service.dart';
import '../utils/constants.dart';
import '../widgets/common_widgets.dart';

/// Screen 1: Splash. Shows the logo, then opens Login, User Home
/// or Admin Dashboard depending on who is logged in.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    await Future.delayed(const Duration(milliseconds: 1800));

    AppUser? user;
    try {
      user = await AuthService.instance.restoreSession();
    } catch (_) {
      user = null;
    }
    if (!mounted) return;

    final String route;
    if (user == null) {
      route = Routes.login;
    } else if (user.isAdmin) {
      route = Routes.adminDashboard;
    } else {
      route = Routes.userHome;
    }
    Navigator.pushReplacementNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.primaryLight],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppLogo(size: 120),
            SizedBox(height: 20),
            Text(
              AppConfig.appName,
              style: TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 6),
            Text(
              AppConfig.tagline,
              style: TextStyle(color: Colors.white70, fontSize: 15),
            ),
            SizedBox(height: 48),
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
