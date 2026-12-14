import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/menu_provider.dart';
import '../providers/nav_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/product_cards.dart';

String _greeting() {
  final h = DateTime.now().hour;
  if (h < 12) return 'Good morning';
  if (h < 18) return 'Good afternoon';
  return 'Good evening';
}

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final menu = context.watch<MenuProvider>();
    final name = context.watch<AuthProvider>().user?.firstName ?? '';
    final cartCount = context.watch<CartProvider>().count;
    final tabs = ['All', ...menu.categories.map((c) => c.name)];

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: menu.load,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpace.pageMargin, 24, AppSpace.pageMargin, 16),
                  child: Row(children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                          color: AppColors.primary, shape: BoxShape.circle),
                      child: const Icon(Icons.coffee, color: AppColors.onPrimary, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Brew Café',
                            style: AppText.labelMd.copyWith(color: AppColors.onSurfaceVariant)),
                        Text('${_greeting()}, $name',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.headlineMd),
                      ]),
                    ),
                    InkWell(
                      onTap: () => context.read<NavController>().go(1),
                      customBorder: const CircleBorder(),
                      child: Badge(
                        isLabelVisible: cartCount > 0,
                        label: Text('$cartCount'),
                        backgroundColor: AppColors.primary,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceLowest,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.outlineVariant),
                          ),
                          child: const Icon(Icons.shopping_bag_outlined),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
              // Search
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.pageMargin),
                  child: TextField(
                    onChanged: menu.search,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search coffee, tea, pastries...',
                      prefixIcon: const Icon(Icons.search, color: AppColors.onSurfaceVariant),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        borderSide: const BorderSide(color: AppColors.outlineVariant),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        borderSide: const BorderSide(color: AppColors.outlineVariant),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                      ),
                    ),
                  ),
                ),
              ),
              // Category tabs
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 56,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.pageMargin, vertical: 10),
                    itemCount: tabs.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final selected = tabs[i] == menu.selectedCategory;
                      return InkWell(
                        onTap: () => menu.selectCategory(tabs[i]),
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected ? AppColors.primary : AppColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(AppRadius.xl),
                          ),
                          child: Text(tabs[i],
                              style: AppText.labelLg.copyWith(
                                  color: selected
                                      ? AppColors.onPrimary
                                      : AppColors.onSurfaceVariant)),
                        ),
                      );
                    },
                  ),
                ),
              ),
              ..._content(context, menu),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, MenuProvider menu) {
    if (menu.loading && menu.items.isEmpty) {
      return [
        const SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
        ),
      ];
    }
    if (menu.error != null && menu.items.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: ErrorRetry(message: menu.error!, onRetry: menu.load),
        ),
      ];
    }
    if (menu.items.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
              child: Text('Nothing matches your search.',
                  style: AppText.bodyMd.copyWith(color: AppColors.onSurfaceVariant))),
        ),
      ];
    }

    final popular = menu.popular;
    final others = menu.others;
    const pad = EdgeInsets.symmetric(horizontal: AppSpace.pageMargin);

    return [
      if (popular.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.pageMargin, 12, AppSpace.pageMargin, 12),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text('Popular today', style: AppText.titleLg),
                  Text('Barista picks',
                      style: AppText.labelMd.copyWith(color: AppColors.onSurfaceVariant)),
                ]),
          ),
        ),
        SliverPadding(
          padding: pad,
          sliver: SliverList.separated(
            itemCount: popular.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => PopularCard(item: popular[i]),
          ),
        ),
      ],
      if (others.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.pageMargin, 24, AppSpace.pageMargin, 12),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text('Freshly crafted', style: AppText.titleLg),
                  Text('${others.length} items',
                      style: AppText.labelMd.copyWith(color: AppColors.onSurfaceVariant)),
                ]),
          ),
        ),
        SliverPadding(
          padding: pad,
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 270,
            ),
            itemCount: others.length,
            itemBuilder: (_, i) => GridCard(item: others[i]),
          ),
        ),
      ],
    ];
  }
}
