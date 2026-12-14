import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/menu_item.dart';
import '../providers/cart_provider.dart';
import '../providers/menu_provider.dart';
import '../services/cafe_api.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class ProductDetailScreen extends StatefulWidget {
  final int itemId;
  final MenuItem? initial;
  const ProductDetailScreen({super.key, required this.itemId, this.initial});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  MenuItem? _item;
  String? _error;
  SizeOption? _size;
  String? _milk;
  int _qty = 1;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) _apply(widget.initial!);
    _fetch();
  }

  void _apply(MenuItem item) {
    _item = item;
    if (_size == null && item.sizes.isNotEmpty) {
      // Same default the API uses: the middle size.
      _size = item.sizes.length > 1 ? item.sizes[1] : item.sizes.first;
    }
    if (_milk == null && item.milkOptions.isNotEmpty) _milk = item.milkOptions.first;
  }

  Future<void> _fetch() async {
    try {
      final fresh = await context.read<CafeApi>().menuItem(widget.itemId);
      if (mounted) setState(() => _apply(fresh));
    } catch (e) {
      if (mounted && _item == null) setState(() => _error = errorText(e));
    }
  }

  double get _unit => _size?.price ?? _item!.price;

  Future<void> _toggleFav() async {
    try {
      final fav = await context.read<MenuProvider>().toggleFavorite(_item!.id);
      if (mounted) setState(() => _item = _item!.copyWith(isFavorite: fav));
    } catch (e) {
      if (mounted) showMessage(context, errorText(e));
    }
  }

  Future<void> _add() async {
    setState(() => _busy = true);
    try {
      await context.read<CartProvider>().add(_item!.id,
          size: _size?.name, milk: _milk, quantity: _qty);
      if (!mounted) return;
      Navigator.of(context).pop();
      showMessage(context, '${_item!.name} added to your order');
      return;
    } catch (e) {
      if (mounted) showMessage(context, errorText(e));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final item = _item;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
            icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).pop()),
        title: const Text('Product Detail'),
        centerTitle: true,
        actions: [
          if (item != null)
            IconButton(
              onPressed: _toggleFav,
              icon: Icon(item.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: item.isFavorite ? AppColors.error : AppColors.onSurface),
            ),
        ],
      ),
      body: item == null
          ? (_error != null
              ? ErrorRetry(message: _error!, onRetry: () {
                  setState(() => _error = null);
                  _fetch();
                })
              : const Center(child: CircularProgressIndicator(color: AppColors.primary)))
          : Column(children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpace.pageMargin, 8, AppSpace.pageMargin, 24),
                  children: [
                    LayoutBuilder(
                        builder: (_, c) => CafeImage(
                            url: item.imageUrl,
                            width: c.maxWidth,
                            height: 260,
                            radius: AppRadius.xl)),
                    const SizedBox(height: 16),
                    RatingBadge(rating: item.rating, count: item.ratingCount),
                    const SizedBox(height: 4),
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: Text(item.name, style: AppText.headlineLg)),
                      Text(money(_unit), style: AppText.headlineMd),
                    ]),
                    const SizedBox(height: 8),
                    Text(item.description,
                        style: AppText.bodyLg.copyWith(color: AppColors.onSurfaceVariant)),
                    if (item.sizes.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Text('Size', style: AppText.titleLg),
                      const SizedBox(height: 12),
                      Row(children: [
                        for (final s in item.sizes) ...[
                          Expanded(child: _sizeButton(s)),
                          if (s != item.sizes.last) const SizedBox(width: 8),
                        ],
                      ]),
                    ],
                    if (item.milkOptions.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Text('Milk', style: AppText.titleLg),
                      const SizedBox(height: 12),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        for (final m in item.milkOptions) _milkChip(m),
                      ]),
                    ],
                  ],
                ),
              ),
              // Bottom bar: quantity + add to order
              Container(
                padding: const EdgeInsets.fromLTRB(
                    AppSpace.pageMargin, 12, AppSpace.pageMargin, 12),
                decoration: const BoxDecoration(
                  color: AppColors.surfaceLowest,
                  border: Border(top: BorderSide(color: AppColors.outlineVariant)),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(children: [
                    QuantityStepper(
                      value: _qty,
                      onMinus: _qty > 1 ? () => setState(() => _qty--) : null,
                      onPlus: _qty < 50 ? () => setState(() => _qty++) : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PrimaryButton(
                        label: item.available
                            ? 'Add to Order · ${money(_unit * _qty)}'
                            : 'Currently unavailable',
                        loading: _busy,
                        onPressed: item.available ? _add : null,
                      ),
                    ),
                  ]),
                ),
              ),
            ]),
    );
  }

  Widget _sizeButton(SizeOption s) {
    final selected = _size?.name == s.name;
    return InkWell(
      onTap: () => setState(() => _size = s),
      borderRadius: BorderRadius.circular(AppRadius.base),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surfaceLowest,
          borderRadius: BorderRadius.circular(AppRadius.base),
          border: Border.all(color: selected ? AppColors.primary : AppColors.outlineVariant),
        ),
        child: Column(children: [
          Text(s.name,
              style: AppText.labelLg
                  .copyWith(color: selected ? AppColors.onPrimary : AppColors.onSurface)),
          const SizedBox(height: 2),
          Text(money(s.price),
              style: AppText.bodySm.copyWith(
                  color: selected ? AppColors.onPrimaryContainer : AppColors.onSurfaceVariant)),
        ]),
      ),
    );
  }

  Widget _milkChip(String m) {
    final selected = _milk == m;
    return InkWell(
      onTap: () => setState(() => _milk = m),
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.secondaryContainer : AppColors.surfaceLowest,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: selected ? AppColors.primary : AppColors.outlineVariant),
        ),
        child: Text(m, style: AppText.labelLg),
      ),
    );
  }
}
