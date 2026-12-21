import 'package:flutter/material.dart';

class NutrientMeta {
  final String key;
  final String label;
  final String shortLabel;
  final String unit;
  final String emoji;
  final List<Color> gradient;
  final String foodTip;
  final double Function(Micronutrients m) valueOf;

  const NutrientMeta({
    required this.key,
    required this.label,
    required this.shortLabel,
    required this.unit,
    required this.emoji,
    required this.gradient,
    required this.foodTip,
    required this.valueOf,
  });
}

class SupplementPreset {
  final String label;
  final String emoji;
  final Micronutrients nutrients;

  const SupplementPreset({
    required this.label,
    required this.emoji,
    required this.nutrients,
  });
}

/// Daily essential vitamins, minerals, and fiber (per-serving or daily total).
class Micronutrients {
  final double vitaminA;   // mcg RAE
  final double vitaminC;   // mg
  final double vitaminD;   // mcg
  final double vitaminE;   // mg
  final double vitaminB12; // mcg
  final double folate;     // mcg DFE
  final double iron;       // mg
  final double calcium;    // mg
  final double potassium;  // mg
  final double fiber;      // g

  const Micronutrients({
    this.vitaminA = 0.0,
    this.vitaminC = 0.0,
    this.vitaminD = 0.0,
    this.vitaminE = 0.0,
    this.vitaminB12 = 0.0,
    this.folate = 0.0,
    this.iron = 0.0,
    this.calcium = 0.0,
    this.potassium = 0.0,
    this.fiber = 0.0,
  });

  bool get isEmpty =>
      vitaminA == 0 &&
      vitaminC == 0 &&
      vitaminD == 0 &&
      vitaminE == 0 &&
      vitaminB12 == 0 &&
      folate == 0 &&
      iron == 0 &&
      calcium == 0 &&
      potassium == 0 &&
      fiber == 0;

  Micronutrients scale(double factor) {
    if (factor == 1.0) return this;
    return Micronutrients(
      vitaminA: vitaminA * factor,
      vitaminC: vitaminC * factor,
      vitaminD: vitaminD * factor,
      vitaminE: vitaminE * factor,
      vitaminB12: vitaminB12 * factor,
      folate: folate * factor,
      iron: iron * factor,
      calcium: calcium * factor,
      potassium: potassium * factor,
      fiber: fiber * factor,
    );
  }

  Micronutrients operator +(Micronutrients other) {
    return Micronutrients(
      vitaminA: vitaminA + other.vitaminA,
      vitaminC: vitaminC + other.vitaminC,
      vitaminD: vitaminD + other.vitaminD,
      vitaminE: vitaminE + other.vitaminE,
      vitaminB12: vitaminB12 + other.vitaminB12,
      folate: folate + other.folate,
      iron: iron + other.iron,
      calcium: calcium + other.calcium,
      potassium: potassium + other.potassium,
      fiber: fiber + other.fiber,
    );
  }

  /// Average attainment across all 10 nutrients, each capped at 100%.
  double overallScore(Micronutrients targets) {
    double sum = 0.0;
    for (final meta in metadata) {
      final target = meta.valueOf(targets);
      if (target <= 0) continue;
      sum += (meta.valueOf(this) / target).clamp(0.0, 1.0);
    }
    return metadata.isEmpty ? 0.0 : sum / metadata.length;
  }

