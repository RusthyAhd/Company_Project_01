import 'package:flutter/material.dart';

/// Responsive layout helpers for phones, foldables, tablets, landscape & desktop.
class TapOnResponsive {
  TapOnResponsive._();

  static const double phoneMax = 599;
  static const double tabletMax = 959;
  static const double maxCatalogWidth = 1200;
  static const double maxFormWidth = 720;
  static const double maxNavWidth = 520;

  static double width(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  static bool isCompactPhone(BuildContext context) => width(context) < 360;
  static bool isPhone(BuildContext context) => width(context) < 600;
  static bool isTablet(BuildContext context) =>
      width(context) >= 600 && width(context) < 960;
  static bool isDesktop(BuildContext context) => width(context) >= 960;

  /// Dynamic product grid column count for crisp spacing on every device.
  static int gridColumns(double availableWidth) {
    if (availableWidth >= 1020) return 4;
    if (availableWidth >= 660) return 3;
    return 2;
  }

  /// Computes a safe height-balanced aspect ratio so cards never overflow
  /// on narrow 320px phones or stretch excessively on wide tablets.
  static double productCardAspectRatio(
    double availableWidth, {
    required int columns,
    required double spacing,
    required double horizontalPadding,
    bool compact = false,
  }) {
    final cardWidth = (availableWidth -
            horizontalPadding * 2 -
            spacing * (columns - 1)) /
        columns;
    // Square image (cardWidth) + predictable text/price area height
    final infoHeight = compact ? 104.0 : 132.0;
    final desiredHeight = cardWidth + infoHeight;
    return (cardWidth / desiredHeight).clamp(0.48, 0.85);
  }

  /// Responsive horizontal page margin.
  static double pagePadding(BuildContext context) {
    final w = width(context);
    if (w >= 960) return 28;
    if (w >= 600) return 20;
    return 14;
  }

  /// Wraps content inside a centered max-width column on wide screens.
  static Widget constrain({
    required Widget child,
    double maxWidth = maxCatalogWidth,
  }) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
