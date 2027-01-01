import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/responsive.dart';
import '../core/theme.dart';
import '../data/catalog.dart';
import '../models/models.dart';
import '../widgets/common_sheets.dart';
import '../widgets/product_card.dart';

class SearchScreen extends StatefulWidget {
  final String initialQuery;
  final bool standalone;

  const SearchScreen({
    super.key,
    this.initialQuery = '',
    this.standalone = false,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _controller;
  String _query = '';
  String _sortBy = 'Featured'; // Featured, Price Low, Price High, Top Rated, Discount
  String _selectedCategory = 'All';
  String _selectedBrand = 'All';
  RangeValues _priceRange = const RangeValues(0, 5000);

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    _query = widget.initialQuery;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Product> _results() {
    final q = _query.trim().toLowerCase();
    var list = TapOnCatalog.products.where((p) {
      if (_selectedCategory != 'All' && p.category != _selectedCategory) {
        return false;
      }
      if (_selectedBrand != 'All' && p.brand != _selectedBrand) {
        return false;
      }
      if (p.price < _priceRange.start || p.price > _priceRange.end) {
        return false;
      }
      if (q.isEmpty) return true;
      return p.title.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          p.shortNote.toLowerCase().contains(q);
    }).toList();

    switch (_sortBy) {
      case 'Price Low':
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'Price High':
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'Top Rated':
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'Discount':
        list.sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
        break;
      default:
        list.sort((a, b) => (b.isFeatured ? 1 : 0).compareTo(a.isFeatured ? 1 : 0));
    }
    return list;
  }

  void _applyQuery(String value) {
    setState(() {
      _query = value;
      _controller.text = value;
      _controller.selection =
          TextSelection.collapsed(offset: _controller.text.length);
    });
    if (value.trim().isNotEmpty) {
      context.read<TapOnState>().addRecentSearch(value);
    }
  }

  void _openFilterSheet() {
    final appState = context.read<TapOnState>();
    String tempCat = _selectedCategory;
    String tempBrand = _selectedBrand;
    String tempSort = _sortBy;
    RangeValues tempPrice = _priceRange;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.9,
          builder: (_, scrollController) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: TapOnColors.borderStrong,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Refine Selection', style: taponSerif(size: 22)),
                    TextButton(
                      onPressed: () => setModalState(() {
                        tempCat = 'All';
                        tempBrand = 'All';
                        tempSort = 'Featured';
                        tempPrice = const RangeValues(0, 5000);
                      }),
                      child: const Text('Reset'),
                    ),
                  ],
                ),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    children: [
                      _filterHeading('Sort By'),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          'Featured',
                          'Price Low',
                          'Price High',
                          'Top Rated',
                          'Discount',
                        ]
                            .map((s) => ChoiceChip(
                                  label: Text(s),
                                  selected: tempSort == s,
                                  onSelected: (_) =>
                                      setModalState(() => tempSort = s),
                                  selectedColor: TapOnColors.obsidian,
                                  labelStyle: TextStyle(
                                    color: tempSort == s
                                        ? Colors.white
                                        : TapOnColors.ink,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                      _filterHeading('Category'),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          'All',
                          ...TapOnCatalog.categories.map((c) => c.name),
                        ]
                            .map((c) => ChoiceChip(
                                  label: Text(c),
                                  selected: tempCat == c,
                                  onSelected: (_) =>
                                      setModalState(() => tempCat = c),
                                  selectedColor: TapOnColors.obsidian,
                                  labelStyle: TextStyle(
                                    color: tempCat == c
                                        ? Colors.white
                                        : TapOnColors.ink,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                      _filterHeading('Maison / Brand'),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: ['All', ...TapOnCatalog.brandHouses]
                            .map((b) => ChoiceChip(
                                  label: Text(b),
                                  selected: tempBrand == b,
                                  onSelected: (_) =>
                                      setModalState(() => tempBrand = b),
                                  selectedColor: TapOnColors.obsidian,
                                  labelStyle: TextStyle(
                                    color: tempBrand == b
                                        ? Colors.white
                                        : TapOnColors.ink,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _filterHeading('Price Range (${appState.currency.code})'),
                          Text(
                            '${appState.formatPrice(tempPrice.start)} – ${appState.formatPrice(tempPrice.end)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              color: TapOnColors.goldDeep,
                            ),
                          ),
                        ],
                      ),
                      RangeSlider(
                        values: tempPrice,
                        min: 0,
                        max: 5000,
                        divisions: 50,
                        activeColor: TapOnColors.obsidian,
                        inactiveColor: TapOnColors.border,
                        onChanged: (v) => setModalState(() => tempPrice = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _selectedCategory = tempCat;
                        _selectedBrand = tempBrand;
                        _sortBy = tempSort;
                        _priceRange = tempPrice;
                      });
                      Navigator.pop(ctx);
                    },
                    child: const Text('Apply Filters'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _filterHeading(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: TapOnColors.obsidian,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TapOnState>();
    final items = _results();
    final hasActiveFilters = _selectedCategory != 'All' ||
        _selectedBrand != 'All' ||
        _sortBy != 'Featured' ||
        _priceRange.start > 0 ||
        _priceRange.end < 5000;

    return Scaffold(
      backgroundColor: TapOnColors.canvas,
      appBar: AppBar(
        backgroundColor: TapOnColors.surface,
        automaticallyImplyLeading: widget.standalone,
        titleSpacing: widget.standalone ? 0 : 14,
        title: Padding(
          padding: EdgeInsets.only(right: widget.standalone ? 14 : 14),
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: TapOnColors.surfaceAlt,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: TapOnColors.border),
            ),
            child: TextField(
              controller: _controller,
              autofocus: widget.standalone && widget.initialQuery.isEmpty,
              textInputAction: TextInputAction.search,
              onChanged: (v) => setState(() => _query = v),
              onSubmitted: (v) => state.addRecentSearch(v),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                hintText: 'Search watches, perfumes, brands...',
                hintStyle: const TextStyle(
                    fontSize: 13.5, color: TapOnColors.inkMuted),
                prefixIcon: const Icon(Icons.search_rounded,
                    size: 20, color: TapOnColors.obsidian),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 11),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_query.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                      ),
                    IconButton(
                      icon: const Icon(Icons.camera_alt_outlined, size: 19),
                      onPressed: () => showVisualSearchSheet(
                        context,
                        onCategoryMatched: (q) => _applyQuery(q),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          // Recent & Trending pills when query empty
          if (_query.isEmpty) ...[
            if (state.recentSearches.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Recent Searches',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => state.clearRecentSearches(),
                            child: const Text(
                              'Clear',
                              style: TextStyle(
                                fontSize: 12,
                                color: TapOnColors.inkMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 7,
                        runSpacing: 7,
                        children: state.recentSearches
                            .map((s) => InputChip(
                                  label: Text(s,
                                      style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600)),
                                  backgroundColor: TapOnColors.surface,
                                  side: const BorderSide(
                                      color: TapOnColors.border),
                                  onPressed: () => _applyQuery(s),
                                  onDeleted: () => state.removeRecentSearch(s),
                                  deleteIconColor: TapOnColors.inkMuted,
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Trending Now',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: TapOnCatalog.trendingSearches
                          .map((t) => ActionChip(
                                avatar: const Icon(Icons.trending_up_rounded,
                                    size: 14, color: TapOnColors.goldDeep),
                                label: Text(t,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600)),
                                backgroundColor: TapOnColors.champagneMist,
                                side: BorderSide(
                                  color: TapOnColors.gold.withValues(alpha: 0.35),
                                ),
                                onPressed: () => _applyQuery(t),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
          ],

          // Results count + Filter / Sort bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${items.length} curated results${_query.isNotEmpty ? ' for "$_query"' : ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: TapOnColors.inkSecondary,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _openFilterSheet,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: hasActiveFilters
                            ? TapOnColors.obsidian
                            : TapOnColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: hasActiveFilters
                              ? TapOnColors.obsidian
                              : TapOnColors.borderStrong,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.tune_rounded,
                            size: 15,
                            color: hasActiveFilters
                                ? TapOnColors.goldLight
                                : TapOnColors.obsidian,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            hasActiveFilters ? 'Filtered • $_sortBy' : 'Filter',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: hasActiveFilters
                                  ? Colors.white
                                  : TapOnColors.obsidian,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.search_off_rounded,
                          size: 56, color: TapOnColors.inkMuted),
                      const SizedBox(height: 12),
                      Text('No pieces matched', style: taponSerif(size: 22)),
                      const SizedBox(height: 6),
                      const Text(
                        'Try adjusting your filters or explore our full curated catalog.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: TapOnColors.inkSecondary),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () {
                          _controller.clear();
                          setState(() {
                            _query = '';
                            _selectedCategory = 'All';
                            _selectedBrand = 'All';
                            _sortBy = 'Featured';
                            _priceRange = const RangeValues(0, 5000);
                          });
                        },
                        child: const Text('Clear all filters'),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            Builder(builder: (context) {
              final w = TapOnResponsive.width(context);
              final hPad = TapOnResponsive.pagePadding(context);
              final cols = TapOnResponsive.gridColumns(w);
              final ratio = TapOnResponsive.productCardAspectRatio(
                w,
                columns: cols,
                spacing: 12,
                horizontalPadding: hPad,
              );
              return SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: hPad),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: ratio,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, idx) => ProductCard(
                      product: items[idx],
                      heroPrefix: 'search',
                    ).animate().fadeIn(
                          delay: Duration(milliseconds: (idx % 6) * 40),
                          duration: 280.ms,
                        ),
                    childCount: items.length,
                  ),
                ),
              );
            }),

          SliverToBoxAdapter(
            child: SizedBox(height: widget.standalone ? 36 : 112),
          ),
        ],
      ),
    );
  }
}
