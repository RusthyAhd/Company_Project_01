import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../data/catalog.dart';
import '../widgets/common_sheets.dart';
import '../widgets/tapon_logo.dart';
import 'cart_screen.dart';
import 'notifications_screen.dart';
import 'onboarding_screen.dart';
import 'orders_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showCurrencyPicker(BuildContext context, TapOnState state) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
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
            const SizedBox(height: 10),
            ...TapOnCatalog.currencies.map((c) {
              final active = state.currency.code == c.code;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: active
                        ? TapOnColors.obsidian
                        : TapOnColors.surfaceAlt,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      c.symbol.trim(),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: active
                            ? TapOnColors.goldLight
                            : TapOnColors.obsidian,
                      ),
                    ),
                  ),
                ),
                title: Text(c.label,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: Text(c.code),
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
    );
  }

  void _editProfileDialog(BuildContext context, TapOnState state) {
    final nameCtrl = TextEditingController(text: state.memberName);
    final emailCtrl = TextEditingController(text: state.memberEmail);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Member Profile', style: taponSerif(size: 22)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: 'Email Address'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              state.updateProfile(name: nameCtrl.text, email: emailCtrl.text);
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TapOnState>();

    return Scaffold(
      backgroundColor: TapOnColors.canvas,
      appBar: AppBar(
        backgroundColor: TapOnColors.surface,
        title: Text('Member Atelier', style: taponSerif(size: 24)),
        actions: [
          IconButton(
            tooltip: 'Edit profile',
            onPressed: () => _editProfileDialog(context, state),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 118),
        children: [
          // Shimmering Obsidian TapOn Black VIP Membership Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: TapOnColors.obsidianGradient,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: TapOnColors.gold.withValues(alpha: 0.45),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const TapOnCrest(size: 42, darkSurface: true),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.memberName,
                            style: taponSerif(size: 21, color: Colors.white),
                          ),
                          Text(
                            state.memberEmail,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.white.withValues(alpha: 0.65),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: TapOnColors.goldGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        state.memberTier.toUpperCase(),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: TapOnColors.obsidian,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PRIVILEGE POINTS',
                          style: TextStyle(
                            fontSize: 9.5,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.w700,
                            color: TapOnColors.goldLight.withValues(alpha: 0.85),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${state.loyaltyPoints} pts',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Next Reward: 6,000 pts',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (state.loyaltyPoints / 6000).clamp(0.0, 1.0),
                    minHeight: 5,
                    backgroundColor: Colors.white.withValues(alpha: 0.14),
                    valueColor: const AlwaysStoppedAnimation(TapOnColors.goldLight),
                  ),
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(duration: 400.ms)
              .shimmer(delay: 600.ms, duration: 1800.ms, color: Colors.white12),

          const SizedBox(height: 14),
          // Quick Stats Row
          Row(
            children: [
              _statTile(
                context,
                '${state.orders.length}',
                'Orders',
                Icons.inventory_2_outlined,
                () => Navigator.of(context).push(
                  TapOnRoute(page: const OrdersScreen()),
                ),
              ),
              const SizedBox(width: 10),
              _statTile(
                context,
                '${state.wishlistCount}',
                'Saved',
                Icons.favorite_border_rounded,
                () => state.setTab(3),
              ),
              const SizedBox(width: 10),
              _statTile(
                context,
                '${state.cartItemCount}',
                'In Bag',
                Icons.shopping_bag_outlined,
                () => Navigator.of(context).push(
                  TapOnRoute(page: const CartScreen()),
                ),
              ),
              const SizedBox(width: 10),
              _statTile(
                context,
                '3',
                'Vouchers',
                Icons.confirmation_number_outlined,
                () => showVouchersSheet(context),
              ),
            ],
          ),

          const SizedBox(height: 16),
          _menuGroup('Your Boutique', [
            _menuTile(
              Icons.local_shipping_outlined,
              'Orders & Live Tracking',
              'View courier milestones & reorder',
              () => Navigator.of(context).push(
                TapOnRoute(page: const OrdersScreen()),
              ),
            ),
            _menuTile(
              Icons.notifications_none_rounded,
              'Concierge Alerts',
              '${state.unreadNotificationCount} unread notifications',
              () => Navigator.of(context).push(
                TapOnRoute(page: const NotificationsScreen()),
              ),
            ),
            _menuTile(
              Icons.confirmation_number_outlined,
              'Member Vouchers',
              'TAPON10, VIP20, GOLD50',
              () => showVouchersSheet(context),
            ),
            _menuTile(
              Icons.verified_user_outlined,
              'Authenticity Guarantee',
              'How we verify every single piece',
              () => showAuthenticitySheet(context),
            ),
          ]),

          const SizedBox(height: 14),
          _menuGroup('Preferences & Care', [
            _menuTile(
              Icons.currency_exchange_rounded,
              'Currency',
              '${state.currency.label} (${state.currency.code})',
              () => _showCurrencyPicker(context, state),
            ),
            _menuTile(
              Icons.support_agent_rounded,
              'Private Concierge 24/7',
              'Sourcing & bespoke styling',
              () => showConciergeSheet(context),
            ),
            _menuTile(
              Icons.auto_awesome_outlined,
              'Replay Editorial Tour',
              'View TapOn welcome showcase',
              () => Navigator.of(context).push(
                TapOnFadeRoute(page: const OnboardingScreen()),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _statTile(
    BuildContext context,
    String value,
    String label,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: TapOnColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: TapOnColors.border),
          ),
          child: Column(
            children: [
              Icon(icon, size: 19, color: TapOnColors.goldDeep),
              const SizedBox(height: 5),
              Text(
                value,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: TapOnColors.inkMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuGroup(String heading, List<Widget> tiles) {
    return Container(
      decoration: BoxDecoration(
        color: TapOnColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: TapOnColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Text(
              heading.toUpperCase(),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: TapOnColors.inkMuted,
                letterSpacing: 1.2,
              ),
            ),
          ),
          ...List.generate(tiles.length, (i) => Column(
                children: [
                  tiles[i],
                  if (i < tiles.length - 1)
                    const Divider(indent: 58, height: 1),
                ],
              )),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _menuTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: TapOnColors.champagneMist,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, size: 19, color: TapOnColors.goldDeep),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11.5, color: TapOnColors.inkSecondary),
      ),
      trailing: const Icon(Icons.chevron_right_rounded,
          color: TapOnColors.inkMuted, size: 20),
    );
  }
}
