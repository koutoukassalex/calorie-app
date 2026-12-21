import '../models/food_item.dart';
import '../models/micronutrients.dart';

/// Approximate USDA-aligned vitamin, mineral, and fiber profiles per 100g/100ml
/// for every built-in food item in [FoodDatabase].
class MicronutrientData {
  static const Map<String, Micronutrients> byFoodId = {
    // ===================== PROTEINS =====================
    'chk_breast': Micronutrients(vitaminA: 6, vitaminE: 0.3, vitaminB12: 0.3, folate: 4, iron: 1.0, calcium: 15, potassium: 256),
    'chk_thigh': Micronutrients(vitaminA: 16, vitaminE: 0.3, vitaminB12: 0.4, folate: 6, iron: 1.3, calcium: 12, potassium: 222),
    'beef_lean': Micronutrients(vitaminE: 0.2, vitaminB12: 2.6, folate: 9, iron: 2.7, calcium: 18, potassium: 318),
    'beef_steak': Micronutrients(vitaminE: 0.2, vitaminB12: 2.1, folate: 8, iron: 2.4, calcium: 12, potassium: 315),
    'salmon': Micronutrients(vitaminA: 12, vitaminD: 13.1, vitaminE: 1.1, vitaminB12: 3.2, folate: 26, iron: 0.8, calcium: 15, potassium: 384),
    'tuna': Micronutrients(vitaminA: 17, vitaminD: 1.7, vitaminE: 0.9, vitaminB12: 2.5, folate: 4, iron: 1.3, calcium: 11, potassium: 237),
    'shrimp': Micronutrients(vitaminA: 54, vitaminD: 0.1, vitaminE: 1.3, vitaminB12: 1.1, folate: 3, iron: 0.5, calcium: 70, potassium: 259),
    'tilapia': Micronutrients(vitaminD: 3.1, vitaminE: 0.8, vitaminB12: 1.9, folate: 6, iron: 0.7, calcium: 14, potassium: 380),
    'cod': Micronutrients(vitaminA: 14, vitaminD: 1.1, vitaminE: 0.8, vitaminB12: 0.9, folate: 8, iron: 0.5, calcium: 14, potassium: 244),
    'turkey': Micronutrients(vitaminB12: 0.4, folate: 7, iron: 0.7, calcium: 14, potassium: 249),
    'pork_tender': Micronutrients(vitaminB12: 0.6, folate: 2, iron: 1.1, calcium: 6, potassium: 423),
    'eggs_whole': Micronutrients(vitaminA: 160, vitaminD: 2.0, vitaminE: 1.0, vitaminB12: 0.9, folate: 47, iron: 1.8, calcium: 56, potassium: 138),
    'egg_whites': Micronutrients(vitaminB12: 0.1, folate: 4, iron: 0.1, calcium: 7, potassium: 163),
    'cottage_cheese': Micronutrients(vitaminA: 41, vitaminB12: 0.4, folate: 12, iron: 0.1, calcium: 83, potassium: 104),
    'greek_yogurt': Micronutrients(vitaminA: 2, vitaminB12: 0.8, folate: 7, iron: 0.1, calcium: 110, potassium: 141),
    'tofu': Micronutrients(folate: 19, iron: 2.7, calcium: 350, potassium: 121, fiber: 0.3),
    'tempeh': Micronutrients(folate: 24, iron: 2.7, calcium: 111, potassium: 412, fiber: 5.5),
    'edamame': Micronutrients(vitaminA: 15, vitaminC: 6.1, vitaminE: 0.7, folate: 311, iron: 2.3, calcium: 63, potassium: 436, fiber: 5.2),
    'lentils': Micronutrients(vitaminC: 1.5, folate: 181, iron: 3.3, calcium: 19, potassium: 369, fiber: 7.9),
    'black_beans': Micronutrients(folate: 149, iron: 2.1, calcium: 27, potassium: 355, fiber: 8.7),
    'chickpeas': Micronutrients(vitaminC: 1.3, vitaminE: 0.4, folate: 172, iron: 2.9, calcium: 49, potassium: 291, fiber: 7.6),
    'whey_powder': Micronutrients(vitaminB12: 1.0, calcium: 400, iron: 0.8, potassium: 500),

    // ===================== DAIRY =====================
    'whole_milk': Micronutrients(vitaminA: 46, vitaminD: 1.3, vitaminB12: 0.5, folate: 5, calcium: 113, potassium: 132),
    'skim_milk': Micronutrients(vitaminA: 61, vitaminD: 1.2, vitaminB12: 0.5, folate: 5, calcium: 122, potassium: 156),
    'cheddar': Micronutrients(vitaminA: 265, vitaminD: 0.6, vitaminE: 0.3, vitaminB12: 0.8, folate: 18, iron: 0.7, calcium: 721, potassium: 98),
    'mozzarella': Micronutrients(vitaminA: 179, vitaminD: 0.4, vitaminB12: 2.3, folate: 7, iron: 0.4, calcium: 505, potassium: 76),
    'feta': Micronutrients(vitaminA: 125, vitaminD: 0.4, vitaminB12: 1.7, folate: 32, iron: 0.7, calcium: 493, potassium: 62),
    'butter': Micronutrients(vitaminA: 684, vitaminD: 1.5, vitaminE: 2.3, vitaminB12: 0.2, calcium: 24, potassium: 24),
    'heavy_cream': Micronutrients(vitaminA: 411, vitaminD: 0.5, vitaminE: 1.1, vitaminB12: 0.2, calcium: 65, potassium: 95),

    // ===================== GRAINS & CARBS =====================
    'white_rice': Micronutrients(folate: 58, iron: 1.2, calcium: 10, potassium: 35, fiber: 0.4),
    'brown_rice': Micronutrients(folate: 9, iron: 0.6, calcium: 10, potassium: 86, fiber: 1.8),
    'basmati_rice': Micronutrients(folate: 30, iron: 0.8, calcium: 8, potassium: 40, fiber: 0.6),
    'oats_dry': Micronutrients(vitaminE: 0.4, folate: 56, iron: 4.7, calcium: 54, potassium: 429, fiber: 10.6),
    'oatmeal_cooked': Micronutrients(folate: 6, iron: 0.9, calcium: 9, potassium: 70, fiber: 1.7),
    'quinoa': Micronutrients(vitaminE: 0.6, folate: 42, iron: 1.5, calcium: 17, potassium: 172, fiber: 2.8),
    'white_bread': Micronutrients(folate: 111, iron: 3.6, calcium: 144, potassium: 126, fiber: 2.7),
    'whole_wheat_bread': Micronutrients(vitaminE: 0.5, folate: 42, iron: 2.5, calcium: 107, potassium: 254, fiber: 6.0),
    'sourdough': Micronutrients(folate: 90, iron: 3.0, calcium: 40, potassium: 120, fiber: 2.4),
    'spaghetti': Micronutrients(folate: 73, iron: 1.3, calcium: 7, potassium: 44, fiber: 1.8),
    'whole_wheat_pasta': Micronutrients(folate: 10, iron: 1.1, calcium: 15, potassium: 44, fiber: 3.9),
    'tortilla_flour': Micronutrients(folate: 80, iron: 3.1, calcium: 110, potassium: 120, fiber: 2.2),
    'corn_tortilla': Micronutrients(folate: 5, iron: 1.2, calcium: 81, potassium: 186, fiber: 6.3),
    'sweet_potato': Micronutrients(vitaminA: 961, vitaminC: 19.6, vitaminE: 0.7, folate: 6, iron: 0.7, calcium: 38, potassium: 475, fiber: 3.3),
    'potato': Micronutrients(vitaminC: 13.0, folate: 10, iron: 0.3, calcium: 5, potassium: 379, fiber: 1.8),

    // ===================== VEGETABLES =====================
    'broccoli': Micronutrients(vitaminA: 77, vitaminC: 64.9, vitaminE: 1.5, folate: 108, iron: 0.7, calcium: 40, potassium: 293, fiber: 3.3),
    'spinach': Micronutrients(vitaminA: 469, vitaminC: 28.1, vitaminE: 2.0, folate: 194, iron: 2.7, calcium: 99, potassium: 558, fiber: 2.2),
    'carrots': Micronutrients(vitaminA: 835, vitaminC: 5.9, vitaminE: 0.7, folate: 19, iron: 0.3, calcium: 33, potassium: 320, fiber: 2.8),
    'bell_pepper': Micronutrients(vitaminA: 157, vitaminC: 127.7, vitaminE: 1.6, folate: 46, iron: 0.4, calcium: 7, potassium: 211, fiber: 2.1),
    'cucumber': Micronutrients(vitaminA: 5, vitaminC: 2.8, folate: 7, iron: 0.3, calcium: 16, potassium: 147, fiber: 0.5),
    'avocado': Micronutrients(vitaminA: 7, vitaminC: 10.0, vitaminE: 2.1, folate: 81, iron: 0.6, calcium: 12, potassium: 485, fiber: 6.7),
    'tomato': Micronutrients(vitaminA: 42, vitaminC: 13.7, vitaminE: 0.5, folate: 15, iron: 0.3, calcium: 10, potassium: 237, fiber: 1.2),

    // ===================== FRUITS =====================
    'banana': Micronutrients(vitaminA: 3, vitaminC: 8.7, vitaminE: 0.1, folate: 20, iron: 0.3, calcium: 5, potassium: 358, fiber: 2.6),
    'apple': Micronutrients(vitaminA: 3, vitaminC: 4.6, vitaminE: 0.2, folate: 3, iron: 0.1, calcium: 6, potassium: 107, fiber: 2.4),
    'strawberries': Micronutrients(vitaminA: 1, vitaminC: 58.8, vitaminE: 0.3, folate: 24, iron: 0.4, calcium: 16, potassium: 153, fiber: 2.0),
    'blueberries': Micronutrients(vitaminA: 3, vitaminC: 9.7, vitaminE: 0.6, folate: 6, iron: 0.3, calcium: 6, potassium: 77, fiber: 2.4),
    'orange': Micronutrients(vitaminA: 11, vitaminC: 53.2, vitaminE: 0.2, folate: 30, iron: 0.1, calcium: 40, potassium: 181, fiber: 2.4),
    'mango': Micronutrients(vitaminA: 54, vitaminC: 36.4, vitaminE: 0.9, folate: 43, iron: 0.2, calcium: 11, potassium: 168, fiber: 1.6),
    'watermelon': Micronutrients(vitaminA: 28, vitaminC: 8.1, folate: 3, iron: 0.2, calcium: 7, potassium: 112, fiber: 0.4),

    // ===================== NUTS & HEALTHY FATS =====================
    'almonds': Micronutrients(vitaminE: 25.6, folate: 44, iron: 3.7, calcium: 269, potassium: 733, fiber: 12.5),
    'walnuts': Micronutrients(vitaminE: 0.7, folate: 98, iron: 2.9, calcium: 98, potassium: 441, fiber: 6.7),
    'peanut_butter': Micronutrients(vitaminE: 9.1, folate: 87, iron: 1.9, calcium: 49, potassium: 649, fiber: 6.0),
    'olive_oil': Micronutrients(vitaminE: 14.4),

    // ===================== COMPLETE MEALS & DISHES =====================
    'chk_stir_fry': Micronutrients(vitaminA: 45, vitaminC: 18, vitaminE: 0.6, vitaminB12: 0.2, folate: 28, iron: 1.1, calcium: 24, potassium: 210, fiber: 1.8),
    'beef_broccoli': Micronutrients(vitaminA: 35, vitaminC: 25, vitaminE: 0.5, vitaminB12: 0.9, folate: 38, iron: 1.6, calcium: 28, potassium: 240, fiber: 1.7),
    'salmon_quinoa': Micronutrients(vitaminA: 28, vitaminC: 6, vitaminD: 6.5, vitaminE: 1.0, vitaminB12: 1.6, folate: 60, iron: 1.4, calcium: 25, potassium: 340, fiber: 2.4),
    'pesto_chk_pasta': Micronutrients(vitaminA: 40, vitaminC: 4, vitaminE: 1.2, vitaminB12: 0.3, folate: 35, iron: 1.3, calcium: 75, potassium: 195, fiber: 1.6),
    'turkey_chili': Micronutrients(vitaminA: 65, vitaminC: 12, vitaminE: 0.5, vitaminB12: 0.3, folate: 48, iron: 1.8, calcium: 35, potassium: 290, fiber: 3.6),
    'greek_gyro': Micronutrients(vitaminA: 20, vitaminC: 5, vitaminB12: 0.9, folate: 25, iron: 1.5, calcium: 55, potassium: 210, fiber: 1.5),
    'poke_bowl': Micronutrients(vitaminA: 25, vitaminC: 6, vitaminD: 1.2, vitaminE: 0.9, vitaminB12: 1.1, folate: 36, iron: 1.1, calcium: 20, potassium: 280, fiber: 2.1),
    'shakshuka': Micronutrients(vitaminA: 95, vitaminC: 28, vitaminD: 0.8, vitaminE: 1.1, vitaminB12: 0.4, folate: 38, iron: 1.5, calcium: 42, potassium: 245, fiber: 2.0),
    'cobb_salad': Micronutrients(vitaminA: 120, vitaminC: 9, vitaminD: 0.7, vitaminE: 1.1, vitaminB12: 0.5, folate: 45, iron: 1.2, calcium: 70, potassium: 230, fiber: 1.8),
    'chk_caesar_wrap': Micronutrients(vitaminA: 55, vitaminC: 5, vitaminE: 0.7, vitaminB12: 0.3, folate: 35, iron: 1.3, calcium: 85, potassium: 185, fiber: 1.4),
    'butter_chicken': Micronutrients(vitaminA: 55, vitaminC: 6, vitaminE: 0.6, vitaminB12: 0.2, folate: 18, iron: 1.1, calcium: 40, potassium: 210, fiber: 1.1),
    'burger': Micronutrients(vitaminA: 25, vitaminC: 2, vitaminB12: 1.3, folate: 30, iron: 2.5, calcium: 60, potassium: 220, fiber: 1.2),
    'pizza_margherita': Micronutrients(vitaminA: 65, vitaminC: 4, vitaminB12: 0.5, folate: 40, iron: 1.8, calcium: 180, potassium: 170, fiber: 1.8),

    // ===================== DRINKS =====================
    'coffee_black': Micronutrients(potassium: 49),
    'latte': Micronutrients(vitaminA: 38, vitaminD: 1.0, vitaminB12: 0.4, folate: 4, calcium: 95, potassium: 125),
    'orange_juice': Micronutrients(vitaminA: 10, vitaminC: 50.0, vitaminE: 0.1, folate: 30, iron: 0.2, calcium: 11, potassium: 200, fiber: 0.2),
    'protein_shake': Micronutrients(vitaminA: 45, vitaminC: 9, vitaminD: 2.5, vitaminE: 1.5, vitaminB12: 0.8, folate: 40, iron: 1.8, calcium: 200, potassium: 180, fiber: 1.0),
  };

  /// Returns embedded micronutrients on custom items when present,
  /// otherwise falls back to the built-in USDA lookup map by food ID.
  static Micronutrients forFood(FoodItem item) {
    if (!item.micronutrients.isEmpty) return item.micronutrients;
    return byFoodId[item.id] ?? const Micronutrients();
  }
}
