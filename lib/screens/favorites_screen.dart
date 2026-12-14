import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/menu_item.dart';
import '../services/cafe_api.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/product_cards.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<MenuItem>? _items;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await context.read<CafeApi>().favorites();
      if (mounted) setState(() => _items = r);
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_error != null) {
      body = ErrorRetry(message: _error!, onRetry: () {
        setState(() => _error = null);
        _load();
      });
    } else if (_items == null) {
      body = const Center(child: CircularProgressIndicator(color: AppColors.primary));
    } else if (_items!.isEmpty) {
      body = Center(
          child: Text('No favorites yet. Tap the heart on a product.',
              style: AppText.bodyMd.copyWith(color: AppColors.onSurfaceVariant)));
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: _items!.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) => PopularCard(item: _items![i]),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Favorite Products'), centerTitle: true),
      body: body,
    );
  }
}
