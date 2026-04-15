import 'dart:convert';
import 'package:hive_ce/hive.dart';
import '../models/nutrition_info_model.dart';

abstract class NutritionLocalDataSource {
  Future<NutritionInfoModel?> getCachedNutrition(String foodName);
  Future<void> cacheNutrition(NutritionInfoModel info);
}

class NutritionLocalDataSourceImpl implements NutritionLocalDataSource {
  static const String _boxName = 'nutrition_box';
  final HiveInterface _hive;

  NutritionLocalDataSourceImpl(this._hive);

  Future<Box<String>> _getBox() async {
    return await _hive.openBox<String>(_boxName);
  }

  @override
  Future<NutritionInfoModel?> getCachedNutrition(String foodName) async {
    final box = await _getBox();
    final jsonStr = box.get(foodName.toLowerCase());
    if (jsonStr == null) return null;
    return NutritionInfoModel.fromJson(json.decode(jsonStr) as Map<String, dynamic>);
  }

  @override
  Future<void> cacheNutrition(NutritionInfoModel info) async {
    final box = await _getBox();
    await box.put(info.foodName.toLowerCase(), json.encode(info.toJson()));
  }
}
