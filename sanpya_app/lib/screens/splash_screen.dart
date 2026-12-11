import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/language_service.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';
import 'guest_home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _animationController.forward();
    _initApp();
  }

  Future<void> _initApp() async {
    // Initialize Auth (loads persisted token & user from SharedPreferences).
    // init() swallows its own errors, so this cannot strand the splash.
    await AuthService().init();

    // Hold splash for at least 2 seconds for aesthetic branding
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    if (AuthService().isAuthenticated) {
      // Already logged in → go straight to the full dashboard
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      // Guest → show public course catalog (no forced login)
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const GuestHomeScreen()),
      );
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppConstants.bgGradient),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppConstants.cardDark,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppConstants.glassBorder),
                    boxShadow: [
                      BoxShadow(
                        color: AppConstants.primaryTeal.withValues(alpha: 0.20),
                        blurRadius: 28,
                        spreadRadius: -4,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/sanpya_logo.png',
                      width: 96,
                      height: 96,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                // App name. This used to be `Colors.white` on a near-white
                // gradient — the brand name was literally invisible.
                Text(
                  tr('app_title_full'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    color: AppConstants.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    tr('splash_tagline'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppConstants.textSecondary,
                      letterSpacing: 0.6,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 44),
                const SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(AppConstants.primaryTeal),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
