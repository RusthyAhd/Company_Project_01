import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/theme.dart';
import '../data/catalog.dart';
import '../models/models.dart';

void showCurrencyPickerSheet(BuildContext context) {
  final state = context.read<TapOnState>();
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: TapOnColors.borderStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Display Currency', style: taponSerif(size: 22)),
            const SizedBox(height: 4),
            const Text(
              'Prices update instantly across the entire TapOn store.',
              style: TextStyle(fontSize: 12.2, color: TapOnColors.inkSecondary),
            ),
            const SizedBox(height: 10),
            ...TapOnCatalog.currencies.map((c) {
              final active = state.currency.code == c.code;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: active
                        ? TapOnColors.obsidian
                        : TapOnColors.surfaceAlt,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Text(
                          c.symbol.trim(),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: active
                                ? TapOnColors.goldLight
                                : TapOnColors.obsidian,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                title: Text(c.label,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: Text(
                  c.code == 'LKR'
                      ? 'LKR • Default Sri Lanka pricing'
                      : c.code,
                ),
                trailing: active
                    ? const Icon(Icons.check_circle_rounded,
                        color: TapOnColors.emerald)
                    : null,
                onTap: () {
                  state.setCurrency(c.code);
                  Navigator.pop(ctx);
                },
              );
            }),
          ],
        ),
      ),
    ),
  );
}

void showAuthenticitySheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => Padding(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: TapOnColors.borderStrong,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: TapOnColors.emeraldLight,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified_user_rounded,
                    color: TapOnColors.emerald, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TapOn Authenticity Promise',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: TapOnColors.emerald,
                        ),
                      ),
                      Text(
                        'Multi-point verification before every dispatch',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: TapOnColors.emerald.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _guaranteeRow(
            Icons.biotech_rounded,
            'Master Specialist Inspection',
            'Every timepiece movement, fragrance batch code, and leather stitch is inspected and sealed.',
          ),
          _guaranteeRow(
            Icons.price_check_rounded,
            'Price Match Guarantee',
            'Find an identical sealed item for less from an authorized boutique? We refund the difference.',
          ),
          _guaranteeRow(
            Icons.local_shipping_rounded,
            '100% Insured Global Courier',
            'Signature-required parcels fully covered from our vault to your door.',
          ),
          _guaranteeRow(
            Icons.replay_rounded,
            '30-Day Hassle-Free Returns',
            'Unworn sealed pieces qualify for complimentary courier pickup and instant refund.',
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Got It'),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _guaranteeRow(IconData icon, String title, String desc) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: TapOnColors.champagneMist,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: TapOnColors.goldDeep),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(desc,
                  style: const TextStyle(
                      fontSize: 12,
                      color: TapOnColors.inkSecondary,
                      height: 1.38)),
            ],
          ),
        ),
      ],
    ),
  );
}

void showVisualSearchSheet(
  BuildContext context, {
  required ValueChanged<String> onCategoryMatched,
}) {
  showModalBottomSheet(
    context: context,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: TapOnColors.borderStrong,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              gradient: TapOnColors.obsidianGradient,
              shape: BoxShape.circle,
              border: Border.all(color: TapOnColors.gold, width: 2),
            ),
            child: const Icon(Icons.camera_enhance_rounded,
                color: TapOnColors.goldLight, size: 32),
          ),
          const SizedBox(height: 14),
          Text('TapOn Lens', style: taponSerif(size: 22)),
          const SizedBox(height: 6),
          const Text(
            'Snap a watch, fragrance bottle, or handbag to instantly find matching verified pieces.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: TapOnColors.inkSecondary),
          ),
          const SizedBox(height: 18),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Try a sample visual scan:',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _sampleLensCard(ctx, 'Chronograph',
                  'assets/images/watch_chronograph.jpg', onCategoryMatched),
              const SizedBox(width: 10),
              _sampleLensCard(ctx, 'Perfume',
                  'assets/images/perfume_oud.jpg', onCategoryMatched),
              const SizedBox(width: 10),
              _sampleLensCard(ctx, 'Leather Bag',
                  'assets/images/bag_leather.jpg', onCategoryMatched),
            ],
          ),
        ],
      ),
    ),
  );
}

Widget _sampleLensCard(
  BuildContext ctx,
  String label,
  String img,
  ValueChanged<String> onTap,
) {
  return Expanded(
    child: GestureDetector(
      onTap: () {
        Navigator.pop(ctx);
        onTap(label);
      },
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: AspectRatio(
              aspectRatio: 1,
              child: Image.asset(img, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 5),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
        ],
      ),
    ),
  );
}

void showConciergeSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: TapOnColors.borderStrong,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('TapOn Private Concierge', style: taponSerif(size: 22)),
          const SizedBox(height: 4),
          const Text(
            '24/7 styling, sourcing, and order care for VIP members.',
            style: TextStyle(fontSize: 13, color: TapOnColors.inkSecondary),
          ),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: _circleIcon(Icons.chat_bubble_rounded),
            title: const Text('Live Specialist Chat',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            subtitle: const Text('Avg reply under 2 minutes'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Connected to Concierge Specialist Maya.'),
                ),
              );
            },
          ),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: _circleIcon(Icons.email_outlined),
            title: const Text('concierge@tapon.vip',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            subtitle: const Text('Sourcing & private vault requests'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Email copied: concierge@tapon.vip')),
              );
            },
          ),
        ],
      ),
    ),
  );
}

Widget _circleIcon(IconData icon) => Container(
      width: 42,
      height: 42,
      decoration: const BoxDecoration(
        color: TapOnColors.champagneMist,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: TapOnColors.goldDeep, size: 20),
    );

void showVouchersSheet(BuildContext context, {ValueChanged<String>? onApply}) {
  final state = context.read<TapOnState>();
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: TapOnColors.borderStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Member Vouchers', style: taponSerif(size: 22)),
            const SizedBox(height: 14),
            ...TapOnCatalog.promoCodes.map((PromoCode p) {
              final dynamicDesc = p.flatDiscount > 0
                  ? '${state.formatPrice(p.flatDiscount)} instant savings above ${state.formatPrice(p.minSpend)}'
                  : '${(p.discountPercent * 100).round()}% off orders above ${state.formatPrice(p.minSpend)}';
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: TapOnColors.champagneMist,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: TapOnColors.gold.withValues(alpha: 0.45)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.code,
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: TapOnColors.obsidian,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(p.title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 12.5)),
                          Text(dynamicDesc,
                              style: const TextStyle(
                                  fontSize: 11.5,
                                  color: TapOnColors.inkSecondary)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        if (onApply != null) {
                          onApply(p.code);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Code ${p.code} ready — apply in your bag.'),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 9),
                        minimumSize: Size.zero,
                      ),
                      child: Text(onApply != null ? 'Apply' : 'Copy'),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    ),
  );
}
