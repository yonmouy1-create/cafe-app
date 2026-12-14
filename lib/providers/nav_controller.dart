import 'package:flutter/foundation.dart';

/// Bottom navigation tab: 0 = Menu, 1 = Orders (cart), 2 = Profile.
class NavController extends ChangeNotifier {
  int index = 0;

  void go(int i) {
    if (i == index) return;
    index = i;
    notifyListeners();
  }
}
