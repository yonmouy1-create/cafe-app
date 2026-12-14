import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/menu_provider.dart';
import '../providers/nav_controller.dart';
import '../theme/app_theme.dart';
import 'cart_screen.dart';
import 'menu_screen.dart';
import 'profile_screen.dart';

/// Bottom navigation: Menu · Orders (cart) · Profile.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MenuProvider>().load();
      context.read<CartProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavController>();
    final count = context.watch<CartProvider>().count;

    return Scaffold(
      body: IndexedStack(index: nav.index, children: const [
        MenuScreen(),
        CartScreen(),
        ProfileScreen(),
      ]),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceLowest,
          border: Border(top: BorderSide(color: AppColors.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 72,
            child: Row(children: [
              _NavItem(Icons.home_outlined, Icons.home, 'Menu', 0, nav),
              _NavItem(Icons.shopping_bag_outlined, Icons.shopping_bag, 'Orders', 1, nav,
                  badge: count),
              _NavItem(Icons.person_outline, Icons.person, 'Profile', 2, nav),
            ]),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int index;
  final NavController nav;
  final int badge;

  const _NavItem(this.icon, this.activeIcon, this.label, this.index, this.nav,
      {this.badge = 0});

  @override
  Widget build(BuildContext context) {
    final active = nav.index == index;
    final color = active ? AppColors.primary : AppColors.onSurfaceVariant;
    return Expanded(
      child: InkWell(
        onTap: () => nav.go(index),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
            decoration: BoxDecoration(
              color: active ? AppColors.secondaryContainer : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: Badge(
              isLabelVisible: badge > 0,
              label: Text('$badge'),
              backgroundColor: AppColors.primary,
              child: Icon(active ? activeIcon : icon, color: color),
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppText.labelMd.copyWith(color: color)),
        ]),
      ),
    );
  }
}
