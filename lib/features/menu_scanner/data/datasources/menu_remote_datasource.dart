import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/menu_model.dart';

abstract class MenuRemoteDataSource {
  Future<MenuModel> scanMenu(Uint8List imageBytes);
}

/// OCR via Google Cloud Vision API — works on web and mobile.
class MenuRemoteDataSourceImpl implements MenuRemoteDataSource {
  final Dio _dio;
  final _uuid = const Uuid();

  MenuRemoteDataSourceImpl(this._dio);

  static const _jsonContentType = {'Content-Type': 'application/json'};

  @override
  Future<MenuModel> scanMenu(Uint8List imageBytes) async {
    final base64Image = base64Encode(imageBytes);

    final response = await _dio.post(
      '${ApiConstants.googleVisionBaseUrl}/images:annotate',
      queryParameters: {'key': ApiConstants.googleVisionApiKey},
      data: jsonEncode({
        'requests': [
          {
            'image': {'content': base64Image},
            'features': [
              {'type': 'TEXT_DETECTION', 'maxResults': 1}
            ],
          }
        ]
      }),
      options: Options(headers: _jsonContentType),
    );

    final responses = response.data['responses'] as List<dynamic>;
    if (responses.isEmpty) throw Exception('Empty response from Vision API');

    final firstResponse = responses.first as Map<String, dynamic>;
    if (firstResponse.containsKey('error')) {
      final msg =
          (firstResponse['error'] as Map)['message'] ?? 'Vision API error';
      throw Exception(msg.toString());
    }

    final annotations = firstResponse['textAnnotations'] as List<dynamic>?;
    if (annotations == null || annotations.isEmpty) {
      throw Exception(
          'No text detected in the image. Try a clearer photo of the menu.');
    }

    final fullText =
        (annotations.first as Map<String, dynamic>)['description'] as String;
    return _parseMenuFromText(fullText);
  }

  MenuModel _parseMenuFromText(String text) {
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    String restaurantName = 'Scanned Menu';
    if (lines.isNotEmpty && lines.first.length > 2) {
      restaurantName = lines.first;
    }

    final items = <MenuItemModel>[];
    final seenNames = <String>{};

    int i = 0;
    while (i < lines.length) {
      final line = _normalizeLine(lines[i]);
      if (line.length < 3) {
        i++;
        continue;
      }
      if (i == 0 && line == restaurantName) {
        i++;
        continue;
      }
      if (_isSectionHeader(line)) {
        i++;
        continue;
      }

      final parsed = _parseItemLine(line);
      if (parsed == null) {
        i++;
        continue;
      }

      final descriptionLines = <String>[];
      int nextIndex = i + 1;
      while (nextIndex < lines.length) {
        final nextLine = _normalizeLine(lines[nextIndex]);
        if (nextLine.length < 3 || _isSectionHeader(nextLine)) {
          break;
        }
        if (_parseItemLine(nextLine) != null) {
          break;
        }
        if (_isLikelyDescription(nextLine)) {
          descriptionLines.add(nextLine);
          nextIndex++;
          continue;
        }
        break;
      }

      final normalizedName = parsed.name.toLowerCase();
      if (!seenNames.contains(normalizedName)) {
        seenNames.add(normalizedName);
        items.add(MenuItemModel(
          id: _uuid.v4(),
          name: parsed.name,
          description:
              descriptionLines.isEmpty ? null : descriptionLines.join(' '),
          price: parsed.price,
        ));
      }

      i = nextIndex == i + 1 ? i + 1 : nextIndex;
    }

    // Fallback: each non-trivial line becomes an item
    if (items.isEmpty) {
      for (final line in lines.skip(1).take(10)) {
        if (line.length >= 3) {
          items.add(MenuItemModel(id: _uuid.v4(), name: line));
        }
      }
    }

    return MenuModel(
      id: _uuid.v4(),
      restaurantName: restaurantName,
      items: items,
      scannedAt: DateTime.now(),
    );
  }

  String _normalizeLine(String line) {
    return line.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  bool _isSectionHeader(String line) {
    if (RegExp(r'^\d+(?:\.\d+)?$').hasMatch(line)) return true;
    if (_extractTrailingPrice(line) != null) return false;

    final cleaned = line.replaceAll(RegExp(r'[^A-Za-z&/\-\s]'), '').trim();
    if (cleaned.isEmpty) return true;

    final words = cleaned.split(RegExp(r'\s+'));
    final lettersOnly = cleaned.replaceAll(RegExp(r'[^A-Za-z]'), '');
    final uppercaseOnly = cleaned.replaceAll(RegExp(r'[^A-Z]'), '');
    final isMostlyUpper =
        lettersOnly.isNotEmpty && uppercaseOnly.length >= lettersOnly.length * 0.8;

    return isMostlyUpper && words.length <= 4;
  }

  bool _isLikelyDescription(String line) {
    final hasTrailingPrice = _extractTrailingPrice(line) != null;
    if (hasTrailingPrice) return false;

    final letters = line.replaceAll(RegExp(r'[^A-Za-z]'), '');
    final lowercase = line.replaceAll(RegExp(r'[^a-z]'), '');
    final hasSentencePunctuation = line.contains(',') || line.contains('&');
    final mostlyLower =
        letters.isNotEmpty && lowercase.length >= letters.length * 0.35;

    return hasSentencePunctuation || mostlyLower;
  }

  _ParsedMenuLine? _parseItemLine(String line) {
    final trailingPrice = _extractTrailingPrice(line);
    if (trailingPrice != null) {
      final name = line
          .substring(0, trailingPrice.$2)
          .trim()
          .replaceAll(RegExp(r'[.\s·\-]+$'), '');
      if (name.length < 2) return null;
      return _ParsedMenuLine(name: name, price: trailingPrice.$1);
    }

    final letters = line.replaceAll(RegExp(r'[^A-Za-z]'), '');
    final uppercase = line.replaceAll(RegExp(r'[^A-Z]'), '');
    final isMostlyUpper =
        letters.isNotEmpty && uppercase.length >= letters.length * 0.75;

    if (!isMostlyUpper) return null;
    if (_isSectionHeader(line)) return null;

    return _ParsedMenuLine(name: line, price: null);
  }

  (double, int)? _extractTrailingPrice(String line) {
    final dashMatch = RegExp(r'^(.*?)(?:\s[-–]\s)(\d{1,3}(?:\.\d{1,2})?)$')
        .firstMatch(line);
    if (dashMatch != null) {
      final price = double.tryParse(dashMatch.group(2)!);
      if (price != null) {
        return (price, dashMatch.start + dashMatch.group(1)!.length);
      }
    }

    final currencyMatch =
        RegExp(r'^(.*?)(?:\s|\$)(\d{1,3}(?:\.\d{1,2})?)$').firstMatch(line);
    if (currencyMatch != null) {
      final price = double.tryParse(currencyMatch.group(2)!);
      if (price != null && !line.contains('ml')) {
        return (price, currencyMatch.start + currencyMatch.group(1)!.length);
      }
    }

    return null;
  }
}

class _ParsedMenuLine {
  final String name;
  final double? price;

  const _ParsedMenuLine({required this.name, required this.price});
}
