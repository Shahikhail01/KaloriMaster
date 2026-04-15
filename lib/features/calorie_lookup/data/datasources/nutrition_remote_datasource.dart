import 'dart:convert';
import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/nutrition_info_model.dart';

abstract class NutritionRemoteDataSource {
  Future<NutritionInfoModel> getNutritionInfo(String foodName);
  Future<List<NutritionInfoModel>> getNutritionBatch(List<String> foodNames);
}

/// Uses MiniMax LLM chat completions to estimate nutrition info for food items.
/// The LLM is prompted to return structured JSON that maps directly to
/// [NutritionInfoModel.fromJson].
class NutritionRemoteDataSourceImpl implements NutritionRemoteDataSource {
  final Dio _dio;
  static const int _batchChunkSize = 5;

  NutritionRemoteDataSourceImpl(this._dio);

  static const _systemPromptSingle = '''
You are a comprehensive nutrition database assistant. When given a food item, respond with ONLY a valid JSON object — no markdown, no explanation, no code fences.
Use exactly this schema (all numeric values are per standard serving):
{
  "foodName":"string",
  "calories":number,
  "protein":number,
  "carbs":number,
  "fat":number,
  "fiber":number,
  "sugar":number,
  "sodium":number,
  "saturatedFat":number,
  "cholesterol":number,
  "servingUnit":"string",
  "servingWeight":number,
  "allergens":["string"],
  "cookingMethod":"string",
  "tags":["string"]
}
Include all fields if possible. For "allergens", use: "nuts", "dairy", "gluten", "eggs", "soy", "shellfish", "peanuts" (or empty if none apply).
For "cookingMethod", use: "grilled", "fried", "steamed", "baked", "boiled", "raw" (or infer from description if possible).
For "tags", include 2-4 descriptive tags like "High Protein", "Low Carb", "Heart Healthy", "Plant Based", "High Fiber", "Keto Friendly", "Low Sodium".
''';

  static const _systemPromptBatch = '''
You are a comprehensive nutrition database assistant. When given a list of food items, respond with ONLY a valid JSON object — no markdown, no explanation, no code fences.
The object must contain an "items" array where each element follows this schema (all numeric values are per standard serving):
{
  "foodName":"string",
  "calories":number,
  "protein":number,
  "carbs":number,
  "fat":number,
  "fiber":number,
  "sugar":number,
  "sodium":number,
  "saturatedFat":number,
  "cholesterol":number,
  "servingUnit":"string",
  "servingWeight":number,
  "allergens":["string"],
  "cookingMethod":"string",
  "tags":["string"]
}
The "items" array length must exactly match the input length and preserve the same order.
Copy each input item name exactly into "foodName". Do not rename, normalize, or translate item names.
Include all fields if possible. For "allergens", use: "nuts", "dairy", "gluten", "eggs", "soy", "shellfish", "peanuts" (or empty if none apply).
For "cookingMethod", use: "grilled", "fried", "steamed", "baked", "boiled", "raw" (or infer from description if possible).
For "tags", include 2-4 descriptive tags like "High Protein", "Low Carb", "Heart Healthy", "Plant Based", "High Fiber", "Keto Friendly", "Low Sodium".
Example output: {"items":[{...},{...}]}
''';

  static const _headers = {
    'Content-Type': 'application/json',
  };

  @override
  Future<NutritionInfoModel> getNutritionInfo(String foodName) async {
    return _getNutritionInfoDirect(foodName);
  }

  @override
  Future<List<NutritionInfoModel>> getNutritionBatch(
      List<String> foodNames) async {
    if (foodNames.isEmpty) return [];

    final results = <NutritionInfoModel>[];
    Object? lastError;

    for (var start = 0; start < foodNames.length; start += _batchChunkSize) {
      final end = (start + _batchChunkSize) > foodNames.length
          ? foodNames.length
          : start + _batchChunkSize;
      final chunk = foodNames.sublist(start, end);

      try {
        results.addAll(await _getNutritionBatchDirect(chunk));
      } catch (error) {
        lastError = error;
        for (final foodName in chunk) {
          try {
            results.add(await _getNutritionInfoDirect(foodName));
          } catch (singleError) {
            lastError = singleError;
          }
        }
      }
    }

    if (results.isNotEmpty) {
      return results;
    }

    throw lastError ?? Exception('MiniMax API returned no nutrition data.');
  }

