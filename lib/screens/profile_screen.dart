import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/nav_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/user_avatar.dart';
import 'edit_profile_screen.dart';
import 'favorites_screen.dart';
import 'my_orders_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    if (user == null) return const SizedBox.shrink();

    void push(Widget w) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpace.pageMargin, 24, AppSpace.pageMargin, 24),
          children: [
            Text('Brew Café',
                style: AppText.labelMd.copyWith(color: AppColors.onSurfaceVariant)),
            Text('Profile', style: AppText.headlineLg),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceLowest,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: Column(children: [
                Row(children: [
                  UserAvatar(user: user, radius: 32, editable: true),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(user.name, style: AppText.headlineMd),
                      Text(user.email,
                          style: AppText.bodyMd.copyWith(color: AppColors.onSurfaceVariant)),
                    ]),
                  ),
                ]),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => push(const EditProfileScreen()),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.xl)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text('Edit Profile',
                        style: AppText.labelLg.copyWith(color: AppColors.primary)),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 16),
            _Tile(Icons.receipt_long_outlined, 'My Orders', 'Order history & active pickups',
                () => push(const MyOrdersScreen())),
            _Tile(Icons.location_on_outlined, 'Delivery Address',
                (user.address ?? '').isEmpty ? 'Add your address' : user.address!,
                () => push(const EditProfileScreen())),
            _Tile(
                Icons.favorite_border,
                'Favorite Products',
                user.favorites.isEmpty ? 'No favorites yet' : user.favorites.join(', '),
                () => push(const FavoritesScreen())),
            _Tile(Icons.settings_outlined, 'Settings', null,
                () => showMessage(context, 'Settings are coming soon')),
            _Tile(Icons.help_outline, 'Help & Support', null,
                () => showMessage(context, 'Support is coming soon')),
            _Tile(Icons.logout, 'Log Out', null, () async {
              context.read<CartProvider>().clearLocal();
              context.read<NavController>().go(0);
              await context.read<AuthProvider>().logout();
            }, danger: true),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool danger;
  const _Tile(this.icon, this.title, this.subtitle, this.onTap, {this.danger = false});

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.error : AppColors.onSurface;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceLowest,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Row(children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: danger ? AppColors.errorContainer : AppColors.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: danger ? AppColors.error : AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: AppText.titleMd.copyWith(color: color)),
                if (subtitle != null)
                  Text(subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodySm.copyWith(color: AppColors.onSurfaceVariant)),
              ]),
            ),
            if (!danger) const Icon(Icons.chevron_right, color: AppColors.onSurfaceVariant),
          ]),
        ),
      ),
    );
  }
}