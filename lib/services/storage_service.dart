import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/shopping_item.dart';

class StorageService {
  static const String _shoppingKey = 'shopping_items';
  static const String _lastViewedKey = 'last_viewed_product';

  Future<void> saveShoppingItems(List<ShoppingItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final text = jsonEncode(items.map((item) => item.toJson()).toList());
    await prefs.setString(_shoppingKey, text);
  }

  Future<List<ShoppingItem>?> loadShoppingItems() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_shoppingKey);
    if (text == null) return null;

    try {
      final List<dynamic> list = jsonDecode(text);
      return list
          .map((e) => ShoppingItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLastViewed(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastViewedKey, name);
  }

  Future<String?> getLastViewed() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastViewedKey);
  }
  static const String _notificationsKey = 'notifications_enabled';

  Future<void> saveNotificationsEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, value);
  }

  Future<bool> loadNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notificationsKey) ?? false;
  }
}
