import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';

/// Live ticking HH:MM:SS flash-sale countdown pill.
class CountdownTimerBadge extends StatefulWidget {
  final Duration initialDuration;
  final Color backgroundColor;
  final Color textColor;
  final bool compact;

  const CountdownTimerBadge({
    super.key,
    this.initialDuration = const Duration(hours: 5, minutes: 42, seconds: 19),
    this.backgroundColor = TapOnColors.obsidian,
    this.textColor = Colors.white,
    this.compact = false,
  });

  @override
  State<CountdownTimerBadge> createState() => _CountdownTimerBadgeState();
}

class _CountdownTimerBadgeState extends State<CountdownTimerBadge> {
  late Duration _remaining;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remaining = widget.initialDuration;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_remaining.inSeconds > 0) {
          _remaining -= const Duration(seconds: 1);
        } else {
          _remaining = widget.initialDuration;
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final h = _two(_remaining.inHours);
    final m = _two(_remaining.inMinutes.remainder(60));
    final s = _two(_remaining.inSeconds.remainder(60));

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: widget.compact ? 6 : 8,
        vertical: widget.compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$h:$m:$s',
        style: GoogleFonts.plusJakartaSans(
          fontSize: widget.compact ? 10 : 11,
          fontWeight: FontWeight.w700,
          color: widget.textColor,
          fontFeatures: const [FontFeature.tabularFigures()],
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
