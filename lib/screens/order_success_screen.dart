import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../models/models.dart';
import 'orders_screen.dart';

class OrderSuccessScreen extends StatelessWidget {
  final OrderRecord order;

  const OrderSuccessScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TapOnState>();

    return Scaffold(
      backgroundColor: TapOnColors.obsidian,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 108,
                height: 108,
                decoration: BoxDecoration(
                  gradient: TapOnColors.goldGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: TapOnColors.gold.withValues(alpha: 0.45),
                      blurRadius: 36,
                      spreadRadius: 6,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 56,
                  color: TapOnColors.obsidian,
                ),
              )
                  .animate()
                  .scale(
                    begin: const Offset(0.2, 0.2),
                    end: const Offset(1.0, 1.0),
                    duration: 650.ms,
                    curve: Curves.easeOutBack,
                  )
                  .shimmer(delay: 500.ms, duration: 1200.ms),
              const SizedBox(height: 26),
              Text(
                'Order Confirmed',
                style: taponSerif(size: 32, color: Colors.white),
              ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.2, end: 0),
              const SizedBox(height: 10),
              Text(
                'Thank you for choosing TapOn. Our specialist team is authenticating and preparing your parcel.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.5,
                  color: Colors.white.withValues(alpha: 0.72),
                ),
              ).animate().fadeIn(delay: 380.ms),
              const SizedBox(height: 26),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: TapOnColors.obsidianSoft,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: TapOnColors.gold.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  children: [
                    _darkRow('Order ID', '#${order.id}',
                        valueColor: TapOnColors.goldLight),
                    const Divider(color: Color(0xFF2B2E38), height: 22),
                    _darkRow('Items', '${order.totalUnits} luxury piece(s)'),
                    const SizedBox(height: 8),
                    _darkRow('Delivery', order.deliveryMethod),
                    const SizedBox(height: 8),
                    _darkRow('Total Paid', state.formatPrice(order.total)),
                    const SizedBox(height: 8),
                    _darkRow(
                      'Rewards Earned',
                      '+${(order.total * 0.5).round()} pts',
                      valueColor: const Color(0xFF6EE7B7),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 480.ms).slideY(begin: 0.12, end: 0),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).pushReplacement(
                      TapOnRoute(page: const OrdersScreen()),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      gradient: TapOnColors.goldGradient,
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: Center(
                      child: Text(
                        'Track Order',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: TapOnColors.obsidian,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  state.setTab(0);
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
                child: const Text(
                  'Continue Exploring',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _darkRow(String k, String v, {Color? valueColor}) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            k,
            style: TextStyle(
              fontSize: 12.5,
              color: Colors.white.withValues(alpha: 0.6),
            ),
          ),
          Flexible(
            child: Text(
              v,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: valueColor ?? Colors.white,
              ),
            ),
          ),
        ],
      );
}
