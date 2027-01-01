import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../core/app_state.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../data/catalog.dart';
import '../models/models.dart';
import '../widgets/common_sheets.dart';
import '../widgets/countdown_timer.dart';
import '../widgets/product_card.dart';
import 'cart_screen.dart';
import 'checkout_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final String heroTag;

  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.heroTag,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final PageController _galleryController = PageController();
  int _imageIndex = 0;
  int _sizeIndex = 0;
  int _finishIndex = 0;
  int _quantity = 1;
  bool _addedFeedback = false;

  double get _computedUnitPrice {
    final p = widget.product;
    final sizeDelta = p.sizeVariants.isNotEmpty
        ? p.sizeVariants[_sizeIndex].priceDelta
        : 0.0;
    final finishDelta = p.finishVariants.isNotEmpty
        ? p.finishVariants[_finishIndex].priceDelta
        : 0.0;
    return p.price + sizeDelta + finishDelta;
  }

  String get _selectedSize => widget.product.sizeVariants.isNotEmpty
      ? widget.product.sizeVariants[_sizeIndex].label
      : 'Standard';

  String get _selectedFinish => widget.product.finishVariants.isNotEmpty
      ? widget.product.finishVariants[_finishIndex].label
      : 'Signature';

  @override
  void dispose() {
    _galleryController.dispose();
    super.dispose();
  }

  void _addToBag(TapOnState state) async {
    HapticFeedback.mediumImpact();
    await state.addToCart(
      widget.product,
      quantity: _quantity,
      size: _selectedSize,
      finish: _selectedFinish,
      unitPrice: _computedUnitPrice,
    );
    if (!mounted) return;
    setState(() => _addedFeedback = true);
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _addedFeedback = false);
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$_quantity× ${widget.product.brand} added to bag'),
          action: SnackBarAction(
            label: 'BAG',
            textColor: TapOnColors.goldLight,
            onPressed: () {
              Navigator.of(context).push(
                TapOnRoute(page: const CartScreen()),
              );
            },
          ),
        ),
      );
  }

  void _buyNow() {
    HapticFeedback.mediumImpact();
    final directItem = CartItem(
      key: 'direct_${widget.product.id}|$_selectedSize|$_selectedFinish',
      product: widget.product,
      quantity: _quantity,
      selectedSize: _selectedSize,
      selectedFinish: _selectedFinish,
      unitPrice: _computedUnitPrice,
    );
    Navigator.of(context).push(
      TapOnRoute(
        page: CheckoutScreen(directItems: [directItem]),
        slideFromBottom: true,
      ),
    );
  }

  void _openZoomViewer(String imgPath) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.94),
      builder: (_) => GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: Image.asset(imgPath, fit: BoxFit.contain),
                ),
              ),
              Positioned(
                top: 44,
                right: 18,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded,
                      color: Colors.white, size: 28),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TapOnState>();
    final p = widget.product;
    final wished = state.isWishlisted(p.id);
    final related = TapOnCatalog.products
        .where((e) => e.id != p.id)
        .take(6)
        .toList();

    return Scaffold(
      backgroundColor: TapOnColors.canvas,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Full-bleed swipeable gallery with Hero transition
              SliverToBoxAdapter(
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.48,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      PageView.builder(
                        controller: _galleryController,
                        itemCount: p.images.length,
                        onPageChanged: (i) => setState(() => _imageIndex = i),
                        itemBuilder: (_, idx) {
                          final img = Image.asset(
                            p.images[idx],
                            fit: BoxFit.cover,
                          );
                          return GestureDetector(
                            onTap: () => _openZoomViewer(p.images[idx]),
                            child: idx == 0
                                ? Hero(tag: widget.heroTag, child: img)
                                : img,
                          );
                        },
                      ),
                      // Top scrim for button legibility
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: 110,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.42),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Top floating buttons
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _glassCircleButton(
                                Icons.arrow_back_rounded,
                                () => Navigator.pop(context),
                              ),
                              Row(
                                children: [
                                  _glassCircleButton(
                                    Icons.ios_share_rounded,
                                    () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                              'Link copied for ${p.title}'),
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  _glassCircleButton(
                                    wished
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    () {
                                      HapticFeedback.selectionClick();
                                      state.toggleWishlist(p.id);
                                    },
                                    iconColor: wished
                                        ? TapOnColors.crimson
                                        : TapOnColors.obsidian,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Bottom image counter + dots
                      Positioned(
                        bottom: 18,
                        left: 16,
                        right: 16,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                '${_imageIndex + 1} / ${p.images.length}  •  Tap to zoom',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (p.images.length > 1)
                              SmoothPageIndicator(
                                controller: _galleryController,
                                count: p.images.length,
                                effect: const ExpandingDotsEffect(
                                  dotHeight: 6,
                                  dotWidth: 6,
                                  expansionFactor: 3,
                                  spacing: 5,
                                  dotColor: Colors.white54,
                                  activeDotColor: TapOnColors.goldLight,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Main rounded white details sheet body
              SliverToBoxAdapter(
                child: Container(
                  transform: Matrix4.translationValues(0, -14, 0),
                  decoration: const BoxDecoration(
                    color: TapOnColors.surface,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(26)),
                  ),
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Deal countdown banner if lightning/vault
                      if (p.isLightningDeal || p.isVaultDeal)
                        Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: p.isLightningDeal
                                  ? [
                                      TapOnColors.crimson,
                                      const Color(0xFF8F1822)
                                    ]
                                  : [
                                      TapOnColors.emerald,
                                      const Color(0xFF0A4732)
                                    ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                p.isLightningDeal
                                    ? Icons.bolt_rounded
                                    : Icons.trending_down_rounded,
                                color: TapOnColors.goldLight,
                                size: 17,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  p.isLightningDeal
                                      ? 'LIGHTNING DROP • ${p.discountPercent}% OFF'
                                      : 'PRIVATE VAULT • SAVE ${p.discountPercent}%',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                              const CountdownTimerBadge(
                                compact: true,
                                backgroundColor: Colors.black26,
                                textColor: Colors.white,
                              ),
                            ],
                          ),
                        ),

                      // Brand + Verified tag
                      Row(
                        children: [
                          Text(
                            p.brand.toUpperCase(),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: TapOnColors.goldDeep,
                              letterSpacing: 1.4,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2.5),
                            decoration: BoxDecoration(
                              color: TapOnColors.emeraldLight,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.verified_rounded,
                                    size: 11, color: TapOnColors.emerald),
                                SizedBox(width: 3),
                                Text(
                                  'Verified',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: TapOnColors.emerald,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Text(
                            p.origin,
                            style: const TextStyle(
                              fontSize: 11,
                              color: TapOnColors.inkMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        p.title,
                        style: taponSerif(size: 25, height: 1.15),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        p.shortNote,
                        style: const TextStyle(
                          fontSize: 13,
                          color: TapOnColors.inkSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Price + rating row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            state.formatPrice(_computedUnitPrice),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: p.isLightningDeal
                                  ? TapOnColors.crimson
                                  : TapOnColors.obsidian,
                              letterSpacing: -0.6,
                            ),
                          ),
                          const SizedBox(width: 9),
                          if (p.originalPrice > p.price)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                state.formatPrice(p.originalPrice),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  color: TapOnColors.inkMuted,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: TapOnColors.champagneMist,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star_rounded,
                                    size: 16, color: Color(0xFFE5A93B)),
                                const SizedBox(width: 3),
                                Text(
                                  '${p.rating}',
                                  style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800),
                                ),
                                Text(
                                  ' (${p.reviewCount})',
                                  style: const TextStyle(
                                      fontSize: 11.5,
                                      color: TapOnColors.inkSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      // Stock scarcity bar
                      if (p.stockLeft <= 8) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: (12 - p.stockLeft).clamp(2, 11) / 12,
                                  minHeight: 5,
                                  backgroundColor: TapOnColors.crimsonLight,
                                  valueColor: const AlwaysStoppedAnimation(
                                      TapOnColors.crimson),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Only ${p.stockLeft} left in vault',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: TapOnColors.crimson,
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 16),

                      // Finish / Color swatch selector
                      if (p.finishVariants.isNotEmpty) ...[
                        Row(
                          children: [
                            const Text(
                              'Edition / Finish: ',
                              style: TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w700),
                            ),
                            Text(
                              _selectedFinish,
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: TapOnColors.goldDeep),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: List.generate(
                            p.finishVariants.length,
                            (idx) {
                              final f = p.finishVariants[idx];
                              final active = idx == _finishIndex;
                              return GestureDetector(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _finishIndex = idx);
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? TapOnColors.champagneMist
                                        : TapOnColors.surface,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: active
                                          ? TapOnColors.obsidian
                                          : TapOnColors.borderStrong,
                                      width: active ? 1.6 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (f.swatchColor != null) ...[
                                        Container(
                                          width: 16,
                                          height: 16,
                                          decoration: BoxDecoration(
                                            color: f.swatchColor,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                                color: Colors.black12),
                                          ),
                                        ),
                                        const SizedBox(width: 7),
                                      ],
                                      Text(
                                        f.label,
                                        style: const TextStyle(
                                            fontSize: 12.2,
                                            fontWeight: FontWeight.w700),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 18),
                      ],

                      // Size / Volume selector
                      if (p.sizeVariants.isNotEmpty) ...[
                        const Text(
                          'Size / Volume',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children:
                              List.generate(p.sizeVariants.length, (idx) {
                            final s = p.sizeVariants[idx];
                            final active = idx == _sizeIndex;
                            return GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _sizeIndex = idx);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: active
                                      ? TapOnColors.obsidian
                                      : TapOnColors.surface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: active
                                        ? TapOnColors.obsidian
                                        : TapOnColors.borderStrong,
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      s.label,
                                      style: TextStyle(
                                        fontSize: 12.8,
                                        fontWeight: FontWeight.w700,
                                        color: active
                                            ? Colors.white
                                            : TapOnColors.ink,
                                      ),
                                    ),
                                    if (s.sublabel != null)
                                      Text(
                                        s.sublabel!,
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: active
                                              ? TapOnColors.goldLight
                                              : TapOnColors.inkMuted,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 18),
                      ],

                      // Quantity stepper
                      Row(
                        children: [
                          const Text(
                            'Quantity',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                          const Spacer(),
                          Container(
                            decoration: BoxDecoration(
                              color: TapOnColors.surfaceAlt,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(Icons.remove_rounded,
                                      size: 18),
                                  onPressed: _quantity > 1
                                      ? () => setState(() => _quantity--)
                                      : null,
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  child: Text(
                                    '$_quantity',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon:
                                      const Icon(Icons.add_rounded, size: 18),
                                  onPressed: _quantity < p.stockLeft
                                      ? () => setState(() => _quantity++)
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),
                      // Trust mini cards
                      GestureDetector(
                        onTap: () => showAuthenticitySheet(context),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: TapOnColors.champagneMist,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: TapOnColors.gold.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            children: [
                              _miniTrust(Icons.local_shipping_outlined,
                                  'Free Express'),
                              _miniTrust(
                                  Icons.verified_user_outlined, 'Verified Seal'),
                              _miniTrust(Icons.workspace_premium_outlined,
                                  p.warranty.split(' ').take(2).join(' ')),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),
                      // Story & Specs accordions
                      Theme(
                        data: Theme.of(context)
                            .copyWith(dividerColor: Colors.transparent),
                        child: Column(
                          children: [
                            ExpansionTile(
                              initiallyExpanded: true,
                              tilePadding: EdgeInsets.zero,
                              title: const Text(
                                'Craftsmanship & Story',
                                style: TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                              children: [
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    p.description,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      height: 1.55,
                                      color: TapOnColors.inkSecondary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                              ],
                            ),
                            const Divider(),
                            ExpansionTile(
                              initiallyExpanded: true,
                              tilePadding: EdgeInsets.zero,
                              title: const Text(
                                'Specifications',
                                style: TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                              children: p.specs.entries
                                  .map((e) => Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 6),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              flex: 4,
                                              child: Text(
                                                e.key,
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  color:
                                                      TapOnColors.inkSecondary,
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              flex: 5,
                                              child: Text(
                                                e.value,
                                                textAlign: TextAlign.right,
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ))
                                  .toList(),
                            ),
                            const Divider(),
                            ExpansionTile(
                              initiallyExpanded: true,
                              tilePadding: EdgeInsets.zero,
                              title: Text(
                                'Member Reviews (${p.reviewCount})',
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                              children: p.reviews
                                  .map((r) => Container(
                                        margin:
                                            const EdgeInsets.only(bottom: 10),
                                        padding: const EdgeInsets.all(13),
                                        decoration: BoxDecoration(
                                          color: TapOnColors.canvas,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  r.author,
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontSize: 13),
                                                ),
                                                const SizedBox(width: 6),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 6,
                                                      vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: TapOnColors.obsidian,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                  ),
                                                  child: Text(
                                                    r.tier,
                                                    style: const TextStyle(
                                                      fontSize: 9,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          TapOnColors.goldLight,
                                                    ),
                                                  ),
                                                ),
                                                const Spacer(),
                                                Text(
                                                  r.date,
                                                  style: const TextStyle(
                                                      fontSize: 11,
                                                      color:
                                                          TapOnColors.inkMuted),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 5),
                                            Row(
                                              children: List.generate(
                                                5,
                                                (i) => Icon(
                                                  i < r.rating.round()
                                                      ? Icons.star_rounded
                                                      : Icons
                                                          .star_outline_rounded,
                                                  size: 14,
                                                  color:
                                                      const Color(0xFFE5A93B),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              r.comment,
                                              style: const TextStyle(
                                                fontSize: 12.6,
                                                height: 1.45,
                                                color: TapOnColors.inkSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ))
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Complete the look
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                      child: Text('Pairs Effortlessly With',
                          style: taponSerif(size: 20)),
                    ),
                    SizedBox(
                      height: 244,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        itemCount: related.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (_, idx) => SizedBox(
                          width: 156,
                          child: ProductCard(
                            product: related[idx],
                            heroPrefix: 'rel_${p.id}_$idx',
                            compact: true,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ],
          ),

          // Sticky bottom Add to Bag + Buy Now bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                16,
                12,
                16,
                MediaQuery.of(context).padding.bottom + 12,
              ),
              decoration: BoxDecoration(
                color: TapOnColors.surface,
                border: const Border(top: BorderSide(color: TapOnColors.border)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 18,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: OutlinedButton.icon(
                      onPressed: () => _addToBag(state),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        side: BorderSide(
                          color: _addedFeedback
                              ? TapOnColors.emerald
                              : TapOnColors.obsidian,
                          width: 1.4,
                        ),
                      ),
                      icon: Icon(
                        _addedFeedback
                            ? Icons.check_circle_rounded
                            : Icons.shopping_bag_outlined,
                        size: 19,
                        color: _addedFeedback
                            ? TapOnColors.emerald
                            : TapOnColors.obsidian,
                      ),
                      label: Text(
                        _addedFeedback ? 'Added!' : 'Add to Bag',
                        style: TextStyle(
                          color: _addedFeedback
                              ? TapOnColors.emerald
                              : TapOnColors.obsidian,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 6,
                    child: ElevatedButton(
                      onPressed: _buyNow,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        backgroundColor: TapOnColors.obsidian,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Buy Now'),
                            const SizedBox(width: 6),
                            Text(
                              '• ${state.formatPrice(_computedUnitPrice * _quantity)}',
                              style: const TextStyle(
                                color: TapOnColors.goldLight,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glassCircleButton(
    IconData icon,
    VoidCallback onTap, {
    Color iconColor = TapOnColors.obsidian,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 10,
            ),
          ],
        ),
        child: Icon(icon, size: 20, color: iconColor),
      ),
    );
  }

  Widget _miniTrust(IconData icon, String label) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 20, color: TapOnColors.goldDeep),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.8,
              fontWeight: FontWeight.w700,
              color: TapOnColors.obsidian,
            ),
          ),
        ],
      ),
    );
  }
}