  Future<NutritionInfoModel> _getNutritionInfoDirect(String foodName) async {
    final response = await _postChatCompletion(
      messages: [
        {'role': 'system', 'content': _systemPromptSingle},
        {'role': 'user', 'content': 'Nutrition info for: $foodName'},
      ],
      maxTokens: 300,
    );

    final json = _decodeJsonObject(_extractContent(response.data));
    if ((json['foodName'] as String?)?.isEmpty ?? true) {
      json['foodName'] = foodName;
    }
    return NutritionInfoModel.fromJson(json);
  }

  Future<List<NutritionInfoModel>> _getNutritionBatchDirect(
    List<String> foodNames,
  ) async {
    final response = await _postChatCompletion(
      messages: [
        {'role': 'system', 'content': _systemPromptBatch},
        {
          'role': 'user',
          'content':
              'Return nutrition for this exact JSON array of menu item names. Preserve order and copy each original string exactly into foodName: ${jsonEncode(foodNames)}'
        },
      ],
      maxTokens: 1024,
    );

    final json = _decodeJsonObject(_extractContent(response.data));
    final rawItems = _extractBatchItems(json);

    return rawItems.asMap().entries.map((entry) {
      final index = entry.key;
      final item = Map<String, dynamic>.from(entry.value as Map);
      item['foodName'] = foodNames[index];
      return NutritionInfoModel.fromJson(item);
    }).toList();
  }

  Future<Response<dynamic>> _postChatCompletion({
    required List<Map<String, String>> messages,
    required int maxTokens,
  }) {
    return _dio.post(
      '${ApiConstants.minimaxBaseUrl}/chat/completions',
      options: Options(
        headers: {
          ..._headers,
          'Authorization': 'Bearer ${ApiConstants.minimaxApiKey}',
        },
      ),
      data: jsonEncode({
        'model': ApiConstants.minimaxModel,
        'messages': messages,
        'response_format': {'type': 'json_object'},
        'temperature': 0.1,
        'max_tokens': maxTokens,
      }),
    );
  }

  dynamic _extractContent(dynamic responseData) {
    final choices = responseData['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) {
      throw Exception('MiniMax API returned no choices. Check your API key.');
    }

    final message = choices.first['message'];
    final content = message['content'];
    if (content == null) {
      throw Exception('MiniMax API returned empty content.');
    }

    if (content is List) {
      final text = content.map((part) {
        if (part is Map<String, dynamic>) {
          return (part['text'] ?? part['content'] ?? '').toString();
        }
        return part.toString();
      }).join();
      if (text.trim().isEmpty) {
        throw Exception('MiniMax API returned empty content.');
      }
      return text;
    }

    return content;
  }

  Map<String, dynamic> _decodeJsonObject(dynamic content) {
    if (content is Map<String, dynamic>) return content;

    final normalized = _normalizeJsonText(content.toString());

    final decoded = jsonDecode(normalized);
    if (decoded is Map<String, dynamic>) return decoded;
    throw Exception('MiniMax API returned invalid JSON object.');
  }

  String _normalizeJsonText(String raw) {
    var normalized = raw.trim();
    normalized = normalized.replaceAll(RegExp(r'<think>[\s\S]*?</think>'), '');
    normalized = normalized.replaceAll(
      RegExp(r'^```(?:json)?\s*|\s*```$'),
      '',
    );
    normalized = normalized.trim();

    final extractedObject = _extractFirstJsonBlock(normalized, '{', '}');
    if (extractedObject != null) {
      return extractedObject;
    }

    final extractedArray = _extractFirstJsonBlock(normalized, '[', ']');
    if (extractedArray != null) {
      return extractedArray;
    }

    return normalized;
  }

  String? _extractFirstJsonBlock(String text, String open, String close) {
    final start = text.indexOf(open);
    if (start == -1) return null;

    var depth = 0;
    var inString = false;
    var isEscaped = false;

    for (var index = start; index < text.length; index++) {
      final char = text[index];

      if (isEscaped) {
        isEscaped = false;
        continue;
      }

      if (char == '\\') {
        isEscaped = true;
        continue;
      }

      if (char == '"') {
        inString = !inString;
        continue;
      }

      if (inString) continue;

      if (char == open) {
        depth++;
      } else if (char == close) {
        depth--;
        if (depth == 0) {
          return text.substring(start, index + 1);
        }
      }
    }

    return null;
  }

  List<dynamic> _extractBatchItems(Map<String, dynamic> json) {
    final items = json['items'];
    if (items is List && items.isNotEmpty) return items;

    if (_looksLikeNutritionObject(json)) {
      return [json];
    }

    throw Exception('MiniMax API returned no nutrition items.');
  }

  bool _looksLikeNutritionObject(Map<String, dynamic> json) {
    return json.containsKey('calories') ||
        json.containsKey('protein') ||
        json.containsKey('carbs') ||
        json.containsKey('fat');
  }
}
