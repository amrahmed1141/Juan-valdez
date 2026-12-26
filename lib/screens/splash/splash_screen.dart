import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/routes/app_routes.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../shell/main_shell_screen.dart';

/// JUVA splash — cream wordmark scales/fades in on maroon with a soft glow,
/// rising steam and a shimmer sweep, then the tagline fades in.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const int _totalMs = 2300;
  static const String _tagline = 'specialty coffee & more';

  late final AnimationController _controller;

  late final Animation<double> _glow;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;
  late final Animation<double> _shimmer;
  late final Animation<double> _steam;
  late final Animation<double> _lineWidth;
  late final Animation<double> _taglineOpacity;
  late final Animation<double> _taglineSlide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _totalMs),
    );

    Animation<double> interval(double a, double b, Curve c) =>
        CurvedAnimation(parent: _controller, curve: Interval(a, b, curve: c));

    _glow = interval(0.0, 0.45, Curves.easeOut);
    _logoOpacity = interval(0.05, 0.35, Curves.easeOut);
    _logoScale = Tween<double>(begin: 0.78, end: 1.0)
        .animate(interval(0.05, 0.50, Curves.easeOutBack));
    _shimmer = interval(0.42, 0.72, Curves.easeInOut);
    _steam = interval(0.30, 1.0, Curves.linear);
    _lineWidth = interval(0.48, 0.70, Curves.easeOutCubic);
    _taglineOpacity = interval(0.55, 0.80, Curves.easeOut);
    _taglineSlide = Tween<double>(begin: 10, end: 0)
        .animate(interval(0.55, 0.82, Curves.easeOutCubic));

    _controller.addStatusListener(_onStatus);
    _controller.forward();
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
        transitionDuration: const Duration(milliseconds: 520),
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return ColoredBox(
            color: AppColors.brandPrimary,
            child: FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                scale: Tween<double>(begin: 1.04, end: 1.0).animate(curved),
                child: child,
              ),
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
    final logoWidth = size.width >= 700 ? 300.0 : size.width * 0.58;

    return Scaffold(
      backgroundColor: AppColors.brandPrimary,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          // Full-screen, flat brand maroon (same as the native launch
          // screen) so there is no visible box or colour jump.
          return SizedBox.expand(
            child: Stack(
              fit: StackFit.expand,
              alignment: Alignment.center,
              children: [
                const ColoredBox(color: AppColors.brandPrimary),
                // Soft warm glow behind the logo
                Center(
                  child: Opacity(
                    opacity: _glow.value * 0.55,
                    child: Container(
                      width: logoWidth * 1.6,
                      height: logoWidth * 1.6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.cream.withValues(alpha: 0.22),
                            AppColors.cream.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Rising steam above the wordmark
                      SizedBox(
                        width: logoWidth * 0.5,
                        height: 56,
                        child: CustomPaint(
                          painter: _SteamPainter(
                            progress: _steam.value,
                            color: AppColors.cream,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Opacity(
                        opacity: _logoOpacity.value.clamp(0.0, 1.0),
                        child: Transform.scale(
                          scale: _logoScale.value,
                          child: ShaderMask(
                            blendMode: BlendMode.srcATop,
                            shaderCallback: (rect) {
                              final t = _shimmer.value;
                              final dx = -1.5 + 3.0 * t;
                              return LinearGradient(
                                begin: Alignment(dx - 0.4, -0.3),
                                end: Alignment(dx + 0.4, 0.3),
                                colors: [
                                  AppColors.cream,
                                  t > 0 && t < 1
                                      ? Colors.white
                                      : AppColors.cream,
                                  AppColors.cream,
                                ],
                                stops: const [0.35, 0.5, 0.65],
                              ).createShader(rect);
                            },
                            child: Image.asset(
                              AppAssets.logo,
                              width: logoWidth,
                              fit: BoxFit.contain,
                              color: AppColors.cream,
                              colorBlendMode: BlendMode.srcIn,
                              filterQuality: FilterQuality.high,
                              errorBuilder: (_, __, ___) => Text(
                                AppStrings.appName,
                                style: TextStyle(
                                  color: AppColors.cream,
                                  fontSize: size.width * 0.14,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: logoWidth * 0.32 * _lineWidth.value,
                        height: 1.4,
                        color: AppColors.cream.withValues(alpha: 0.7),
                      ),
                      const SizedBox(height: 14),
                      Opacity(
                        opacity: _taglineOpacity.value.clamp(0.0, 1.0),
                        child: Transform.translate(
                          offset: Offset(0, _taglineSlide.value),
                          child: Text(
                            _tagline,
                            style: TextStyle(
                              color: AppColors.cream.withValues(alpha: 0.92),
                              fontSize: size.width >= 700 ? 18 : 15,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 2.2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Three soft wavy steam wisps rising and fading.
class _SteamPainter extends CustomPainter {
  _SteamPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    for (var i = 0; i < 3; i++) {
      final local = ((progress * 1.4) - i * 0.18).clamp(0.0, 1.0);
      if (local <= 0) continue;
      final opacity = math.sin(local * math.pi) * 0.45;
      final x0 = size.width * (0.3 + i * 0.2);
      final rise = size.height * (1 - local * 0.6);
      final path = Path()..moveTo(x0, rise + size.height * 0.4);
      for (var s = 1; s <= 12; s++) {
        final f = s / 12;
        final y = rise + size.height * 0.4 - f * size.height * 0.75;
        final x = x0 + math.sin(f * math.pi * 2 + local * 6 + i) * 6;
        path.lineTo(x, y);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_SteamPainter old) => old.progress != progress;
}
