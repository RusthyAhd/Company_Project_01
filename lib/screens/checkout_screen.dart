import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/responsive.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../models/models.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final List<CartItem>? directItems;

  const CheckoutScreen({super.key, this.directItems});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _selectedAddressIdx = 0;
  int _selectedDeliveryIdx = 0;
  int _selectedPaymentIdx = 0;
  bool _giftWrapped = true;
  bool _processing = false;

  static const _deliveries = [
    (
      name: 'Insured Standard Express',
      eta: '2–3 business days • Tamper-sealed',
      fee: 0.0,
      icon: Icons.local_shipping_outlined,
    ),
    (
      name: 'VIP White-Glove Courier',
      eta: 'Next-day priority signature delivery',
      fee: 29.0,
      icon: Icons.workspace_premium_rounded,
    ),
    (
      name: 'Boutique Vault Pickup',
      eta: 'Ready in 2 hours • Complimentary champagne',
      fee: 0.0,
      icon: Icons.storefront_rounded,
    ),
  ];

  static const _payments = [
    (label: 'Visa •••• 4829', sub: 'Expires 09/29', icon: Icons.credit_card_rounded),
    (label: 'Instant Digital Pay', sub: 'One-tap encrypted wallet', icon: Icons.phone_iphone_rounded),
    (label: 'Pay on Delivery', sub: 'Card or cash at doorstep', icon: Icons.payments_outlined),
  ];

  void _openAddAddressSheet(TapOnState state) {
    final nameCtrl = TextEditingController(text: state.memberName);
    final phoneCtrl = TextEditingController();
    final streetCtrl = TextEditingController();
    final cityCtrl = TextEditingController();
    final countryCtrl = TextEditingController(text: 'Sri Lanka');
    String label = 'Home';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('New Delivery Address', style: taponSerif(size: 22)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: ['Home', 'Studio', 'Office']
                      .map((l) => ChoiceChip(
                            label: Text(l),
                            selected: label == l,
                            selectedColor: TapOnColors.obsidian,
                            labelStyle: TextStyle(
                              color: label == l ? Colors.white : TapOnColors.ink,
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (_) => setModalState(() => label = l),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 12),
                _addrField(nameCtrl, 'Recipient full name'),
                _addrField(phoneCtrl, 'Phone number'),
                _addrField(streetCtrl, 'Street address & apartment'),
                _addrField(cityCtrl, 'City & postal code'),
                _addrField(countryCtrl, 'Country'),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (streetCtrl.text.trim().isEmpty) return;
                      await state.addAddress(ShippingAddress(
                        id: 'addr-${DateTime.now().millisecondsSinceEpoch}',
                        label: label,
                        fullName: nameCtrl.text.trim(),
                        phone: phoneCtrl.text.trim().isEmpty
                            ? '+1 415 555 0100'
                            : phoneCtrl.text.trim(),
                        street: streetCtrl.text.trim(),
                        city: cityCtrl.text.trim().isEmpty
                            ? 'Colombo 00700'
                            : cityCtrl.text.trim(),
                        country: countryCtrl.text.trim(),
                        isDefault: true,
                      ));
                      if (mounted) {
                        setState(() => _selectedAddressIdx = 0);
                      }
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Save Address'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _addrField(TextEditingController c, String hint) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: c,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: TapOnColors.surfaceAlt,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      );

  Future<void> _placeOrder(TapOnState state) async {
    if (_processing) return;
    HapticFeedback.heavyImpact();
    setState(() => _processing = true);
    await Future.delayed(const Duration(milliseconds: 900));
    final addr = state.addresses[_selectedAddressIdx.clamp(0, state.addresses.length - 1)];
    final delivery = _deliveries[_selectedDeliveryIdx];
    final payment = _payments[_selectedPaymentIdx];

    final order = await state.placeOrder(
      address: addr,
      deliveryMethod: delivery.name,
      deliveryFee: delivery.fee,
      paymentMethod: payment.label,
      giftWrapped: _giftWrapped,
      directItems: widget.directItems,
    );
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      TapOnRoute(page: OrderSuccessScreen(order: order), slideFromBottom: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TapOnState>();
    final items = widget.directItems ??
        state.cart.where((i) => i.selected).toList();
    final subtotal = items.fold<double>(0, (s, i) => s + i.lineTotal);
    final discount =
        widget.directItems != null ? 0.0 : state.selectedCartDiscount;
    final deliveryFee = _deliveries[_selectedDeliveryIdx].fee;
    final grandTotal = (subtotal - discount).clamp(0.0, double.infinity) + deliveryFee;

    return Scaffold(
      backgroundColor: TapOnColors.canvas,
      appBar: AppBar(
        backgroundColor: TapOnColors.surface,
        title: Text('Checkout', style: taponSerif(size: 22)),
      ),
      body: Stack(
        children: [
          TapOnResponsive.constrain(
            maxWidth: TapOnResponsive.maxFormWidth,
            child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 120),
            children: [
              // 1. Shipping Address
              _sectionCard(
                title: 'Delivery Address',
                trailing: TextButton(
                  onPressed: () => _openAddAddressSheet(state),
                  child: const Text(
                    '+ Add new',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: TapOnColors.goldDeep),
                  ),
                ),
                child: Column(
                  children: List.generate(state.addresses.length, (idx) {
                    final a = state.addresses[idx];
                    final active = idx == _selectedAddressIdx;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedAddressIdx = idx),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: active
                              ? TapOnColors.champagneMist
                              : TapOnColors.canvas,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: active
                                ? TapOnColors.obsidian
                                : TapOnColors.border,
                            width: active ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              active
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_off_rounded,
                              size: 20,
                              color: TapOnColors.obsidian,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(a.label,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13)),
                                      const SizedBox(width: 8),
                                      Text(a.fullName,
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: TapOnColors.inkSecondary)),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(a.summary,
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: TapOnColors.inkSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 12),

              // 2. Delivery Method
              _sectionCard(
                title: 'Delivery Tier',
                child: Column(
                  children: List.generate(_deliveries.length, (idx) {
                    final d = _deliveries[idx];
                    final active = idx == _selectedDeliveryIdx;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedDeliveryIdx = idx),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: active
                              ? TapOnColors.champagneMist
                              : TapOnColors.canvas,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: active
                                ? TapOnColors.obsidian
                                : TapOnColors.border,
                            width: active ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(d.icon, color: TapOnColors.obsidian, size: 22),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(d.name,
                                      style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700)),
                                  Text(d.eta,
                                      style: const TextStyle(
                                          fontSize: 11.2,
                                          color: TapOnColors.inkSecondary)),
                                ],
                              ),
                            ),
                            Text(
                              d.fee == 0 ? 'FREE' : state.formatPrice(d.fee),
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: d.fee == 0
                                    ? TapOnColors.emerald
                                    : TapOnColors.obsidian,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 12),

              // 3. Payment Method with sleek luxury card graphic
              _sectionCard(
                title: 'Payment Method',
                child: Column(
                  children: [
                    if (_selectedPaymentIdx == 0)
                      Container(
                        height: 124,
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: TapOnColors.obsidianGradient,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: TapOnColors.gold.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'TAPON BLACK RESERVE',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10,
                                    letterSpacing: 1.5,
                                    fontWeight: FontWeight.w700,
                                    color: TapOnColors.goldLight,
                                  ),
                                ),
                                const Icon(Icons.contactless_rounded,
                                    color: TapOnColors.goldLight, size: 22),
                              ],
                            ),
                            Text(
                              '••••   ••••   ••••   4829',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 18,
                                letterSpacing: 2,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  state.memberName.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 11,
                                    letterSpacing: 1.1,
                                    color: Colors.white.withValues(alpha: 0.78),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '09 / 29',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: Colors.white.withValues(alpha: 0.85),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ...List.generate(_payments.length, (idx) {
                      final pm = _payments[idx];
                      final active = idx == _selectedPaymentIdx;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedPaymentIdx = idx),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 11),
                          decoration: BoxDecoration(
                            color: active
                                ? TapOnColors.champagneMist
                                : TapOnColors.canvas,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: active
                                  ? TapOnColors.obsidian
                                  : TapOnColors.border,
                              width: active ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(pm.icon,
                                  color: TapOnColors.obsidian, size: 22),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(pm.label,
                                        style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700)),
                                    Text(pm.sub,
                                        style: const TextStyle(
                                            fontSize: 11,
                                            color: TapOnColors.inkMuted)),
                                  ],
                                ),
                              ),
                              Icon(
                                active
                                    ? Icons.check_circle_rounded
                                    : Icons.circle_outlined,
                                color: active
                                    ? TapOnColors.obsidian
                                    : TapOnColors.borderStrong,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 4. Complimentary Gift Packaging toggle
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: TapOnColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: TapOnColors.border),
                ),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _giftWrapped,
                  activeThumbColor: TapOnColors.obsidian,
                  activeTrackColor: TapOnColors.goldLight,
                  title: const Text(
                    'Signature Ribbon Gift Box',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Complimentary obsidian presentation box & gold card',
                    style: TextStyle(fontSize: 11.5),
                  ),
                  onChanged: (v) => setState(() => _giftWrapped = v),
                ),
              ),
              const SizedBox(height: 12),

              // 5. Order Summary
              _sectionCard(
                title: 'Order Summary (${items.length})',
                child: Column(
                  children: [
                    ...items.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.asset(
                                  item.product.primaryImage,
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.product.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700),
                                    ),
                                    Text(
                                      '${item.quantity}×  ${item.selectedSize} • ${item.selectedFinish}',
                                      style: const TextStyle(
                                          fontSize: 11,
                                          color: TapOnColors.inkMuted),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                state.formatPrice(item.lineTotal),
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        )),
                    const Divider(),
                    const SizedBox(height: 8),
                    _row('Subtotal', state.formatPrice(subtotal)),
                    if (discount > 0) ...[
                      const SizedBox(height: 5),
                      _row('VIP Savings', '-${state.formatPrice(discount)}',
                          color: TapOnColors.emerald),
                    ],
                    const SizedBox(height: 5),
                    _row(
                      'Shipping',
                      deliveryFee == 0 ? 'FREE' : state.formatPrice(deliveryFee),
                      color: deliveryFee == 0 ? TapOnColors.emerald : null,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Due',
                          style: TextStyle(
                              fontSize: 15.5, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          state.formatPrice(grandTotal),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: TapOnColors.obsidian,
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

          // Sticky Place Order button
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
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _processing ? null : () => _placeOrder(state),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: TapOnColors.obsidian,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _processing
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: TapOnColors.goldLight,
                          ),
                        )
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.lock_outline_rounded,
                                  size: 17, color: TapOnColors.goldLight),
                              const SizedBox(width: 8),
                              Text(
                                'Place Order  •  ${state.formatPrice(grandTotal)}',
                                style: const TextStyle(fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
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
              Text(title,
                  style: const TextStyle(
                      fontSize: 14.5, fontWeight: FontWeight.w800)),
              ?trailing,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _row(String k, String v, {Color? color}) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k,
              style: const TextStyle(
                  fontSize: 12.8, color: TapOnColors.inkSecondary)),
          Text(v,
              style: TextStyle(
                fontSize: 12.8,
                fontWeight: FontWeight.w700,
                color: color ?? TapOnColors.ink,
              )),
        ],
      );
}