  static double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim()) ?? 0.0;
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'vitaminA': vitaminA,
      'vitaminC': vitaminC,
      'vitaminD': vitaminD,
      'vitaminE': vitaminE,
      'vitaminB12': vitaminB12,
      'folate': folate,
      'iron': iron,
      'calcium': calcium,
      'potassium': potassium,
      'fiber': fiber,
    };
  }

  factory Micronutrients.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const Micronutrients();
    return Micronutrients(
      vitaminA: _parseDouble(json['vitaminA']),
      vitaminC: _parseDouble(json['vitaminC']),
      vitaminD: _parseDouble(json['vitaminD']),
      vitaminE: _parseDouble(json['vitaminE']),
      vitaminB12: _parseDouble(json['vitaminB12']),
      folate: _parseDouble(json['folate']),
      iron: _parseDouble(json['iron']),
      calcium: _parseDouble(json['calcium']),
      potassium: _parseDouble(json['potassium']),
      fiber: _parseDouble(json['fiber']),
    );
  }

  /// Evidence-based daily RDA/AI targets tailored by biological sex.
  static Micronutrients dailyTargetsFor(String gender) {
    final isFemale = gender.toLowerCase() == 'female';
    return Micronutrients(
      vitaminA: isFemale ? 700.0 : 900.0,
      vitaminC: isFemale ? 75.0 : 90.0,
      vitaminD: 15.0,
      vitaminE: 15.0,
      vitaminB12: 2.4,
      folate: 400.0,
      iron: isFemale ? 18.0 : 8.0,
      calcium: 1000.0,
      potassium: isFemale ? 2600.0 : 3400.0,
      fiber: isFemale ? 25.0 : 38.0,
    );
  }

  static String formatValue(double value, String unit) {
    if (value >= 100) return '${value.round()}';
    if (value < 10) return value.toStringAsFixed(1);
    return value.round().toString();
  }

  static final List<NutrientMeta> metadata = [
    NutrientMeta(
      key: 'vitaminC',
      label: 'Vitamin C',
      shortLabel: 'Vit C',
      unit: 'mg',
      emoji: '🍊',
      gradient: const [Color(0xFFF97316), Color(0xFFFB923C)],
      foodTip: 'Try bell pepper, oranges, or strawberries.',
      valueOf: (m) => m.vitaminC,
    ),
    NutrientMeta(
      key: 'vitaminD',
      label: 'Vitamin D',
      shortLabel: 'Vit D',
      unit: 'mcg',
      emoji: '☀️',
      gradient: const [Color(0xFFF59E0B), Color(0xFFFDE047)],
      foodTip: 'Try salmon, whole eggs, or a D3 supplement.',
      valueOf: (m) => m.vitaminD,
    ),
    NutrientMeta(
      key: 'iron',
      label: 'Iron',
      shortLabel: 'Iron',
      unit: 'mg',
      emoji: '🩸',
      gradient: const [Color(0xFFEF4444), Color(0xFFF87171)],
      foodTip: 'Try lean beef, lentils, or spinach.',
      valueOf: (m) => m.iron,
    ),
    NutrientMeta(
      key: 'fiber',
      label: 'Fiber',
      shortLabel: 'Fiber',
      unit: 'g',
      emoji: '🌾',
      gradient: const [Color(0xFF10B981), Color(0xFF34D399)],
      foodTip: 'Try oats, beans, berries, or broccoli.',
      valueOf: (m) => m.fiber,
    ),
    NutrientMeta(
      key: 'vitaminA',
      label: 'Vitamin A',
      shortLabel: 'Vit A',
      unit: 'mcg',
      emoji: '🥕',
      gradient: const [Color(0xFFEA580C), Color(0xFFFDBA74)],
      foodTip: 'Try sweet potato, carrots, or spinach.',
      valueOf: (m) => m.vitaminA,
    ),
    NutrientMeta(
      key: 'vitaminE',
      label: 'Vitamin E',
      shortLabel: 'Vit E',
      unit: 'mg',
      emoji: '🥜',
      gradient: const [Color(0xFFCA8A04), Color(0xFFFACC15)],
      foodTip: 'Try almonds, avocado, or olive oil.',
      valueOf: (m) => m.vitaminE,
    ),
    NutrientMeta(
      key: 'vitaminB12',
      label: 'Vitamin B12',
      shortLabel: 'B12',
      unit: 'mcg',
      emoji: '⚡',
      gradient: const [Color(0xFF8B5CF6), Color(0xFFC084FC)],
      foodTip: 'Try tuna, salmon, beef, or dairy.',
      valueOf: (m) => m.vitaminB12,
    ),
    NutrientMeta(
      key: 'folate',
      label: 'Folate (B9)',
      shortLabel: 'Folate',
      unit: 'mcg',
      emoji: '🥬',
      gradient: const [Color(0xFF22C55E), Color(0xFF86EFAC)],
      foodTip: 'Try spinach, lentils, or black beans.',
      valueOf: (m) => m.folate,
    ),
    NutrientMeta(
      key: 'calcium',
      label: 'Calcium',
      shortLabel: 'Calcium',
      unit: 'mg',
      emoji: '🥛',
      gradient: const [Color(0xFF38BDF8), Color(0xFF7DD3FC)],
      foodTip: 'Try Greek yogurt, cheese, milk, or tofu.',
      valueOf: (m) => m.calcium,
    ),
    NutrientMeta(
      key: 'potassium',
      label: 'Potassium',
      shortLabel: 'Potass.',
      unit: 'mg',
      emoji: '🍌',
      gradient: const [Color(0xFF3B82F6), Color(0xFF60A5FA)],
      foodTip: 'Try banana, potato, avocado, or salmon.',
      valueOf: (m) => m.potassium,
    ),
  ];

  static const List<SupplementPreset> supplementPresets = [
    SupplementPreset(
      label: 'Multivitamin',
      emoji: '💊',
      nutrients: Micronutrients(
        vitaminA: 700,
        vitaminC: 90,
        vitaminD: 15,
        vitaminE: 15,
        vitaminB12: 2.4,
        folate: 400,
        iron: 8,
        calcium: 200,
      ),
    ),
    SupplementPreset(
      label: 'Vit D3',
      emoji: '☀️',
      nutrients: Micronutrients(vitaminD: 25),
    ),
    SupplementPreset(
      label: 'Vit C 500mg',
      emoji: '🍊',
      nutrients: Micronutrients(vitaminC: 500),
    ),
    SupplementPreset(
      label: 'Vit B12',
      emoji: '⚡',
      nutrients: Micronutrients(vitaminB12: 2.4),
    ),
    SupplementPreset(
      label: 'Iron',
      emoji: '🩸',
      nutrients: Micronutrients(iron: 18),
    ),
    SupplementPreset(
      label: 'Calcium',
      emoji: '🥛',
      nutrients: Micronutrients(calcium: 500),
    ),
    SupplementPreset(
      label: 'Fiber 10g',
      emoji: '🌾',
      nutrients: Micronutrients(fiber: 10),
    ),
  ];
}
