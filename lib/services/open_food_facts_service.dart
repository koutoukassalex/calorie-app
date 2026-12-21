import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/food_item.dart';
import '../models/micronutrients.dart';

class BarcodeLookupResult {
  final FoodItem? item;
  final String? error;

  const BarcodeLookupResult({this.item, this.error});

  bool get found => item != null;
}

/// Fetches packaged food nutrition & micronutrients by EAN/UPC barcode from Open Food Facts.
class OpenFoodFactsService {
  static double _numVal(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v.trim()) ?? 0.0;
    return 0.0;
  }

  static FoodItem? parseProductJson(
    String barcode,
    Map<String, dynamic> rootJson,
  ) {
    if (rootJson['status'] != 1 || rootJson['product'] == null) {
      return null;
    }
    final product = rootJson['product'] as Map<String, dynamic>;
    final nutriments =
        (product['nutriments'] as Map<String, dynamic>?) ?? const {};

    final rawName = (product['product_name'] as String? ?? '').trim();
    final brand = (product['brands'] as String? ?? '').split(',').first.trim();
    final displayName = rawName.isEmpty
        ? 'Scanned Item ($barcode)'
        : (brand.isNotEmpty && !rawName.toLowerCase().contains(brand.toLowerCase())
            ? '$brand $rawName'
            : rawName);

    double kcal = _numVal(nutriments['energy-kcal_100g']);
    if (kcal <= 0) {
      final kj = _numVal(nutriments['energy-kj_100g']);
      if (kj > 0) kcal = kj / 4.184;
    }
    final protein = _numVal(nutriments['proteins_100g']);
    final carbs = _numVal(nutriments['carbohydrates_100g']);
    final fat = _numVal(nutriments['fat_100g']);

    // Open Food Facts returns many micronutrients in g/100g; convert to mg or mcg.
    final fiber = _numVal(nutriments['fiber_100g']);
    final vitC = _numVal(nutriments['vitamin-c_100g']) * 1000.0;
    final vitD = _numVal(nutriments['vitamin-d_100g']) * 1000000.0;
    final vitA = _numVal(nutriments['vitamin-a_100g']) * 1000000.0;
    final vitE = _numVal(nutriments['vitamin-e_100g']) * 1000.0;
    final vitB12 = _numVal(nutriments['vitamin-b12_100g']) * 1000000.0;
    final iron = _numVal(nutriments['iron_100g']) * 1000.0;
    final calcium = _numVal(nutriments['calcium_100g']) * 1000.0;
    final potassium = _numVal(nutriments['potassium_100g']) * 1000.0;

    final servingSize = (product['serving_size'] as String? ?? '').trim();
    final servingLabel =
        servingSize.isNotEmpty ? '100g ($servingSize)' : '100g';

    return FoodItem(
      id: 'off_$barcode',
      name: displayName,
      cal: kcal,
      protein: protein,
      carbs: carbs,
      fat: fat,
      serving: servingLabel,
      category: 'scanned',
      emoji: '🏷️',
      micronutrients: Micronutrients(
        vitaminA: vitA,
        vitaminC: vitC,
        vitaminD: vitD,
        vitaminE: vitE,
        vitaminB12: vitB12,
        iron: iron,
        calcium: calcium,
        potassium: potassium,
        fiber: fiber,
      ),
    );
  }

  static Future<BarcodeLookupResult> lookupBarcode(String rawCode) async {
    final code = rawCode.replaceAll(RegExp(r'\s+'), '').trim();
    if (code.isEmpty) {
      return const BarcodeLookupResult(error: 'Please enter a valid barcode.');
    }

    try {
      final uri = Uri.parse(
        'https://world.openfoodfacts.org/api/v2/product/$code.json'
        '?fields=product_name,brands,serving_size,nutriments',
      );
      final response = await http.get(
        uri,
        headers: const {
          'User-Agent': 'CaLtrackAI-Mobile/1.0 (https://github.com/koutoukassalex/caltrack_mobile)',
        },
      ).timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) {
        return const BarcodeLookupResult(
          error: 'Could not reach Open Food Facts right now.',
        );
      }

      final jsonMap = jsonDecode(response.body) as Map<String, dynamic>;
      final item = parseProductJson(code, jsonMap);
      if (item == null) {
        return BarcodeLookupResult(
          error: 'Barcode $code was not found. You can add it via Manual Entry.',
        );
      }
      return BarcodeLookupResult(item: item);
    } catch (_) {
      return const BarcodeLookupResult(
        error: 'Network timeout looking up barcode. Check connection or enter manually.',
      );
    }
  }
}
