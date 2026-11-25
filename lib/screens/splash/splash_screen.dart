import 'package:flutter/material.dart';

import '../../app/routes/app_routes.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../shell/main_shell_screen.dart';

/// Stay splash — Logo 1 (wordmark) animates in, then Logo 2 (house) animates under it.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const int _totalMs = 2400;

  late final AnimationController _controller;

  late final Animation<double> _logo1Opacity;
  late final Animation<double> _logo1Scale;
  late final Animation<double> _logo1SlideY;

  late final Animation<double> _logo2Opacity;
  late final Animation<double> _logo2Scale;
  late final Animation<double> _logo2SlideY;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _totalMs),
    );

    // Phase 1: Logo 1 ("stay. FOR ANOTHER CUP")
    final logo1Curve = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.06, 0.36, curve: Curves.easeOutCubic),
    );
    _logo1Opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.06, 0.30, curve: Curves.easeOut),
      ),
    );
    _logo1Scale = Tween<double>(begin: 0.86, end: 1.0).animate(logo1Curve);
    _logo1SlideY = Tween<double>(begin: 14.0, end: 0.0).animate(logo1Curve);

    // Phase 2: Logo 2 (Stay house mark) enters underneath Logo 1
    final logo2Motion = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.34, 0.66, curve: Curves.easeOutBack),
    );
    _logo2Opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.34, 0.56, curve: Curves.easeOut),
      ),
    );
    _logo2Scale = Tween<double>(begin: 0.72, end: 1.0).animate(logo2Motion);
    _logo2SlideY = Tween<double>(begin: 22.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.34, 0.64, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward();
    _controller.addStatusListener(_onStatus);
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    _goHome();
  }

  void _goHome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        settings: const RouteSettings(name: AppRoutes.home),
        pageBuilder: (_, __, ___) => const MainShellScreen(),
        transitionDuration: const Duration(milliseconds: 480),
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return ColoredBox(
            color: AppColors.brandPrimary,
            child: FadeTransition(
              opacity: curved,
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_onStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final logo1Width = size.width >= 700 ? 280.0 : size.width * 0.56;
    final logo2Width = size.width >= 700 ? 96.0 : size.width * 0.22;

    return Scaffold(
      backgroundColor: AppColors.brandPrimary,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return DecoratedBox(
            decoration: const BoxDecoration(
              gradient: AppColors.splashGradient,
            ),
            child: SizedBox.expand(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo 1: stay. FOR ANOTHER CUP
                    Opacity(
                      opacity: _logo1Opacity.value.clamp(0.0, 1.0),
                      child: Transform.translate(
                        offset: Offset(0, _logo1SlideY.value),
                        child: Transform.scale(
                          scale: _logo1Scale.value,
                          child: Image.asset(
                            AppAssets.logo,
                            width: logo1Width,
                            fit: BoxFit.contain,
                            color: AppColors.cream,
                            colorBlendMode: BlendMode.srcIn,
                            filterQuality: FilterQuality.high,
                            errorBuilder: (_, __, ___) {
                              return Text(
                                AppStrings.appName,
                                style: TextStyle(
                                  color: AppColors.cream,
                                  fontSize: size.width * 0.09,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    // Logo 2: Stay house illustration under Logo 1
                    Opacity(
                      opacity: _logo2Opacity.value.clamp(0.0, 1.0),
                      child: Transform.translate(
                        offset: Offset(0, _logo2SlideY.value),
                        child: Transform.scale(
                          scale: _logo2Scale.value,
                          child: Image.asset(
                            AppAssets.logoHouse,
                            width: logo2Width,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                            errorBuilder: (_, __, ___) {
                              return Icon(
                                Icons.home_outlined,
                                color: AppColors.cream,
                                size: logo2Width * 0.7,
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
