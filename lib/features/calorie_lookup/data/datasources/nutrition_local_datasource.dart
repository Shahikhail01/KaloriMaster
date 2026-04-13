import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/nutrition_info_model.dart';

abstract class NutritionLocalDataSource {
  Future<NutritionInfoModel?> getCachedNutrition(String foodName);
  Future<void> cacheNutrition(NutritionInfoModel info);
}

class NutritionLocalDataSourceImpl implements NutritionLocalDataSource {
  static const String _key = 'cached_nutrition';
  final SharedPreferences _prefs;

  NutritionLocalDataSourceImpl(this._prefs);

  @override
  Future<NutritionInfoModel?> getCachedNutrition(String foodName) async {
    final jsonStr = _prefs.getString(_key);
    if (jsonStr == null) return null;
    final Map<String, dynamic> map =
        json.decode(jsonStr) as Map<String, dynamic>;
    final entry = map[foodName.toLowerCase()];
    if (entry == null) return null;
    return NutritionInfoModel.fromJson(entry as Map<String, dynamic>);
  }

  @override
  Future<void> cacheNutrition(NutritionInfoModel info) async {
    final jsonStr = _prefs.getString(_key);
    final Map<String, dynamic> map = jsonStr != null
        ? json.decode(jsonStr) as Map<String, dynamic>
        : {};
    map[info.foodName.toLowerCase()] = info.toJson();
    await _prefs.setString(_key, json.encode(map));
  }
}
