import 'package:bloc_imp/app_router.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'apps_color.dart';
import 'storage/user_storage.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    // Run the storage check and a minimum splash time together,
    // so the logo is visible for at least 2 seconds.
    final results = await Future.wait([
      UserStorage.instance.getUser(),
      Future.delayed(const Duration(seconds: 2)),
    ]);

    final user = results[0];

    // The screen may have been closed while we were waiting
    if (!mounted) return;

    // User data exists AND has a token -> Home, otherwise -> First Login
    final isLoggedIn = user != null && (user.token?.isNotEmpty ?? false);

    context.go(isLoggedIn ? AppRoutes.dashboard : AppRoutes.firstLogin);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image(
              image: AssetImage(
                'assets/images/ic_skotersverige_logo_white.png',
              ),
              width: 120,
              height: 120,
              fit: BoxFit.contain,
            ),
            SizedBox(height: 24),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
