import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/menu_item.dart';
import '../providers/cart_provider.dart';
import '../providers/menu_provider.dart';
import '../screens/product_detail_screen.dart';
import '../theme/app_theme.dart';
import 'common.dart';

Future<void> quickAdd(BuildContext context, MenuItem item) async {
  try {
    await context.read<CartProvider>().add(item.id);
    if (context.mounted) showMessage(context, '${item.name} added to your order');
  } catch (e) {
    if (context.mounted) showMessage(context, errorText(e));
  }
}

Future<void> openDetail(BuildContext context, MenuItem item) async {
  final menu = context.read<MenuProvider>();
  await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProductDetailScreen(itemId: item.id, initial: item)));
  // Refresh the list when coming back so images/prices/favorites are never stale.
  menu.load();
}

/// "Popular today" horizontal card.
class PopularCard extends StatelessWidget {
  final MenuItem item;
  const PopularCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openDetail(context, item),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceLowest,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Row(children: [
          CafeImage(url: item.imageUrl, width: 80, height: 80),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                    child: Text(item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.titleMd)),
                RatingBadge(rating: item.rating),
              ]),
              const SizedBox(height: 4),
              Text(item.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodySm.copyWith(color: AppColors.onSurfaceVariant)),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(money(item.price), style: AppText.titleMd),
                AddPill(onTap: item.available ? () => quickAdd(context, item) : null),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// "Freshly crafted" 2-column grid card.
class GridCard extends StatelessWidget {
  final MenuItem item;
  const GridCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openDetail(context, item),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surfaceLowest,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          LayoutBuilder(
              builder: (_, c) => CafeImage(
                  url: item.imageUrl,
                  width: c.maxWidth,
                  height: 120,
                  radius: AppRadius.md)),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
                child: Text(item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.titleMd)),
          ]),
          Row(children: [RatingBadge(rating: item.rating)]),
          const SizedBox(height: 2),
          Text(item.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.bodySm.copyWith(color: AppColors.onSurfaceVariant)),
          const Spacer(),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(money(item.price), style: AppText.titleMd),
            AddPill(onTap: item.available ? () => quickAdd(context, item) : null),
          ]),
        ]),
      ),
    );
  }
}

class AddPill extends StatelessWidget {
  final VoidCallback? onTap;
  const AddPill({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: onTap == null ? AppColors.surfaceHigh : AppColors.primary,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.add, size: 16, color: onTap == null ? AppColors.outline : AppColors.onPrimary),
            const SizedBox(width: 2),
            Text(onTap == null ? 'Sold out' : 'Add',
                style: AppText.labelMd.copyWith(
                    color: onTap == null ? AppColors.outline : AppColors.onPrimary)),
          ]),
        ),
      ),
    );
  }
}
