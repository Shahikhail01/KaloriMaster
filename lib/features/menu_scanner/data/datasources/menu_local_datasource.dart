import 'dart:convert';
import 'package:hive_ce/hive.dart';
import '../models/menu_model.dart';

abstract class MenuLocalDataSource {
  Future<List<MenuModel>> getCachedMenus();
  Future<void> cacheMenu(MenuModel menu);
  Future<MenuModel?> getMenuById(String id);
  Future<void> deleteMenu(String id);
}

class MenuLocalDataSourceImpl implements MenuLocalDataSource {
  static const String _boxName = 'menus_box';
  final HiveInterface _hive;

  MenuLocalDataSourceImpl(this._hive);

  Future<Box<String>> _getBox() async {
    return await _hive.openBox<String>(_boxName);
  }

  @override
  Future<List<MenuModel>> getCachedMenus() async {
    final box = await _getBox();
    final List<MenuModel> menus = box.values
        .map((jsonStr) => MenuModel.fromJson(json.decode(jsonStr) as Map<String, dynamic>))
        .toList();
    // Sort by scannedAt descending
    menus.sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
    return menus;
  }

  @override
  Future<void> cacheMenu(MenuModel menu) async {
    final box = await _getBox();
    await box.put(menu.id, json.encode(menu.toJson()));
  }

  @override
  Future<MenuModel?> getMenuById(String id) async {
    final box = await _getBox();
    final jsonStr = box.get(id);
    if (jsonStr == null) return null;
    return MenuModel.fromJson(json.decode(jsonStr) as Map<String, dynamic>);
  }

  @override
  Future<void> deleteMenu(String id) async {
    final box = await _getBox();
    await box.delete(id);
  }
}
