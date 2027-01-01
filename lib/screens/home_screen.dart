import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../core/app_state.dart';
import '../core/responsive.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../data/catalog.dart';
import '../models/models.dart';
import '../widgets/common_sheets.dart';
import '../widgets/countdown_timer.dart';
import '../widgets/product_card.dart';
import '../widgets/shimmer_widgets.dart';
import '../widgets/tapon_logo.dart';
import 'cart_screen.dart';
import 'notifications_screen.dart';
import 'product_detail_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _editorialController = PageController();
  bool _refreshing = false;

  static const _tabs = [
    (key: 'All', label: 'All', icon: null),
    (key: 'Lightning', label: 'Lightning', icon: Icons.bolt_rounded),
    (key: 'Watches', label: 'Watches', icon: null),
    (key: 'Perfumes', label: 'Perfumes', icon: null),
    (key: 'Bags', label: 'Bags', icon: null),
    (key: 'Eyewear', label: 'Eyewear', icon: null),
    (key: 'Jewelry', label: 'Jewelry', icon: null),
    (key: 'Accessories', label: 'Atelier', icon: null),
  ];

  @override
  void dispose() {
    _editorialController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    setState(() => _refreshing = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _refreshing = false);
  }

  List<Product> _filteredProducts(String category) {
    if (category == 'All') return TapOnCatalog.products;
    if (category == 'Lightning') {
      return TapOnCatalog.products
          .where((p) => p.isLightningDeal || p.isVaultDeal)
          .toList();
    }
    return TapOnCatalog.products
        .where((p) => p.category == category)
        .toList();
  }

  void _openSearch([String initialQuery = '']) {
    Navigator.of(context).push(
      TapOnRoute(page: SearchScreen(initialQuery: initialQuery, standalone: true)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TapOnState>();
    final activeCat = state.selectedHomeCategory;
    final products = _filteredProducts(activeCat);
    final lightning = TapOnCatalog.products.where((p) => p.isLightningDeal).toList();
    final vault = TapOnCatalog.products.where((p) => p.isVaultDeal).toList();

    final screenW = TapOnResponsive.width(context);
    final hPad = TapOnResponsive.pagePadding(context);
    final cols = TapOnResponsive.gridColumns(
      screenW.clamp(0, TapOnResponsive.maxCatalogWidth),
    );
    final cardRatio = TapOnResponsive.productCardAspectRatio(
      screenW.clamp(0, TapOnResponsive.maxCatalogWidth),
      columns: cols,
      spacing: 12,
      horizontalPadding: hPad,
    );
    final isWide = screenW >= 660;

    return Scaffold(
      backgroundColor: TapOnColors.canvas,
      body: RefreshIndicator(
        color: TapOnColors.gold,
        backgroundColor: TapOnColors.obsidian,
        onRefresh: _onRefresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            // Sticky white brand header + search bar + category strip (Reference 04 inspired)
            SliverAppBar(
              pinned: true,
              floating: true,
              snap: true,
              backgroundColor: TapOnColors.surface,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              toolbarHeight: 58,
              titleSpacing: 16,
              title: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const TapOnWordmark(size: 21),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6.5, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: TapOnColors.obsidian,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.workspace_premium_rounded,
                              size: 10.5, color: TapOnColors.goldLight),
                          const SizedBox(width: 2.5),
                          Text(
                            'VIP',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: TapOnColors.goldLight,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                // Quick Currency Switcher Pill (LKR default)
                GestureDetector(
                  onTap: () => showCurrencyPickerSheet(context),
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 14),
                    padding: const EdgeInsets.symmetric(horizontal: 9),
                    decoration: BoxDecoration(
                      color: TapOnColors.champagneMist,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: TapOnColors.gold.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.currency.code,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: TapOnColors.obsidian,
                            ),
                          ),
                          const Icon(Icons.keyboard_arrow_down_rounded,
                              size: 14, color: TapOnColors.goldDeep),
                        ],
                      ),
                    ),
                  ),
                ),
                // Notification Bell
                IconButton(
                  tooltip: 'Alerts',
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    Navigator.of(context).push(
                      TapOnRoute(page: const NotificationsScreen()),
                    );
                  },
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.notifications_none_rounded,
                          size: 25, color: TapOnColors.obsidian),
                      if (state.unreadNotificationCount > 0)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: const BoxDecoration(
                              color: TapOnColors.crimson,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${state.unreadNotificationCount}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                // Shopping Bag button
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: IconButton(
                    tooltip: 'Bag',
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      Navigator.of(context).push(
                        TapOnRoute(page: const CartScreen()),
                      );
                    },
                    icon: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(Icons.shopping_bag_outlined,
                            size: 24, color: TapOnColors.obsidian),
                        if (state.cartItemCount > 0)
                          Positioned(
                            right: -5,
                            top: -4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4.5, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: TapOnColors.obsidian,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: TapOnColors.gold, width: 1),
                              ),
                              child: Text(
                                state.cartItemCount > 9
                                    ? '9+'
                                    : '${state.cartItemCount}',
                                style: const TextStyle(
                                  color: TapOnColors.goldLight,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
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

            // Search bar + category tabs
            SliverToBoxAdapter(
              child: Container(
                color: TapOnColors.surface,
                child: Column(
                  children: [
                    // Outlined pill search bar with camera + solid obsidian search pill
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
                      child: GestureDetector(
                        onTap: () => _openSearch(),
                        child: Container(
                          height: 46,
                          padding: const EdgeInsets.only(left: 16, right: 4),
                          decoration: BoxDecoration(
                            color: TapOnColors.surface,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: TapOnColors.obsidian,
                              width: 1.4,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Search watches, oud perfumes, leather...',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.2,
                                    color: TapOnColors.inkMuted,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'TapOn Lens',
                                onPressed: () => showVisualSearchSheet(
                                  context,
                                  onCategoryMatched: (q) => _openSearch(q),
                                ),
                                icon: const Icon(
                                  Icons.camera_alt_outlined,
                                  size: 20,
                                  color: TapOnColors.inkSecondary,
                                ),
                              ),
                              Container(
                                width: 46,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: TapOnColors.obsidian,
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: const Icon(
                                  Icons.search_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Horizontal category tab strip with active underline indicator
                    SizedBox(
                      height: 40,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: _tabs.length,
                        itemBuilder: (_, idx) {
                          final t = _tabs[idx];
                          final selected = activeCat == t.key;
                          return GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              state.setHomeCategory(t.key);
                            },
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (t.icon != null) ...[
                                        Icon(
                                          t.icon,
                                          size: 14,
                                          color: selected
                                              ? TapOnColors.crimson
                                              : TapOnColors.amber,
                                        ),
                                        const SizedBox(width: 2),
                                      ],
                                      Text(
                                        t.label,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13.5,
                                          fontWeight: selected
                                              ? FontWeight.w800
                                              : FontWeight.w600,
                                          color: selected
                                              ? TapOnColors.obsidian
                                              : TapOnColors.inkSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    height: 2.5,
                                    width: selected ? 26 : 0,
                                    decoration: BoxDecoration(
                                      color: t.key == 'Lightning'
                                          ? TapOnColors.crimson
                                          : TapOnColors.obsidian,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const Divider(height: 1),
                  ],
                ),
              ),
            ),

            // Two-column Trust Strip + Emerald Guarantee Banner (Reference 04 inspired)
            if (activeCat == 'All') ...[
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    Container(
                      color: TapOnColors.champagneMist,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: _trustCell(
                              Icons.check_rounded,
                              TapOnColors.emerald,
                              'Free insured shipping',
                              'Express 24h dispatch',
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 28,
                            margin: const EdgeInsets.symmetric(horizontal: 12),
                            color: TapOnColors.borderStrong,
                          ),
                          Expanded(
                            child: _trustCell(
                              Icons.assignment_return_outlined,
                              TapOnColors.obsidian,
                              '30-day free returns',
                              'For EVERY sealed order',
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                      child: GestureDetector(
                        onTap: () => showAuthenticitySheet(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: TapOnColors.emerald,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.verified_user_rounded,
                                  color: Colors.white, size: 17),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '100% Authenticated • Price Match Guarantee',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.4,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded,
                                  color: Colors.white, size: 19),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Dark Editorial 3-Panel Hero Carousel (Reference 05 inspired!)
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    SizedBox(
                      height: isWide ? 316 : 256,
                      child: PageView.builder(
                        controller: _editorialController,
                        itemCount: TapOnCatalog.editorialSlides.length,
                        itemBuilder: (_, idx) {
                          final slide = TapOnCatalog.editorialSlides[idx];
                          return _EditorialHeroCard(
                            slide: slide,
                            onAction: () {
                              if (slide.filterCategory == 'All') {
                                state.setTab(1);
                              } else {
                                state.setHomeCategory(slide.filterCategory);
                              }
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    SmoothPageIndicator(
                      controller: _editorialController,
                      count: TapOnCatalog.editorialSlides.length,
                      effect: const ExpandingDotsEffect(
                        dotWidth: 6,
                        dotHeight: 6,
                        expansionFactor: 3.4,
                        spacing: 5,
                        dotColor: TapOnColors.borderStrong,
                        activeDotColor: TapOnColors.obsidian,
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                ).animate().fadeIn(duration: 450.ms).slideY(
                      begin: 0.04,
                      end: 0,
                      duration: 450.ms,
                    ),
              ),

              // Dual Live Deal Cards Side-by-Side (Reference 04 inspired!)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _DualDealCard(
                          title: 'Lightning deals',
                          icon: Icons.bolt_rounded,
                          accent: TapOnColors.amber,
                          bgTint: const Color(0xFFFFF5E8),
                          product: lightning.first,
                          showTimer: true,
                          state: state,
                          onHeaderTap: () => state.setHomeCategory('Lightning'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DualDealCard(
                          title: 'Private Vault',
                          icon: Icons.trending_down_rounded,
                          accent: TapOnColors.crimson,
                          bgTint: const Color(0xFFFDF0F1),
                          product: vault.first,
                          showTimer: false,
                          state: state,
                          onHeaderTap: () => state.setHomeCategory('Lightning'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Curated Maison Houses horizontal pill rail
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: 'Featured Houses',
                      subtitle: 'Authorized & authenticated collections',
                      actionLabel: 'All',
                      onAction: () => state.setTab(1),
                    ),
                    SizedBox(
                      height: 44,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        itemCount: TapOnCatalog.brandHouses.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (_, idx) {
                          final brand = TapOnCatalog.brandHouses[idx];
                          return GestureDetector(
                            onTap: () => _openSearch(brand),
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(
                                color: TapOnColors.surface,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: TapOnColors.border),
                              ),
                              child: Center(
                                child: Text(
                                  brand.toUpperCase(),
                                  style: GoogleFonts.playfairDisplay(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: TapOnColors.obsidian,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                ),
              ),

              // Trending Flash Drop horizontal carousel
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    SectionHeader(
                      title: 'Ending Soon',
                      trailing: const CountdownTimerBadge(compact: true),
                      actionLabel: 'See all',
                      onAction: () => state.setHomeCategory('Lightning'),
                    ),
                    SizedBox(
                      height: 248,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        itemCount: lightning.length + 1,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (_, idx) {
                          final item = idx < lightning.length
                              ? lightning[idx]
                              : vault[1 % vault.length];
                          return SizedBox(
                            width: 158,
                            child: ProductCard(
                              product: item,
                              heroPrefix: 'flash_$idx',
                              compact: true,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                ),
              ),
            ],

            // Main Section Heading
            SliverToBoxAdapter(
              child: SectionHeader(
                title: activeCat == 'All'
                    ? 'Recommended For You'
                    : activeCat == 'Lightning'
                        ? 'Lightning & Private Vault'
                        : activeCat,
                subtitle: '${products.length} verified luxury pieces',
                actionLabel: activeCat == 'All' ? 'Filter' : 'Reset',
                onAction: () {
                  if (activeCat == 'All') {
                    _openSearch();
                  } else {
                    state.setHomeCategory('All');
                  }
                },
              ),
            ),

            // 2-Column Discovery Product Grid (with shimmer on refresh)
            if (_refreshing)
              const SliverToBoxAdapter(child: ProductGridShimmer(count: 6))
            else
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: hPad),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: cardRatio,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final p = products[index];
                      return ProductCard(
                        product: p,
                        heroPrefix: 'home_$activeCat',
                      )
                          .animate()
                          .fadeIn(
                            delay: Duration(milliseconds: (index % 6) * 45),
                            duration: 340.ms,
                          )
                          .slideY(
                            begin: 0.05,
                            end: 0,
                            delay: Duration(milliseconds: (index % 6) * 45),
                            duration: 340.ms,
                            curve: Curves.easeOutCubic,
                          );
                    },
                    childCount: products.length,
                  ),
                ),
              ),

            // Bottom clearance for floating pill navigation bar
            const SliverToBoxAdapter(child: SizedBox(height: 112)),
          ],
        ),
      ),
    );
  }

  Widget _trustCell(
    IconData icon,
    Color color,
    String title,
    String subtitle,
  ) {
    return Row(
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10.2,
                  color: TapOnColors.inkSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Dark obsidian editorial card with 3 staggered photographic panels (Reference 05 upgrade).
class _EditorialHeroCard extends StatelessWidget {
  final EditorialSlide slide;
  final VoidCallback onAction;

  const _EditorialHeroCard({
    required this.slide,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: slide.gradientColors,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      slide.eyebrow,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: TapOnColors.goldLight,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      slide.headline,
                      style: taponSerif(
                        size: 22,
                        weight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.12,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onAction,
                child: Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    gradient: TapOnColors.goldGradient,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(
                    slide.ctaLabel,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: TapOnColors.obsidian,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // 3-panel photographic collage row (inspired by Reference 05)
          Expanded(
            child: Row(
              children: List.generate(3, (idx) {
                return Expanded(
                  flex: idx == 1 ? 5 : 4,
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: idx == 0 ? 0 : 4,
                      right: idx == 2 ? 0 : 4,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            slide.panelImages[idx],
                            fit: BoxFit.cover,
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.25),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _DualDealCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accent;
  final Color bgTint;
  final Product product;
  final bool showTimer;
  final TapOnState state;
  final VoidCallback onHeaderTap;

  const _DualDealCard({
    required this.title,
    required this.icon,
    required this.accent,
    required this.bgTint,
    required this.product,
    required this.showTimer,
    required this.state,
    required this.onHeaderTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          TapOnRoute(
            page: ProductDetailScreen(
              product: product,
              heroTag: 'deal_${product.id}',
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: bgTint,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: accent.withValues(alpha: 0.16)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: onHeaderTap,
              child: Row(
                children: [
                  Icon(icon, size: 15, color: accent),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.2,
                        fontWeight: FontWeight.w800,
                        color: accent,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 16, color: accent),
                ],
              ),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 1.22,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(product.primaryImage, fit: BoxFit.cover),
                    if (showTimer)
                      const Positioned(
                        bottom: 6,
                        left: 6,
                        child: CountdownTimerBadge(compact: true),
                      )
                    else
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: TapOnColors.crimson,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '-${product.discountPercent}% OFF',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              product.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.2,
                fontWeight: FontWeight.w600,
                color: TapOnColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      state.formatPrice(product.price),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: accent,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      state.formatPrice(product.originalPrice),
                      maxLines: 1,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10.2,
                        color: TapOnColors.inkMuted,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
