import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../widgets/floating_nav_bar.dart';
import 'categories_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';
import 'wishlist_screen.dart';

/// Persistent app shell hosting 5 tabs behind the Reference 05 floating pill dock.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TapOnState>();
    const pages = [
      HomeScreen(),
      CategoriesScreen(),
      SearchScreen(),
      WishlistScreen(),
      ProfileScreen(),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(
          index: state.currentTab,
          children: pages,
        ),
        bottomNavigationBar: FloatingNavBar(
          currentIndex: state.currentTab,
          wishlistBadge: state.wishlistCount,
          onTap: (idx) => state.setTab(idx),
        ),
      ),
    );
  }
}
