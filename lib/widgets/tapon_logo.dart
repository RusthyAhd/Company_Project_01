import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';

/// Signature TapOn luxury crest + wordmark widget.
class TapOnWordmark extends StatelessWidget {
  final double size;
  final bool light;
  final bool showCrest;

  const TapOnWordmark({
    super.key,
    this.size = 24,
    this.light = false,
    this.showCrest = true,
  });

  @override
  Widget build(BuildContext context) {
    final ink = light ? Colors.white : TapOnColors.obsidian;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showCrest) ...[
          TapOnCrest(size: size * 1.24, darkSurface: light),
          SizedBox(width: size * 0.34),
        ],
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Tap',
                style: GoogleFonts.playfairDisplay(
                  fontSize: size,
                  fontWeight: FontWeight.w800,
                  color: ink,
                  letterSpacing: -0.6,
                ),
              ),
              TextSpan(
                text: 'On',
                style: GoogleFonts.playfairDisplay(
                  fontSize: size,
                  fontWeight: FontWeight.w700,
                  fontStyle: FontStyle.italic,
                  color: TapOnColors.gold,
                  letterSpacing: -0.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Official TapOn gold-on-obsidian luxury emblem mark (matches launcher icon).
class TapOnCrest extends StatelessWidget {
  final double size;
  final bool darkSurface;

  const TapOnCrest({
    super.key,
    this.size = 32,
    this.darkSurface = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF101115),
        borderRadius: BorderRadius.circular(size * 0.25),
        border: Border.all(
          color: darkSurface
              ? TapOnColors.gold.withValues(alpha: 0.38)
              : TapOnColors.gold.withValues(alpha: 0.25),
          width: size >= 60 ? 1.4 : 0.8,
        ),
        boxShadow: [
          if (size >= 40)
            BoxShadow(
              color: TapOnColors.gold.withValues(alpha: darkSurface ? 0.24 : 0.14),
              blurRadius: size * 0.28,
              spreadRadius: 0,
            ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/images/tapon_logo_mark.png',
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}
