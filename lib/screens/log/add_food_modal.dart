import 'package:flutter/material.dart';
import '../../data/food_database.dart';
import '../../data/micronutrient_data.dart';
import '../../models/food_entry.dart';
import '../../models/food_item.dart';
import '../../models/micronutrients.dart';
import '../../models/recipe.dart';
import '../../services/open_food_facts_service.dart';
import 'barcode_scanner_sheet.dart';

class AddFoodModal extends StatefulWidget {
  final MealType initialMeal;
  final Function(FoodEntry) onAddFood;
  final List<FoodItem> customFoods;
  final Function(FoodItem)? onSaveCustomFood;
  final Function(String id)? onDeleteCustomFood;
  final List<Recipe> recipes;
  final Function(Recipe)? onSaveRecipe;
  final Function(String id)? onDeleteRecipe;
  final bool isImperial;

  const AddFoodModal({
    super.key,
    required this.initialMeal,
    required this.onAddFood,
    this.customFoods = const [],
    this.onSaveCustomFood,
    this.onDeleteCustomFood,
    this.recipes = const [],
    this.onSaveRecipe,
    this.onDeleteRecipe,
    this.isImperial = false,
  });

  @override
  State<AddFoodModal> createState() => _AddFoodModalState();
}

class _AddFoodModalState extends State<AddFoodModal>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'all';
  late List<FoodItem> _customFoods;
  late List<FoodItem> _filteredFoods;
  late List<Recipe> _recipes;

  // Selected item for portion scaling
  FoodItem? _selectedItem;
  double _portionGrams = 100.0;
  late String _unit; // 'g' or 'oz'
  late MealType _currentMeal;
  bool _saveToCustomFoods = false;
  bool _isLookingUpBarcode = false;
  String? _barcodeStatus;

  // Recipe builder state
  bool _buildingRecipe = false;
  final _recipeNameController = TextEditingController();
  final _recipeServingsController = TextEditingController(text: '2');
  final _recipeSearchController = TextEditingController();
  final List<RecipeIngredient> _recipeIngredients = [];
  double _recipeServingsToLog = 1.0;

  // Manual Form Controllers
  final _manualNameController = TextEditingController();
  final _manualCaloriesController = TextEditingController();
  final _manualProteinController = TextEditingController();
  final _manualCarbsController = TextEditingController();
  final _manualFatController = TextEditingController();
  final _manualGramsController = TextEditingController(text: '100');
  // Optional Micronutrient Controllers
  final _manualVitCController = TextEditingController();
  final _manualVitDController = TextEditingController();
  final _manualIronController = TextEditingController();
  final _manualCalciumController = TextEditingController();
  final _manualPotassiumController = TextEditingController();
  final _manualFiberController = TextEditingController();

  static const double _gramsPerOz = 28.3495;

  @override
  void initState() {
    super.initState();
    _currentMeal = widget.initialMeal;
    _unit = widget.isImperial ? 'oz' : 'g';
    _customFoods = List<FoodItem>.from(widget.customFoods);
    _recipes = List<Recipe>.from(widget.recipes);
    _filteredFoods = _allAvailableFoods();
    _tabController = TabController(length: 3, vsync: this);
  }

  List<FoodItem> _allAvailableFoods() => [..._customFoods, ...FoodDatabase.foods];

  bool _isCustomFood(FoodItem item) => _customFoods.any((f) => f.id == item.id);

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _recipeNameController.dispose();
    _recipeServingsController.dispose();
    _recipeSearchController.dispose();
    _manualNameController.dispose();
    _manualCaloriesController.dispose();
    _manualProteinController.dispose();
    _manualCarbsController.dispose();
    _manualFatController.dispose();
    _manualGramsController.dispose();
    _manualVitCController.dispose();
    _manualVitDController.dispose();
    _manualIronController.dispose();
    _manualCalciumController.dispose();
    _manualPotassiumController.dispose();
    _manualFiberController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    final q = query.toLowerCase().trim();
    setState(() {
      var results = _allAvailableFoods();
      if (q.isNotEmpty) {
        results = results
            .where((f) =>
                f.name.toLowerCase().contains(q) ||
                f.category.toLowerCase().contains(q))
            .toList();
      }
      if (_selectedCategory != 'all') {
        results = results
            .where((f) =>
                f.category.toLowerCase() == _selectedCategory.toLowerCase())
            .toList();
      }
      _filteredFoods = results;
    });
  }

  void _deleteCustomFood(FoodItem item) {
    widget.onDeleteCustomFood?.call(item.id);
    setState(() {
      _customFoods.removeWhere((f) => f.id == item.id);
      if (_selectedItem?.id == item.id) _selectedItem = null;
    });
    _onSearch(_searchController.text);
  }

  void _selectFoodItem(FoodItem item) {
    setState(() {
      _selectedItem = item;
      _portionGrams = 100.0;
    });
  }

  Future<void> _openBarcodeScanner() async {
    final code = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const BarcodeScannerSheet(),
    );
    if (code == null || code.isEmpty || !mounted) return;

    setState(() {
      _isLookingUpBarcode = true;
      _barcodeStatus = 'Looking up barcode $code...';
      _tabController.index = 0;
    });

    final result = await OpenFoodFactsService.lookupBarcode(code);
    if (!mounted) return;

    setState(() {
      _isLookingUpBarcode = false;
      if (result.found) {
        _barcodeStatus = null;
        _selectedItem = result.item;
        _portionGrams = 100.0;
      } else {
        _barcodeStatus = result.error;
      }
    });
  }

  void _logSelectedItem({bool saveScannedAsCustom = false}) {
    if (_selectedItem == null) return;
    final item = _selectedItem!;

    if (saveScannedAsCustom &&
        item.category == 'scanned' &&
        widget.onSaveCustomFood != null) {
      final saved = FoodItem(
        id: 'custom_${item.id}',
        name: item.name,
        cal: item.cal,
        protein: item.protein,
        carbs: item.carbs,
        fat: item.fat,
        serving: item.serving,
        category: 'custom',
        emoji: item.emoji,
        micronutrients: item.micronutrients,
      );
      widget.onSaveCustomFood!(saved);
      _customFoods.insert(0, saved);
    }

    final scaled = item.scaleToGrams(_portionGrams);
    final scaledMicros =
        MicronutrientData.forFood(item).scale(_portionGrams / 100.0);

    final entry = FoodEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: item.name,
      mealType: _currentMeal,
      calories: scaled['calories']!,
      protein: scaled['protein']!,
      carbs: scaled['carbs']!,
      fat: scaled['fat']!,
      grams: _portionGrams,
      emoji: item.emoji,
      micronutrients: scaledMicros,
    );

    widget.onAddFood(entry);
    Navigator.pop(context);
  }

  void _logManualFood() {
    final name = _manualNameController.text.trim();
    final calories = double.tryParse(_manualCaloriesController.text) ?? 0.0;
    final protein = double.tryParse(_manualProteinController.text) ?? 0.0;
    final carbs = double.tryParse(_manualCarbsController.text) ?? 0.0;
    final fat = double.tryParse(_manualFatController.text) ?? 0.0;
    final rawGrams = double.tryParse(_manualGramsController.text) ?? 100.0;
    final grams = rawGrams > 0 ? rawGrams : 100.0;
    final manualMicros = Micronutrients(
      vitaminC: double.tryParse(_manualVitCController.text) ?? 0.0,
      vitaminD: double.tryParse(_manualVitDController.text) ?? 0.0,
      iron: double.tryParse(_manualIronController.text) ?? 0.0,
      calcium: double.tryParse(_manualCalciumController.text) ?? 0.0,
      potassium: double.tryParse(_manualPotassiumController.text) ?? 0.0,
      fiber: double.tryParse(_manualFiberController.text) ?? 0.0,
    );

    if (name.isEmpty) return;

    final nowId = DateTime.now().microsecondsSinceEpoch.toString();

    if (_saveToCustomFoods && widget.onSaveCustomFood != null) {
      final normFactor = 100.0 / grams;
      final customItem = FoodItem(
        id: 'custom_$nowId',
        name: name,
        cal: calories * normFactor,
        protein: protein * normFactor,
        carbs: carbs * normFactor,
        fat: fat * normFactor,
        serving: '100g',
        category: 'custom',
        emoji: '🍽️',
        micronutrients: manualMicros.scale(normFactor),
      );
      widget.onSaveCustomFood!(customItem);
    }

    final entry = FoodEntry(
      id: nowId,
      name: name,
      mealType: _currentMeal,
      calories: calories,
      protein: protein,
      carbs: carbs,
      fat: fat,
      grams: grams,
      emoji: '🍽️',
      micronutrients: manualMicros,
    );

    widget.onAddFood(entry);
    Navigator.pop(context);
  }

  void _logRecipe(Recipe recipe) {
    final servings = _recipeServingsToLog.clamp(0.5, 10.0);
    final label = servings == 1.0
        ? '${recipe.name} (1 srv)'
        : '${recipe.name} (${servings.toStringAsFixed(servings == servings.roundToDouble() ? 0 : 1)} srv)';

    final entry = FoodEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: label,
      mealType: _currentMeal,
      calories: recipe.caloriesForServings(servings),
      protein: recipe.proteinForServings(servings),
      carbs: recipe.carbsForServings(servings),
      fat: recipe.fatForServings(servings),
      grams: recipe.gramsForServings(servings),
      emoji: recipe.emoji,
      micronutrients: recipe.micronutrientsForServings(servings),
    );
    widget.onAddFood(entry);
    Navigator.pop(context);
  }

  void _saveNewRecipe() {
    final name = _recipeNameController.text.trim();
    final servings = (int.tryParse(_recipeServingsController.text) ?? 1).clamp(1, 50);
    if (name.isEmpty || _recipeIngredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add a recipe name and at least one ingredient.'),
        ),
      );
      return;
    }

    final recipe = Recipe(
      id: 'recipe_${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      servings: servings,
      ingredients: List<RecipeIngredient>.from(_recipeIngredients),
    );
    widget.onSaveRecipe?.call(recipe);
    setState(() {
      _recipes.insert(0, recipe);
      _buildingRecipe = false;
      _recipeNameController.clear();
      _recipeServingsController.text = '2';
      _recipeSearchController.clear();
      _recipeIngredients.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.dividerColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header with Barcode Scanner + Meal Selector
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Log Food',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.qr_code_scanner_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  tooltip: 'Scan Barcode',
                  onPressed: _openBarcodeScanner,
                ),
                DropdownButton<MealType>(
                  value: _currentMeal,
                  underline: const SizedBox(),
                  dropdownColor: theme.cardColor,
                  items: MealType.values.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text('${type.emoji} ${type.displayName}'),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _currentMeal = val);
                  },
                ),
              ],
            ),
          ),

          TabBar(
            controller: _tabController,
            indicatorColor: theme.colorScheme.primary,
            labelColor: theme.colorScheme.primary,
            unselectedLabelColor: theme.textTheme.bodySmall?.color,
            tabs: const [
              Tab(text: 'Foods & Scan'),
              Tab(text: 'My Recipes'),
              Tab(text: 'Manual'),
            ],
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSearchTab(theme),
                _buildRecipesTab(theme),
                _buildManualTab(theme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===== TAB 1: Food Search + Barcode Scanner =====
  Widget _buildSearchTab(ThemeData theme) {
    final categories = <String>[
      'all',
      if (_customFoods.isNotEmpty) 'custom',
      ...FoodDatabase.getCategories().where((c) => c != 'all'),
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearch,
                  decoration: InputDecoration(
                    hintText: 'Search built-in & custom foods...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              _onSearch('');
                            },
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _isLookingUpBarcode ? null : _openBarcodeScanner,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                  label: const Text('Scan', style: TextStyle(fontSize: 13)),
                ),
              ),
            ],
          ),
        ),

        if (_isLookingUpBarcode || _barcodeStatus != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  if (_isLookingUpBarcode)
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    Icon(Icons.info_outline,
                        size: 16, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _barcodeStatus ?? '',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),

        SizedBox(
          height: 34,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (context, idx) {
              final cat = categories[idx];
              final isSelected = _selectedCategory == cat;
              return ChoiceChip(
                label: Text(
                  cat[0].toUpperCase() + cat.substring(1),
                  style: TextStyle(
                    fontSize: 11,
                    color: isSelected ? Colors.white : null,
                  ),
                ),
                selected: isSelected,
                selectedColor: theme.colorScheme.primary,
                onSelected: (val) {
                  setState(() {
                    _selectedCategory = cat;
                    _onSearch(_searchController.text);
                  });
                },
              );
            },
          ),
        ),
        const SizedBox(height: 8),

        if (_selectedItem != null) _buildPortionScaler(theme),

        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: _filteredFoods.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, idx) {
              final item = _filteredFoods[idx];
              final isSelected = _selectedItem?.id == item.id;
              final isCustom = _isCustomFood(item);
              final basisLabel = item.serving.contains('100')
                  ? 'Per ${item.serving}'
                  : 'Per 100g (typ. ${item.serving})';

              return ListTile(
                dense: true,
                selected: isSelected,
                selectedTileColor:
                    theme.colorScheme.primary.withValues(alpha: 0.08),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                leading: Text(item.emoji, style: const TextStyle(fontSize: 22)),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isCustom)
                      Container(
                        margin: const EdgeInsets.only(left: 6),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Custom',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                  ],
                ),
                subtitle: Text(
                  '$basisLabel • P:${item.protein.round()}g C:${item.carbs.round()}g F:${item.fat.round()}g',
                  style: TextStyle(
                      fontSize: 11, color: theme.textTheme.bodySmall?.color),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${item.cal.round()} kcal',
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    if (isCustom && widget.onDeleteCustomFood != null)
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 18),
                        color: Colors.redAccent.withValues(alpha: 0.7),
                        padding: const EdgeInsets.only(left: 4),
                        constraints: const BoxConstraints(),
                        onPressed: () => _deleteCustomFood(item),
                      ),
                  ],
                ),
                onTap: () => _selectFoodItem(item),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPortionScaler(ThemeData theme) {
    final scaled = _selectedItem!.scaleToGrams(_portionGrams);
    final isScanned = _selectedItem!.category == 'scanned';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.primary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${_selectedItem!.emoji} ${_selectedItem!.name}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('g', style: TextStyle(fontSize: 11)),
                selected: _unit == 'g',
                visualDensity: VisualDensity.compact,
                onSelected: (_) => setState(() => _unit = 'g'),
              ),
              const SizedBox(width: 4),
              ChoiceChip(
                label: const Text('oz', style: TextStyle(fontSize: 11)),
                selected: _unit == 'oz',
                visualDensity: VisualDensity.compact,
                onSelected: (_) => setState(() => _unit = 'oz'),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.close, size: 16),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _selectedItem = null),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: _unit == 'oz'
                    ? Slider(
                        value: (_portionGrams / _gramsPerOz).clamp(0.5, 20.0),
                        min: 0.5,
                        max: 20.0,
                        divisions: 39,
                        label:
                            '${(_portionGrams / _gramsPerOz).toStringAsFixed(1)} oz',
                        onChanged: (val) {
                          setState(() => _portionGrams = val * _gramsPerOz);
                        },
                      )
                    : Slider(
                        value: _portionGrams.clamp(10.0, 500.0),
                        min: 10.0,
                        max: 500.0,
                        divisions: 49,
                        label: '${_portionGrams.round()}g',
                        onChanged: (val) {
                          setState(() => _portionGrams = val);
                        },
                      ),
              ),
              SizedBox(
                width: 72,
                child: Text(
                  _unit == 'oz'
                      ? '${(_portionGrams / _gramsPerOz).toStringAsFixed(1)} oz'
                      : '${_portionGrams.round()} g',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _macroChip('${scaled['calories']!.round()} kcal', Colors.orange),
              _macroChip(
                  'P: ${scaled['protein']!.toStringAsFixed(1)}g', Colors.red),
              _macroChip(
                  'C: ${scaled['carbs']!.toStringAsFixed(1)}g', Colors.blue),
              _macroChip(
                  'F: ${scaled['fat']!.toStringAsFixed(1)}g', Colors.amber),
            ],
          ),
          Builder(
            builder: (_) {
              final m = MicronutrientData.forFood(_selectedItem!)
                  .scale(_portionGrams / 100.0);
              if (m.isEmpty) return const SizedBox.shrink();
              final bits = <String>[
                if (m.fiber >= 0.5) 'Fiber ${m.fiber.toStringAsFixed(1)}g',
                if (m.vitaminC >= 1) 'Vit C ${m.vitaminC.round()}mg',
                if (m.vitaminD >= 0.5)
                  'Vit D ${m.vitaminD.toStringAsFixed(1)}mcg',
                if (m.iron >= 0.4) 'Iron ${m.iron.toStringAsFixed(1)}mg',
                if (m.calcium >= 15) 'Ca ${m.calcium.round()}mg',
                if (m.potassium >= 50) 'K ${m.potassium.round()}mg',
              ];
              if (bits.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  bits.take(4).join(' • '),
                  style: TextStyle(
                    fontSize: 10.5,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (isScanned && widget.onSaveCustomFood != null) ...[
                OutlinedButton(
                  onPressed: () => _logSelectedItem(saveScannedAsCustom: true),
                  child: const Text('Save & Log', style: TextStyle(fontSize: 12)),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _logSelectedItem(),
                  icon: const Icon(Icons.check, size: 18),
                  label: Text('Log to ${_currentMeal.displayName}'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _macroChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style:
            TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }

  // ===== TAB 2: Multi-Ingredient Recipes =====
  Widget _buildRecipesTab(ThemeData theme) {
    if (_buildingRecipe) {
      return _buildRecipeCreator(theme);
    }

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Saved Recipes & Meals',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                onPressed: () => setState(() => _buildingRecipe = true),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('New Recipe', style: TextStyle(fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_recipes.isEmpty)
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🍲', style: TextStyle(fontSize: 38)),
                      const SizedBox(height: 10),
                      const Text(
                        'No recipes saved yet',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Bundle ingredients once (e.g. Protein Oats or Chicken Bowl) and log per serving in 1 tap.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            Expanded(
              child: ListView.separated(
                itemCount: _recipes.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, idx) {
                  final r = _recipes[idx];
                  final cal1 = r.caloriesForServings(1);
                  final p1 = r.proteinForServings(1);
                  final c1 = r.carbsForServings(1);
                  final f1 = r.fatForServings(1);

                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: theme.dividerColor.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(r.emoji, style: const TextStyle(fontSize: 22)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r.name,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '${r.ingredients.length} ingredients • ${r.safeServings} servings total',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.6),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (widget.onDeleteRecipe != null)
                              IconButton(
                                icon:
                                    const Icon(Icons.delete_outline, size: 18),
                                color: Colors.redAccent.withValues(alpha: 0.7),
                                onPressed: () {
                                  widget.onDeleteRecipe!(r.id);
                                  setState(() => _recipes.removeAt(idx));
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Per serving: ${cal1.round()} kcal • P:${p1.round()}g C:${c1.round()}g F:${f1.round()}g',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Text('Servings:',
                                style: TextStyle(fontSize: 12)),
                            const SizedBox(width: 6),
                            DropdownButton<double>(
                              value: _recipeServingsToLog,
                              isDense: true,
                              underline: const SizedBox(),
                              items: const [0.5, 1.0, 1.5, 2.0, 3.0]
                                  .map(
                                    (s) => DropdownMenuItem(
                                      value: s,
                                      child: Text(
                                        s == s.roundToDouble()
                                            ? '${s.round()}x'
                                            : '${s}x',
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _recipeServingsToLog = v);
                                }
                              },
                            ),
                            const Spacer(),
                            ElevatedButton.icon(
                              onPressed: () => _logRecipe(r),
                              icon: const Icon(Icons.add, size: 16),
                              label: Text('Log to ${_currentMeal.displayName}'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRecipeCreator(ThemeData theme) {
    final query = _recipeSearchController.text.trim().toLowerCase();
    final pool = _allAvailableFoods()
        .where((f) => query.isEmpty || f.name.toLowerCase().contains(query))
        .take(25)
        .toList();

    final preview = Recipe(
      id: 'preview',
      name: 'Preview',
      servings: int.tryParse(_recipeServingsController.text) ?? 1,
      ingredients: _recipeIngredients,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => setState(() => _buildingRecipe = false),
              ),
              const Text(
                'Create Recipe',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _recipeNameController,
                  decoration: const InputDecoration(
                    labelText: 'Recipe Name',
                    hintText: 'e.g. Protein Overnight Oats',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _recipeServingsController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(labelText: 'Servings'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_recipeIngredients.isNotEmpty) ...[
            Text(
              'Ingredients (${_recipeIngredients.length}) • ${preview.caloriesForServings(1).round()} kcal / serving',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 6),
            ...List.generate(_recipeIngredients.length, (i) {
              final ing = _recipeIngredients[i];
              return ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Text(ing.emoji, style: const TextStyle(fontSize: 18)),
                title: Text(ing.name, style: const TextStyle(fontSize: 13)),
                subtitle: Text(
                  '${ing.grams.round()}g • ${ing.calories.round()} kcal',
                  style: const TextStyle(fontSize: 11),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close, size: 16),
                  onPressed: () =>
                      setState(() => _recipeIngredients.removeAt(i)),
                ),
              );
            }),
            const SizedBox(height: 8),
          ],
          TextField(
            controller: _recipeSearchController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Search Ingredient to Add (100g each, tap to add)',
              prefixIcon: Icon(Icons.search, size: 18),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 190,
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(14),
              border:
                  Border.all(color: theme.dividerColor.withValues(alpha: 0.4)),
            ),
            child: ListView.separated(
              itemCount: pool.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, idx) {
                final f = pool[idx];
                return ListTile(
                  dense: true,
                  leading: Text(f.emoji, style: const TextStyle(fontSize: 18)),
                  title: Text(f.name, style: const TextStyle(fontSize: 13)),
                  subtitle: Text(
                    '100g • ${f.cal.round()} kcal',
                    style: const TextStyle(fontSize: 11),
                  ),
                  trailing: const Icon(Icons.add_circle_outline, size: 18),
                  onTap: () {
                    setState(() {
                      _recipeIngredients.add(
                        RecipeIngredient(
                          name: f.name,
                          grams: 100,
                          calories: f.cal,
                          protein: f.protein,
                          carbs: f.carbs,
                          fat: f.fat,
                          emoji: f.emoji,
                          micronutrients: MicronutrientData.forFood(f),
                        ),
                      );
                    });
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _saveNewRecipe,
              icon: const Icon(Icons.save_rounded),
              label: const Text('Save Recipe'),
            ),
          ),
        ],
      ),
    );
  }

  // ===== TAB 3: Manual Entry =====
  Widget _buildManualTab(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: _manualNameController,
            decoration: const InputDecoration(
              labelText: 'Food Name',
              hintText: 'e.g. Grandma\'s Apple Crumble',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _manualCaloriesController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Calories (kcal)',
                    hintText: '350',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _manualGramsController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Serving (g)',
                    hintText: '100',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _manualProteinController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Protein (g)',
                    hintText: '25',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _manualCarbsController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Carbs (g)',
                    hintText: '40',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _manualFatController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Fat (g)',
                    hintText: '10',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text(
              'Vitamins, Minerals & Fiber (Optional)',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            children: [
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _manualVitCController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Vit C (mg)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _manualVitDController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration:
                          const InputDecoration(labelText: 'Vit D (mcg)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _manualFiberController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Fiber (g)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _manualIronController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Iron (mg)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _manualCalciumController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration:
                          const InputDecoration(labelText: 'Calcium (mg)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _manualPotassiumController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration:
                          const InputDecoration(labelText: 'Potass. (mg)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
          if (widget.onSaveCustomFood != null) ...[
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _saveToCustomFoods,
              title: const Text(
                'Save to My Foods for quick search later',
                style: TextStyle(fontSize: 13),
              ),
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (val) {
                setState(() => _saveToCustomFoods = val ?? false);
              },
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _logManualFood,
              icon: const Icon(Icons.add, size: 20),
              label: Text('Add Custom Food to ${_currentMeal.displayName}'),
            ),
          ),
        ],
      ),
    );
  }
}
