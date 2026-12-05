import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_colors.dart';
import '../../data/database/app_database.dart';
import '../../providers/contract_provider.dart';
import '../../providers/customer_provider.dart';
import '../../providers/document_provider.dart';
import '../../providers/reminder_provider.dart';
import '../../providers/service_visit_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/subscription_provider.dart';
import '../web/amc_web_shell.dart';
import '../onboarding/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _bloomController;
  late final AnimationController _rotateController;
  late final Animation<double> _bloomAnimation;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  bool _showWelcomeAnimation = false;

  @override
  void initState() {
    super.initState();

    _bloomController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    _bloomAnimation = CurvedAnimation(
      parent: _bloomController,
      curve: Curves.easeOutBack,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _bloomController,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _bloomController,
      curve: const Interval(0.25, 1.0, curve: Curves.easeOutCubic),
    ));

    _bootstrapApp();
  }

  Future<void> _bootstrapApp() async {
    bool hasSeenSplash = false;
    bool hasSeenOnboarding = false;

    try {
      final prefs = await SharedPreferences.getInstance()
          .timeout(const Duration(seconds: 3));
      hasSeenSplash = prefs.getBool('has_seen_splash_v1') ?? false;
      hasSeenOnboarding = prefs.getBool('has_seen_onboarding_v2') ?? false;

      if (!hasSeenSplash) {
        await prefs.setBool('has_seen_splash_v1', true);
      }
    } catch (e) {
      debugPrint('Prefs startup warning: $e');
    }

    // Show attractive Welcome + Flower animation ONLY on first launch
    if (!hasSeenSplash && mounted) {
      setState(() => _showWelcomeAnimation = true);
      _bloomController.forward();
    }

    // Initialize DB safely in parallel / background
    try {
      AppDatabase.initializePlatform();
      await AppDatabase.instance.database.timeout(const Duration(seconds: 4));
    } catch (e) {
      debugPrint('Database startup warning: $e');
    }

    if (mounted) {
      try {
        context.read<SettingsProvider>().loadSettings();
        context.read<CustomerProvider>().loadCustomers();
        context.read<ContractProvider>().loadContracts();
        context.read<ServiceVisitProvider>().loadVisits();
        context.read<ReminderProvider>().loadReminders();
        context.read<DocumentProvider>().loadDocuments();
        context.read<SubscriptionProvider>().init();
      } catch (_) {}
    }

    // If returning user, go straight to Home / Onboarding with ZERO splash wait
    if (!hasSeenSplash) {
      await Future.delayed(const Duration(milliseconds: 2200));
    }

    if (!mounted) return;
    final Widget destination =
        hasSeenOnboarding ? const AmcWebShell() : const OnboardingScreen();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration:
            Duration(milliseconds: hasSeenSplash ? 120 : 450),
        pageBuilder: (_, __, ___) => destination,
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _bloomController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_showWelcomeAnimation) {
      return const Scaffold(
        backgroundColor: AppColors.darkPill,
        body: SizedBox.expand(),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.darkPill,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.1),
            radius: 0.95,
            colors: [
              Color(0xFF2D261C),
              AppColors.darkPill,
              Color(0xFF101113),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 3),
                // Blooming Flower + AMC Emblem Animation
                AnimatedBuilder(
                  animation: Listenable.merge([_bloomAnimation, _rotateController]),
                  builder: (context, _) {
                    return SizedBox(
                      width: 210,
                      height: 210,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Transform.rotate(
                            angle: _rotateController.value * 2 * math.pi,
                            child: CustomPaint(
                              size: const Size(210, 210),
                              painter: _WelcomeFlowerPainter(
                                progress: _bloomAnimation.value.clamp(0.0, 1.3),
                              ),
                            ),
                          ),
                          ScaleTransition(
                            scale: _bloomAnimation,
                            child: Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.darkPill,
                                border: Border.all(
                                  color: AppColors.primary,
                                  width: 2.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.4),
                                    blurRadius: 24,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.verified_user_rounded,
                                    color: AppColors.primary,
                                    size: 32,
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'AMC',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 28),
                // Welcome to Business Headline
                SlideTransition(
                  position: _slideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.4),
                            ),
                          ),
                          child: const Text(
                            '✨ WELCOME TO BUSINESS',
                            style: TextStyle(
                              color: AppColors.primaryLight,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'AmcVault',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Smart Contracts • Field Service • Renewals',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(flex: 3),
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: SizedBox(
                    width: 48,
                    height: 3,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: const LinearProgressIndicator(
                        backgroundColor: Color(0xFF2C2D33),
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppColors.primary),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeFlowerPainter extends CustomPainter {
  final double progress;
  const _WelcomeFlowerPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const petalCount = 8;
    final p = progress.clamp(0.0, 1.0);

    for (int i = 0; i < petalCount; i++) {
      final angle = (2 * math.pi / petalCount) * i;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);

      final petalLength = 42.0 * p;
      final petalWidth = 22.0 * p;
      final offsetDist = 48.0 * p;

      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            AppColors.primary.withValues(alpha: 0.75 * p),
            AppColors.primaryLight.withValues(alpha: 0.35 * p),
          ],
        ).createShader(Rect.fromCenter(
          center: Offset(0, -offsetDist),
          width: petalWidth,
          height: petalLength,
        ));

      final path = Path()
        ..moveTo(0, -offsetDist + petalLength * 0.4)
        ..quadraticBezierTo(
          petalWidth,
          -offsetDist,
          0,
          -offsetDist - petalLength * 0.65,
        )
        ..quadraticBezierTo(
          -petalWidth,
          -offsetDist,
          0,
          -offsetDist + petalLength * 0.4,
        )
        ..close();

      canvas.drawPath(path, paint);

      // Sparkling dot at petal tip
      final dotPaint = Paint()
        ..color = AppColors.primaryLight.withValues(alpha: 0.85 * p);
      canvas.drawCircle(
        Offset(0, -offsetDist - petalLength * 0.78),
        2.6 * p,
        dotPaint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _WelcomeFlowerPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
