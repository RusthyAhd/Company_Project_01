import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/theme.dart';
import '../widgets/product_card.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TapOnState>();
    final items = state.wishlistProducts;

    return Scaffold(
      backgroundColor: TapOnColors.canvas,
      appBar: AppBar(
        backgroundColor: TapOnColors.surface,
        title: Text('Saved Vault (${items.length})', style: taponSerif(size: 22)),
      ),
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        color: TapOnColors.champagneMist,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.favorite_border_rounded,
                          size: 36, color: TapOnColors.goldDeep),
                    ),
                    const SizedBox(height: 16),
                    Text('Your vault is empty', style: taponSerif(size: 24)),
                    const SizedBox(height: 6),
                    const Text(
                      'Tap the heart icon on any watch, fragrance, or leather piece to track price drops here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: TapOnColors.inkSecondary),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => state.setTab(0),
                      child: const Text('Discover Pieces'),
                    ),
                  ],
                ),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 112),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.59,
              ),
              itemCount: items.length,
              itemBuilder: (_, idx) => ProductCard(
                product: items[idx],
                heroPrefix: 'wish',
              ).animate().fadeIn(
                    delay: Duration(milliseconds: idx * 50),
                    duration: 280.ms,
                  ),
            ),
    );
  }
}
