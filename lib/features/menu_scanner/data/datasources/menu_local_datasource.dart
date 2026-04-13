import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/menu_model.dart';

abstract class MenuLocalDataSource {
  Future<List<MenuModel>> getCachedMenus();
  Future<void> cacheMenu(MenuModel menu);
  Future<MenuModel?> getMenuById(String id);
  Future<void> deleteMenu(String id);
}

class MenuLocalDataSourceImpl implements MenuLocalDataSource {
  static const String _key = 'cached_menus';
  final SharedPreferences _prefs;

  MenuLocalDataSourceImpl(this._prefs);

  @override
  Future<List<MenuModel>> getCachedMenus() async {
    final jsonStr = _prefs.getString(_key);
    if (jsonStr == null) return [];
    final List<dynamic> jsonList = json.decode(jsonStr) as List<dynamic>;
    return jsonList
        .map((e) => MenuModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> cacheMenu(MenuModel menu) async {
    final menus = await getCachedMenus();
    menus.removeWhere((m) => m.id == menu.id);
    menus.insert(0, menu);
    await _prefs.setString(_key, json.encode(menus.map((m) => m.toJson()).toList()));
  }

  @override
  Future<MenuModel?> getMenuById(String id) async {
    final menus = await getCachedMenus();
    try {
      return menus.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> deleteMenu(String id) async {
    final menus = await getCachedMenus();
    menus.removeWhere((m) => m.id == id);
    await _prefs.setString(_key, json.encode(menus.map((m) => m.toJson()).toList()));
  }
}
