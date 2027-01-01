import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/responsive.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../widgets/common_sheets.dart';
import 'checkout_screen.dart';
import 'product_detail_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _promoController = TextEditingController();
  String? _promoError;

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  void _applyCode(TapOnState state, [String? preset]) {
    final code = preset ?? _promoController.text;
    if (preset != null) _promoController.text = preset;
    final err = state.applyPromoCode(code);
    setState(() => _promoError = err);
    if (err == null && code.trim().isNotEmpty) {
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Voucher ${code.toUpperCase()} applied!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TapOnState>();
    final items = state.cart;
    final subtotal = state.selectedCartSubtotal;
    final remaining = (state.freeShippingThreshold - subtotal).clamp(0.0, 9999.0);
    final freeProgress =
        (subtotal / state.freeShippingThreshold).clamp(0.0, 1.0);
    final selectedCount = items.where((i) => i.selected).length;

    return Scaffold(
      backgroundColor: TapOnColors.canvas,
      appBar: AppBar(
        backgroundColor: TapOnColors.surface,
        title: Text(
          'Your Bag (${state.cartItemCount})',
          style: taponSerif(size: 22),
        ),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () =>
                  state.toggleSelectAllCart(!state.allCartSelected),
              child: Text(
                state.allCartSelected ? 'Deselect all' : 'Select all',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: TapOnColors.obsidian,
                ),
              ),
            ),
        ],
      ),
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 84,
                      height: 84,
                      decoration: const BoxDecoration(
                        color: TapOnColors.champagneMist,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.shopping_bag_outlined,
                        size: 38,
                        color: TapOnColors.goldDeep,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Your bag is empty', style: taponSerif(size: 24)),
                    const SizedBox(height: 6),
                    const Text(
                      'Explore curated Swiss timepieces, rare extraits, and Italian leather pieces.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: TapOnColors.inkSecondary),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        state.setTab(0);
                        Navigator.of(context).popUntil((r) => r.isFirst);
                      },
                      child: const Text('Explore TapOn'),
                    ),
                  ],
                ),
              ),
            )
          : Stack(
              children: [
                TapOnResponsive.constrain(
                  maxWidth: TapOnResponsive.maxFormWidth,
                  child: ListView(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 210),
                  children: [
                    // Free shipping progress strip
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: TapOnColors.emeraldLight,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.local_shipping_rounded,
                                  color: TapOnColors.emerald, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  remaining <= 0
                                      ? 'Complimentary insured express shipping unlocked!'
                                      : 'Add ${state.formatPrice(remaining)} more for free insured shipping',
                                  style: const TextStyle(
                                    fontSize: 12.4,
                                    fontWeight: FontWeight.w700,
                                    color: TapOnColors.emerald,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: freeProgress,
                              minHeight: 5,
                              backgroundColor: Colors.white,
                              valueColor: const AlwaysStoppedAnimation(
                                  TapOnColors.emerald),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Cart line items (swipe-to-delete)
                    ...items.map((item) => Dismissible(
                          key: ValueKey(item.key),
                          direction: DismissDirection.endToStart,
                          onDismissed: (_) {
                            state.removeCartItem(item.key);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Removed ${item.product.brand}'),
                              ),
                            );
                          },
                          background: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.only(right: 20),
                            alignment: Alignment.centerRight,
                            decoration: BoxDecoration(
                              color: TapOnColors.crimson,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Icon(Icons.delete_outline_rounded,
                                color: Colors.white, size: 26),
                          ),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: TapOnColors.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: TapOnColors.border),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Checkbox(
                                  value: item.selected,
                                  activeColor: TapOnColors.obsidian,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  onChanged: (_) =>
                                      state.toggleCartItemSelected(item.key),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      TapOnRoute(
                                        page: ProductDetailScreen(
                                          product: item.product,
                                          heroTag: 'cart_${item.key}',
                                        ),
                                      ),
                                    );
                                  },
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: SizedBox(
                                      width: 78,
                                      height: 86,
                                      child: Image.asset(
                                        item.product.primaryImage,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 11),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.product.brand.toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          color: TapOnColors.goldDeep,
                                          letterSpacing: 0.7,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.product.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          height: 1.25,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${item.selectedSize} • ${item.selectedFinish}',
                                        style: const TextStyle(
                                          fontSize: 11.2,
                                          color: TapOnColors.inkMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            state.formatPrice(item.lineTotal),
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                              color: TapOnColors.obsidian,
                                            ),
                                          ),
                                          Container(
                                            decoration: BoxDecoration(
                                              color: TapOnColors.surfaceAlt,
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                _qtyBtn(
                                                  Icons.remove_rounded,
                                                  () {
                                                    HapticFeedback
                                                        .selectionClick();
                                                    state.updateCartQty(
                                                        item.key, -1);
                                                  },
                                                ),
                                                Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(horizontal: 8),
                                                  child: Text(
                                                    '${item.quantity}',
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                ),
                                                _qtyBtn(
                                                  Icons.add_rounded,
                                                  () {
                                                    HapticFeedback
                                                        .selectionClick();
                                                    state.updateCartQty(
                                                        item.key, 1);
                                                  },
                                                ),
                                              ],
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
                        )),

                    const SizedBox(height: 6),
                    // Promo code card
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: TapOnColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: TapOnColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.confirmation_number_outlined,
                                      size: 18, color: TapOnColors.goldDeep),
                                  SizedBox(width: 7),
                                  Text(
                                    'VIP Promo Code',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: () => showVouchersSheet(
                                  context,
                                  onApply: (c) => _applyCode(state, c),
                                ),
                                child: const Text(
                                  'View offers ›',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: TapOnColors.goldDeep,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (state.appliedPromo != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 9),
                              decoration: BoxDecoration(
                                color: TapOnColors.emeraldLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.check_circle_rounded,
                                      size: 17, color: TapOnColors.emerald),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${state.appliedPromo!.code} applied (−${state.formatPrice(state.selectedCartDiscount)})',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: TapOnColors.emerald,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => state.clearPromoCode(),
                                    child: const Icon(Icons.close_rounded,
                                        size: 17, color: TapOnColors.emerald),
                                  ),
                                ],
                              ),
                            )
                          else
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _promoController,
                                    textCapitalization:
                                        TextCapitalization.characters,
                                    decoration: InputDecoration(
                                      hintText: 'Try TAPON10 or VIP20',
                                      hintStyle: const TextStyle(
                                          fontSize: 12.5,
                                          color: TapOnColors.inkMuted),
                                      isDense: true,
                                      filled: true,
                                      fillColor: TapOnColors.surfaceAlt,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 14, vertical: 11),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(24),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () => _applyCode(state),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 18, vertical: 11),
                                  ),
                                  child: const Text('Apply'),
                                ),
                              ],
                            ),
                          if (_promoError != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              _promoError!,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: TapOnColors.crimson,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),
                    // Price breakdown
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: TapOnColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: TapOnColors.border),
                      ),
                      child: Column(
                        children: [
                          _summaryLine(
                              'Subtotal ($selectedCount items)',
                              state.formatPrice(subtotal)),
                          if (state.selectedCartDiscount > 0) ...[
                            const SizedBox(height: 8),
                            _summaryLine(
                              'VIP Discount',
                              '-${state.formatPrice(state.selectedCartDiscount)}',
                              valueColor: TapOnColors.emerald,
                            ),
                          ],
                          const SizedBox(height: 8),
                          _summaryLine(
                            'Insured Shipping',
                            state.selectedCartShipping == 0
                                ? 'FREE'
                                : state.formatPrice(state.selectedCartShipping),
                            valueColor: state.selectedCartShipping == 0
                                ? TapOnColors.emerald
                                : TapOnColors.ink,
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Divider(),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Estimated Total',
                                style: TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w800),
                              ),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    state.formatPrice(state.selectedCartTotal),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: TapOnColors.obsidian,
                                    ),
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

                // Sticky bottom checkout dock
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
                      border:
                          const Border(top: BorderSide(color: TapOnColors.border)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 18,
                          offset: const Offset(0, -6),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      top: false,
                      child: Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Total',
                                style: TextStyle(
                                    fontSize: 11, color: TapOnColors.inkMuted),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  state.formatPrice(state.selectedCartTotal),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: TapOnColors.obsidian,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: selectedCount == 0
                                  ? null
                                  : () {
                                      Navigator.of(context).push(
                                        TapOnRoute(
                                          page: const CheckoutScreen(),
                                          slideFromBottom: true,
                                        ),
                                      );
                                    },
                              style: ElevatedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 15),
                              ),
                              child: Text('Checkout ($selectedCount)'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 15, color: TapOnColors.obsidian),
        ),
      );

  Widget _summaryLine(String label, String value, {Color? valueColor}) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 13, color: TapOnColors.inkSecondary)),
          Text(value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: valueColor ?? TapOnColors.ink,
              )),
        ],
      );
}
