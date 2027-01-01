import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/responsive.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../data/catalog.dart';
import 'cart_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  static const _stages = [
    'Confirmed',
    'Verified',
    'Packed',
    'In Transit',
    'Delivered',
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TapOnState>();
    final orders = state.orders;

    return Scaffold(
      backgroundColor: TapOnColors.canvas,
      appBar: AppBar(
        backgroundColor: TapOnColors.surface,
        title: Text('My Orders (${orders.length})', style: taponSerif(size: 22)),
      ),
      body: orders.isEmpty
          ? const Center(child: Text('No orders yet.'))
          : TapOnResponsive.constrain(
              maxWidth: TapOnResponsive.maxFormWidth,
              child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 32),
              itemCount: orders.length,
              itemBuilder: (_, idx) {
                final o = orders[idx];
                final firstItem = o.items.isNotEmpty ? o.items.first : null;
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: TapOnColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: TapOnColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '#${o.id}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: TapOnColors.obsidian,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            DateFormat('MMM d, yyyy').format(o.placedAt),
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: TapOnColors.inkMuted,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: TapOnColors.emeraldLight,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              o.status,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: TapOnColors.emerald,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (firstItem != null)
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                firstItem['image'] as String,
                                width: 62,
                                height: 62,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    firstItem['title'] as String,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    firstItem['variant'] as String,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: TapOnColors.inkMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${o.totalUnits} item(s)  •  ${state.formatPrice(o.total)}',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: TapOnColors.goldDeep,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 16),
                      // Horizontal order tracking timeline
                      Row(
                        children: List.generate(_stages.length, (sIdx) {
                          final done = sIdx <= o.stageIndex;
                          final isLast = sIdx == _stages.length - 1;
                          return Expanded(
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        height: 2,
                                        color: sIdx == 0
                                            ? Colors.transparent
                                            : (done
                                                ? TapOnColors.emerald
                                                : TapOnColors.border),
                                      ),
                                    ),
                                    Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: done
                                            ? TapOnColors.emerald
                                            : TapOnColors.surface,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: done
                                              ? TapOnColors.emerald
                                              : TapOnColors.borderStrong,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Container(
                                        height: 2,
                                        color: isLast
                                            ? Colors.transparent
                                            : (sIdx < o.stageIndex
                                                ? TapOnColors.emerald
                                                : TapOnColors.border),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  _stages[sIdx],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 9.2,
                                    fontWeight: done
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: done
                                        ? TapOnColors.obsidian
                                        : TapOnColors.inkMuted,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${o.deliveryMethod} • ${o.paymentMethod}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.2,
                                color: TapOnColors.inkSecondary,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              if (firstItem != null) {
                                final prod = TapOnCatalog.findById(
                                    firstItem['productId'] as String);
                                if (prod != null) {
                                  await state.addToCart(prod);
                                  if (!context.mounted) return;
                                  Navigator.of(context).push(
                                    TapOnRoute(page: const CartScreen()),
                                  );
                                }
                              }
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              minimumSize: Size.zero,
                            ),
                            child: const Text(
                              'Reorder',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: TapOnColors.obsidian,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            ),
    );
  }
}
