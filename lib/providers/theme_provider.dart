import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  bool isDark = false;

  ThemeProvider() {
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    isDark = p.getBool('isDark') ?? false;
    notifyListeners();
  }

  Future<void> toggle() async {
    isDark = !isDark;
    final p = await SharedPreferences.getInstance();
    await p.setBool('isDark', isDark);
    notifyListeners();
  }
}
