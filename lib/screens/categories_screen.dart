import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/responsive.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../data/catalog.dart';
import '../models/models.dart';
import '../widgets/product_card.dart';
import 'cart_screen.dart';
import 'search_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  int _selectedIdx = 0;

  @override
  Widget build(BuildContext context) {
    final cats = TapOnCatalog.categories;
    final active = cats[_selectedIdx];
    final items = TapOnCatalog.products
        .where((p) => p.category == active.name)
        .toList();

    return Scaffold(
      backgroundColor: TapOnColors.canvas,
      appBar: AppBar(
        backgroundColor: TapOnColors.surface,
        title: Text('Collections', style: taponSerif(size: 24)),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                TapOnRoute(page: const SearchScreen(standalone: true)),
              );
            },
            icon: const Icon(Icons.search_rounded),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  TapOnRoute(page: const CartScreen()),
                );
              },
              icon: const Icon(Icons.shopping_bag_outlined),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          // Left curated vertical category rail
          Container(
            width: 96,
            color: TapOnColors.surface,
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 6, bottom: 110),
              itemCount: cats.length,
              itemBuilder: (_, idx) {
                final c = cats[idx];
                final selected = idx == _selectedIdx;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedIdx = idx);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 8),
                    decoration: BoxDecoration(
                      color: selected
                          ? TapOnColors.canvas
                          : TapOnColors.surface,
                      border: Border(
                        left: BorderSide(
                          color: selected
                              ? TapOnColors.gold
                              : Colors.transparent,
                          width: 3.5,
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected
                                  ? TapOnColors.obsidian
                                  : TapOnColors.border,
                              width: selected ? 1.8 : 1,
                            ),
                          ),
                          child: ClipOval(
                            child: Image.asset(c.image, fit: BoxFit.cover),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          c.name,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight:
                                selected ? FontWeight.w800 : FontWeight.w500,
                            color: selected
                                ? TapOnColors.obsidian
                                : TapOnColors.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // Right editorial category content + product grid
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: ListView(
                key: ValueKey(active.name),
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 112),
                children: [
                  _CategoryBanner(
                    category: active,
                    onTap: () {
                      Navigator.of(context).push(
                        TapOnRoute(
                          page: SearchScreen(
                            initialQuery: active.name,
                            standalone: true,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Curated Subcategories',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: TapOnColors.obsidian,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: active.subcategories
                        .map((sub) => GestureDetector(
                              onTap: () {
                                Navigator.of(context).push(
                                  TapOnRoute(
                                    page: SearchScreen(
                                      initialQuery: active.name,
                                      standalone: true,
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 7),
                                decoration: BoxDecoration(
                                  color: TapOnColors.surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: TapOnColors.border),
                                ),
                                child: Text(
                                  sub,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: TapOnColors.ink,
                                  ),
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${items.length} Available Pieces',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: TapOnColors.obsidian,
                        ),
                      ),
                      const Icon(Icons.verified_rounded,
                          size: 16, color: TapOnColors.emerald),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LayoutBuilder(
                    builder: (_, constraints) {
                      final cols = constraints.maxWidth >= 600 ? 3 : 2;
                      final ratio = TapOnResponsive.productCardAspectRatio(
                        constraints.maxWidth,
                        columns: cols,
                        spacing: 10,
                        horizontalPadding: 0,
                        compact: true,
                      );
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: ratio,
                        ),
                        itemCount: items.length,
                        itemBuilder: (_, idx) => ProductCard(
                          product: items[idx],
                          heroPrefix: 'cat_${active.name}',
                          compact: true,
                        ).animate().fadeIn(
                              delay: Duration(milliseconds: idx * 50),
                              duration: 280.ms,
                            ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBanner extends StatelessWidget {
  final CategoryInfo category;
  final VoidCallback onTap;

  const _CategoryBanner({
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 132,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(category.image, fit: BoxFit.cover),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      TapOnColors.obsidian.withValues(alpha: 0.88),
                      TapOnColors.obsidian.withValues(alpha: 0.35),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'TAPON EDIT',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: TapOnColors.goldLight,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      category.name,
                      style: taponSerif(size: 24, color: Colors.white),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      category.subtitle,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
