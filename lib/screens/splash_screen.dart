import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../widgets/tapon_logo.dart';
import 'main_shell.dart';
import 'onboarding_screen.dart';

/// Ultra-luxury animated TapOn launch screen featuring a horological bezel dial,
/// expanding champagne ripple rings, floating gold dust particles, and shimmer crest.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _ambientController;
  late final AnimationController _progressController;
  Timer? _navTimer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..forward();

    _navTimer = Timer(const Duration(milliseconds: 2900), _proceed);
  }

  void _proceed() {
    if (_navigated || !mounted) return;
    _navigated = true;
    final state = context.read<TapOnState>();
    final next =
        state.onboardingDone ? const MainShell() : const OnboardingScreen();
    Navigator.of(context).pushReplacement(TapOnFadeRoute(page: next));
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _ambientController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _proceed,
      child: Scaffold(
        backgroundColor: TapOnColors.obsidian,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Soft blurred editorial hero photo blended deep beneath obsidian gradient
            Opacity(
              opacity: 0.24,
              child: Image.asset(
                'assets/images/onboard_1.jpg',
                fit: BoxFit.cover,
              )
                  .animate()
                  .scale(
                    begin: const Offset(1.12, 1.12),
                    end: const Offset(1.0, 1.0),
                    duration: 3000.ms,
                    curve: Curves.easeOutCubic,
                  ),
            ),
            // Deep obsidian radial vignette
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.08),
                  radius: 0.95,
                  colors: [
                    const Color(0xFF1F1A12).withValues(alpha: 0.62),
                    const Color(0xFF101116).withValues(alpha: 0.92),
                    const Color(0xFF07080B),
                  ],
                ),
              ),
            ),
            // Animated horological dial + floating golden dust particles
            AnimatedBuilder(
              animation: _ambientController,
              builder: (_, _) => CustomPaint(
                painter: _LuxuryDialBackdropPainter(_ambientController.value),
              ),
            ),
            // Expanding champagne pulse rings around emblem
            Center(
              child: SizedBox(
                width: 240,
                height: 240,
                child: AnimatedBuilder(
                  animation: _ambientController,
                  builder: (_, _) {
                    return CustomPaint(
                      painter: _PulseRingsPainter(_ambientController.value),
                    );
                  },
                ),
              ),
            ),
            // Center brand reveal
            SafeArea(
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  const TapOnCrest(size: 86, darkSurface: true)
                      .animate()
                      .scale(
                        begin: const Offset(0.55, 0.55),
                        end: const Offset(1.0, 1.0),
                        duration: 750.ms,
                        curve: Curves.easeOutBack,
                      )
                      .fadeIn(duration: 600.ms)
                      .then(delay: 250.ms)
                      .shimmer(
                        duration: 1400.ms,
                        color: TapOnColors.goldLight.withValues(alpha: 0.55),
                      ),
                  const SizedBox(height: 24),
                  const TapOnWordmark(size: 46, light: true, showCrest: false)
                      .animate()
                      .fadeIn(delay: 320.ms, duration: 700.ms)
                      .slideY(
                        begin: 0.25,
                        end: 0,
                        delay: 320.ms,
                        duration: 700.ms,
                        curve: Curves.easeOutCubic,
                      )
                      .then(delay: 200.ms)
                      .shimmer(
                        duration: 1400.ms,
                        color: TapOnColors.goldLight.withValues(alpha: 0.45),
                      ),
                  const SizedBox(height: 12),
                  Text(
                    'TIMEPIECES  •  FRAGRANCES  •  ATELIER',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: TapOnColors.goldLight.withValues(alpha: 0.85),
                      letterSpacing: 2.8,
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 720.ms, duration: 650.ms)
                      .slideY(begin: 0.3, end: 0, delay: 720.ms, duration: 650.ms),
                  const Spacer(flex: 3),
                  // Minimal slim gold progress line
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 76),
                    child: Column(
                      children: [
                        AnimatedBuilder(
                          animation: _progressController,
                          builder: (_, _) => ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Stack(
                              children: [
                                Container(
                                  height: 2.5,
                                  width: double.infinity,
                                  color: Colors.white.withValues(alpha: 0.14),
                                ),
                                FractionallySizedBox(
                                  widthFactor: Curves.easeInOutCubic
                                      .transform(_progressController.value),
                                  child: Container(
                                    height: 2.5,
                                    decoration: const BoxDecoration(
                                      gradient: TapOnColors.goldGradient,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Curating your private boutique',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            color: Colors.white.withValues(alpha: 0.55),
                            letterSpacing: 0.6,
                          ),
                        ).animate().fadeIn(delay: 900.ms, duration: 500.ms),
                      ],
                    ),
                  ),
                  const SizedBox(height: 36),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LuxuryDialBackdropPainter extends CustomPainter {
  final double progress;
  _LuxuryDialBackdropPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.48);
    final radius = math.min(size.width, size.height) * 0.44;

    // Rotating delicate watch bezel tick marks
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(progress * math.pi * 2 * 0.2);

    final tickPaint = Paint()
      ..color = TapOnColors.gold.withValues(alpha: 0.16)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    final majorTickPaint = Paint()
      ..color = TapOnColors.goldLight.withValues(alpha: 0.30)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 60; i++) {
      final angle = (i / 60) * math.pi * 2;
      final isMajor = i % 5 == 0;
      final r1 = radius - (isMajor ? 14 : 7);
      final r2 = radius;
      canvas.drawLine(
        Offset(math.cos(angle) * r1, math.sin(angle) * r1),
        Offset(math.cos(angle) * r2, math.sin(angle) * r2),
        isMajor ? majorTickPaint : tickPaint,
      );
    }

    // Fine outer hairline ring
    canvas.drawCircle(
      Offset.zero,
      radius + 14,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6
        ..color = TapOnColors.gold.withValues(alpha: 0.14),
    );
    canvas.restore();

    // Subtle rising golden champagne dust particles
    final rng = math.Random(42);
    for (int i = 0; i < 24; i++) {
      final baseX = rng.nextDouble() * size.width;
      final speed = 0.4 + rng.nextDouble() * 0.8;
      final yNorm = (rng.nextDouble() - progress * speed) % 1.0;
      final y = yNorm * size.height;
      final driftX = baseX + math.sin((progress * 2 * math.pi) + i) * 14;
      final r = 0.9 + rng.nextDouble() * 1.8;
      final alpha = (0.12 + rng.nextDouble() * 0.28) *
          (0.6 + 0.4 * math.sin(progress * 4 * math.pi + i));
      canvas.drawCircle(
        Offset(driftX, y),
        r,
        Paint()..color = TapOnColors.goldLight.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LuxuryDialBackdropPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _PulseRingsPainter extends CustomPainter {
  final double progress;
  _PulseRingsPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 22);
    for (int i = 0; i < 3; i++) {
      final t = (progress * 2.5 + i * 0.33) % 1.0;
      final radius = 44 + t * 88;
      final alpha = (1.0 - t) * 0.28;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = TapOnColors.goldLight.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PulseRingsPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
