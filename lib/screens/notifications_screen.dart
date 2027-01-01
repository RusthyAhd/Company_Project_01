import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../data/catalog.dart';
import 'product_detail_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _filter = 'All';

  IconData _iconFor(String cat) {
    switch (cat) {
      case 'Orders':
        return Icons.local_shipping_outlined;
      case 'Drops':
        return Icons.bolt_rounded;
      default:
        return Icons.card_giftcard_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TapOnState>();
    final items = state.notifications
        .where((n) => _filter == 'All' || n.category == _filter)
        .toList();

    return Scaffold(
      backgroundColor: TapOnColors.canvas,
      appBar: AppBar(
        backgroundColor: TapOnColors.surface,
        title: Text('Alerts', style: taponSerif(size: 22)),
        actions: [
          if (state.unreadNotificationCount > 0)
            TextButton(
              onPressed: () => state.markAllNotificationsRead(),
              child: const Text(
                'Mark read',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: TapOnColors.goldDeep,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: TapOnColors.surface,
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: Row(
              children: ['All', 'Drops', 'Orders', 'Offers'].map((f) {
                final active = _filter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f),
                    selected: active,
                    selectedColor: TapOnColors.obsidian,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: active ? Colors.white : TapOnColors.ink,
                    ),
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('No alerts in this category.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: items.length,
                    itemBuilder: (_, idx) {
                      final n = items[idx];
                      return Dismissible(
                        key: ValueKey(n.id),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => state.dismissNotification(n.id),
                        background: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.only(right: 20),
                          alignment: Alignment.centerRight,
                          decoration: BoxDecoration(
                            color: TapOnColors.crimson,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.delete_outline_rounded,
                              color: Colors.white),
                        ),
                        child: GestureDetector(
                          onTap: () {
                            if (n.productId != null) {
                              final p = TapOnCatalog.findById(n.productId!);
                              if (p != null) {
                                Navigator.of(context).push(
                                  TapOnRoute(
                                    page: ProductDetailScreen(
                                      product: p,
                                      heroTag: 'notif_${n.id}',
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: n.unread
                                  ? TapOnColors.champagneMist
                                  : TapOnColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: n.unread
                                    ? TapOnColors.gold.withValues(alpha: 0.45)
                                    : TapOnColors.border,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: const BoxDecoration(
                                    color: TapOnColors.obsidian,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _iconFor(n.category),
                                    color: TapOnColors.goldLight,
                                    size: 19,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              n.title,
                                              style: const TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            n.timeLabel,
                                            style: const TextStyle(
                                              fontSize: 10.5,
                                              color: TapOnColors.inkMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        n.body,
                                        style: const TextStyle(
                                          fontSize: 12.2,
                                          color: TapOnColors.inkSecondary,
                                          height: 1.4,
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
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
