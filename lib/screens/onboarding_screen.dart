import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../core/app_state.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../widgets/tapon_logo.dart';
import 'main_shell.dart';

class _OnboardSlide {
  final String image;
  final String eyebrow;
  final String title;
  final String subtitle;

  const _OnboardSlide({
    required this.image,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  static const _slides = [
    _OnboardSlide(
      image: 'assets/images/onboard_1.jpg',
      eyebrow: 'PRIVATE HOROLOGY & MORE',
      title: 'Iconic luxury,\na single tap away.',
      subtitle:
          'Discover authenticated mechanical watches, rare extraits, and bespoke branded pieces curated for discerning members.',
    ),
    _OnboardSlide(
      image: 'assets/images/onboard_2.jpg',
      eyebrow: 'HAUTE PARFUMERIE',
      title: 'Signatures that\nlinger past midnight.',
      subtitle:
          'Explore limited-batch oud, saffron, and botanical extraits shipped directly with tamper-evident authenticity seals.',
    ),
    _OnboardSlide(
      image: 'assets/images/onboard_3.jpg',
      eyebrow: 'VIP CONCIERGE ACCESS',
      title: 'Member pricing.\nInsured 24h dispatch.',
      subtitle:
          'Enjoy live Lightning Drops, Private Vault savings, price-match protection, and effortless 30-day returns.',
    ),
  ];

  Future<void> _enterApp() async {
    await context.read<TapOnState>().completeOnboarding();
    if (!mounted) return;
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
    Navigator.of(context).pushReplacement(
      TapOnFadeRoute(page: const MainShell()),
    );
  }

  void _next() {
    if (_page < _slides.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    } else {
      _enterApp();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _page == _slides.length - 1;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: TapOnColors.obsidian,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Parallax background image pages
            PageView.builder(
              controller: _controller,
              itemCount: _slides.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, idx) {
                final slide = _slides[idx];
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      slide.image,
                      fit: BoxFit.cover,
                    ),
                    // Top subtle vignette
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 150,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.65),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Bottom editorial dark scrim
                    const Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0.35, 0.68, 1.0],
                            colors: [
                              Colors.transparent,
                              Color(0xB80E0F14),
                              Color(0xF50B0C10),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            // Top bar: TapOn logo + Skip
            SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const TapOnWordmark(size: 24, light: true),
                    TextButton(
                      onPressed: _enterApp,
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.32),
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                      ),
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Bottom editorial copy + CTA + dot indicator
            Positioned(
              left: 24,
              right: 24,
              bottom: MediaQuery.of(context).padding.bottom + 26,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.12),
                          end: Offset.zero,
                        ).animate(anim),
                        child: child,
                      ),
                    ),
                    child: Column(
                      key: ValueKey(_page),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: TapOnColors.gold.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: TapOnColors.goldLight.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            _slides[_page].eyebrow,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: TapOnColors.goldLight,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          _slides[_page].title,
                          style: taponSerif(
                            size: 36,
                            weight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.08,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _slides[_page].subtitle,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            height: 1.5,
                            color: Colors.white.withValues(alpha: 0.78),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      SmoothPageIndicator(
                        controller: _controller,
                        count: _slides.length,
                        effect: const ExpandingDotsEffect(
                          dotHeight: 6,
                          dotWidth: 6,
                          expansionFactor: 4,
                          spacing: 6,
                          dotColor: Color(0x55FFFFFF),
                          activeDotColor: TapOnColors.goldLight,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: _next,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          padding: EdgeInsets.symmetric(
                            horizontal: isLast ? 26 : 22,
                            vertical: 15,
                          ),
                          decoration: BoxDecoration(
                            gradient: TapOnColors.goldGradient,
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: [
                              BoxShadow(
                                color: TapOnColors.gold.withValues(alpha: 0.35),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isLast ? 'Enter TapOn' : 'Continue',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: TapOnColors.obsidian,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 18,
                                color: TapOnColors.obsidian,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
