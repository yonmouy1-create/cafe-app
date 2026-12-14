import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/menu_item.dart';
import '../services/api_client.dart';
import '../services/cafe_api.dart';

class MenuProvider extends ChangeNotifier {
  final CafeApi api;
  MenuProvider(this.api);

  List<MenuCategory> categories = [];
  List<MenuItem> items = [];
  String selectedCategory = 'All';
  String query = '';
  bool loading = false;
  String? error;
  Timer? _debounce;

  List<MenuItem> get popular => items.where((i) => i.isPopular).toList();
  List<MenuItem> get others => items.where((i) => !i.isPopular).toList();

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      if (categories.isEmpty) categories = await api.categories();
      items = await api.menuItems(category: selectedCategory, search: query);
    } on ApiException catch (e) {
      error = e.message;
    }
    loading = false;
    notifyListeners();
  }

  void selectCategory(String name) {
    if (name == selectedCategory) return;
    selectedCategory = name;
    load();
  }

  void search(String text) {
    query = text;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), load);
  }

  /// Heart button. Returns the new state and keeps the list in sync.
  Future<bool> toggleFavorite(int id) async {
    final fav = await api.toggleFavorite(id);
    items = items.map((i) => i.id == id ? i.copyWith(isFavorite: fav) : i).toList();
    notifyListeners();
    return fav;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
