import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../screens/product_detail_screen.dart';

/// Crisp, high-converting luxury product card blending Reference 04's clarity
/// (price + strikethrough MSRP + circular quick-add cart button) with boutique polish.
class ProductCard extends StatefulWidget {
  final Product product;
  final String heroPrefix;
  final bool compact;

  const ProductCard({
    super.key,
    required this.product,
    this.heroPrefix = 'grid',
    this.compact = false,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _cartBounce = false;

  void _quickAdd(TapOnState state) async {
    HapticFeedback.lightImpact();
    setState(() => _cartBounce = true);
    await state.addToCart(widget.product);
    if (!mounted) return;
    Future.delayed(const Duration(milliseconds: 220), () {
      if (mounted) setState(() => _cartBounce = false);
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 1800),
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded,
                  color: TapOnColors.goldLight, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Added ${widget.product.brand} to bag',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          action: SnackBarAction(
            label: 'VIEW',
            textColor: TapOnColors.goldLight,
            onPressed: () {
              // Navigate via root callback if needed handled by parent sheet/cart
              Navigator.of(context).pushNamed('/cart');
            },
          ),
        ),
      );
  }

  Color _badgeColor(String badge) {
    switch (badge) {
      case 'Lightning':
        return TapOnColors.crimson;
      case 'Vault':
        return TapOnColors.emerald;
      case 'Exclusive':
      case 'Limited':
        return TapOnColors.obsidian;
      default:
        return TapOnColors.goldDeep;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TapOnState>();
    final p = widget.product;
    final wished = state.isWishlisted(p.id);
    final heroTag = '${widget.heroPrefix}_${p.id}';

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          TapOnRoute(page: ProductDetailScreen(product: p, heroTag: heroTag)),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: TapOnColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: TapOnColors.border.withValues(alpha: 0.75)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Square photographic frame with badges + wishlist button
            AspectRatio(
              aspectRatio: widget.compact ? 1.05 : 1.0,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: heroTag,
                    child: Image.asset(
                      p.primaryImage,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: TapOnColors.surfaceAlt,
                        child: const Icon(Icons.watch_rounded,
                            color: TapOnColors.inkMuted, size: 36),
                      ),
                    ),
                  ),
                  // Subtle bottom scrim for visual polish
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 36,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.16),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Badge pill
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: _badgeColor(p.badge).withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (p.badge == 'Lightning') ...[
                            const Icon(Icons.bolt_rounded,
                                size: 11, color: Colors.white),
                            const SizedBox(width: 2),
                          ] else if (p.badge == 'Vault') ...[
                            const Icon(Icons.trending_down_rounded,
                                size: 11, color: Colors.white),
                            const SizedBox(width: 2),
                          ],
                          Text(
                            p.discountPercent > 0 &&
                                    (p.badge == 'Lightning' ||
                                        p.badge == 'Vault')
                                ? '-${p.discountPercent}%'
                                : p.badge.toUpperCase(),
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Wishlist toggle
                  Positioned(
                    top: 7,
                    right: 7,
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        state.toggleWishlist(p.id);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Icon(
                          wished
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 16,
                          color: wished
                              ? TapOnColors.crimson
                              : TapOnColors.inkSecondary,
                        ),
                      ),
                    ),
                  ),
                  // Low-stock urgency indicator
                  if (p.stockLeft <= 5 && !widget.compact)
                    Positioned(
                      bottom: 7,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.68),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Only ${p.stockLeft} left',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: TapOnColors.goldLight,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Info area
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                    10, 8, 10, widget.compact ? 8 : 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            p.brand.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: TapOnColors.goldDeep,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                        const Icon(Icons.verified_rounded,
                            size: 11, color: TapOnColors.emerald),
                      ],
                    ),
                    const SizedBox(height: 2.5),
                    Text(
                      p.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: widget.compact ? 11.8 : 12.6,
                        fontWeight: FontWeight.w600,
                        color: TapOnColors.ink,
                        height: 1.24,
                      ),
                    ),
                    if (!widget.compact) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              size: 13, color: Color(0xFFE5A93B)),
                          const SizedBox(width: 2),
                          Text(
                            '${p.rating}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: TapOnColors.ink,
                            ),
                          ),
                          Text(
                            ' (${p.soldCount >= 1000 ? '${(p.soldCount / 1000).toStringAsFixed(1)}k' : p.soldCount})',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10.5,
                              color: TapOnColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const Spacer(),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  state.formatPrice(p.price),
                                  maxLines: 1,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: widget.compact ? 13.5 : 15,
                                    fontWeight: FontWeight.w800,
                                    color: p.isLightningDeal
                                        ? TapOnColors.crimson
                                        : TapOnColors.ink,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ),
                              if (p.originalPrice > p.price)
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    state.formatPrice(p.originalPrice),
                                    maxLines: 1,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10.2,
                                      color: TapOnColors.inkMuted,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        // Circular quick-add cart button (Reference 04 inspired)
                        GestureDetector(
                          onTap: () => _quickAdd(state),
                          child: AnimatedScale(
                            scale: _cartBounce ? 0.84 : 1.0,
                            duration: const Duration(milliseconds: 140),
                            curve: Curves.easeOutBack,
                            child: Container(
                              width: widget.compact ? 32 : 36,
                              height: widget.compact ? 32 : 36,
                              decoration: BoxDecoration(
                                color: _cartBounce
                                    ? TapOnColors.obsidian
                                    : TapOnColors.surface,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _cartBounce
                                      ? TapOnColors.obsidian
                                      : TapOnColors.borderStrong,
                                  width: 1.2,
                                ),
                              ),
                              child: Icon(
                                _cartBounce
                                    ? Icons.check_rounded
                                    : Icons.add_shopping_cart_rounded,
                                size: widget.compact ? 15 : 17,
                                color: _cartBounce
                                    ? TapOnColors.goldLight
                                    : TapOnColors.obsidian,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
