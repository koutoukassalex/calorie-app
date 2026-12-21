# 🥑 CaLtrack-AI — AI Calorie & Macro Tracker (Flutter Mobile)

<p align="center">
  <b>Production-Grade AI-Powered Calorie, Macro, and Hydration Tracking for iOS & Android</b><br>
  Built with Flutter • Material 3 Design • Gemini AI Vision & Coaching • Offline-First Persistence
</p>

---

## 📱 Features & Highlights

- **Weight Loss Speed Setup in Onboarding (How Fast Do You Want to Lose Weight?):**
  - Interactive onboarding step explicitly prompts users to pick their weekly fat loss speed (0.25 kg/wk Gentle, 0.50 kg/wk Steady & Recommended, 0.75 kg/wk Active, 1.00 kg/wk Aggressive, or fine-tune slider).
  - Live estimation card displays daily deficit (`weekly_rate * 1,100 kcal`) and projected weeks to goal weight.
  - Automatically personalizes calorie and macro targets right from the start using Mifflin-St Jeor biometrics.
- **Auto-Calculator with Real-Time Synchronization:**
  - One-tap "Auto-Calculate & Sync Targets" in Profile computes exact BMR, TDEE, calories, and macros from current biometrics, instantly updates controllers, and persists directly to storage and global state.
  - **Auto-Sync on Weigh-Ins:** When you log a new weight entry in the Progress tab, the auto-calculator dynamically recalibrates daily calories and macros so targets are always in sync with your real-world progress.
- **Enhanced Luminous Gradient Themes:**
  - 7 signature gradient theme palettes: **Emerald Aurora**, **Electric Cobalt**, **Cosmic Violet**, **Crimson Sunset**, **Sunset Amber**, **Mystic Teal**, and **Neon Fuchsia**.
  - **SweepGradient Calorie Progress Ring:** Multi-color radiant sweep around the ring with ambient glow.
  - **Gradient UI Elements:** Gradient hero cards, macro progress bars, gradient theme selector with live previews, gradient buttons, and quick-add action button.
- **Dedicated Progress Hub & Weigh-In Logger:**
  - Dedicated tab to log daily progress with weight stepper (`+/- 0.1 kg`), date picker, mood/energy state chips (🚀 High Energy, 😊 Great, ⚖️ Consistent, 🥱 Fatigued, 💧 Bloated), and reflection notes.
  - Complete historical weigh-in log with goal-aware delta coloring (`-0.4 kg` / `+0.4 kg`), expandable full history, and auto-calculator sync confirmation. Backfilled older weigh-ins do not overwrite your latest current weight.
- **Smart Coaching Feedback Engine ("Doing Good or Not"):**
  - Goal-aware evaluation for **Lose Fat**, **Maintain**, and **Build Muscle** comparing actual intake vs target pace.
  - Filters out tiny partial logs (<300 kcal) so averages aren't skewed.
  - Automatically assesses status: 🟢 On Track (Optimal), 🟡 Needs Adjustment (Surplus/Deficit/Overshoot), 🔵 Eating Too Little (Floor Alert), 🟣 Plateau Notice (Water Retention), or 🏆 Milestone Achieved.
- **AI Food Vision & Multi-Turn Coach (Gemini Flash):** Snap or upload a photo of your meal; the AI identifies food items, estimates portion weights, and breaks down calories, protein, carbs, and fats with meal-type selection and 1-tap logging. Chat retains recent conversation context and includes a clear-chat option.
- **Built-In + Custom Food Logging & Barcode Scanner:**
  - 79 built-in foods with search and category filters, persistent **Custom Foods** ("Save to My Foods" from manual entry), and a live **Barcode Scanner** (`mobile_scanner` + **Open Food Facts** lookup) to scan packaged foods and fetch nutrition facts per 100g.
  - Portion scaler with **g / oz** toggle, tap-to-edit logged meals, and **1-Tap Copy Yesterday** (entire day or individual meal).
- **Saved Multi-Ingredient Recipes:**
  - Create reusable multi-ingredient **Recipes** (combining database, custom, and scanned foods), customize total servings, preview live calories/macros per serving, and log servings straight into any meal.
- **Dynamic Interactive Dashboard:**
  - Real-time **Calorie Ring** visualization showing net calories, goal, and burned calories.
  - **Daily Budget Math** row (`Base Goal + Exercise - Food = Remaining`).
  - **Macro Distribution Bars** for Protein, Carbohydrates, and Fats with customizable **Macro Presets** (*Balanced*, *High Protein*, *Low Carb / Keto*, *Athletic Endurance*).
  - **Hydration Tracker** with quick add buttons, interactive cup droplets, and metric/imperial (`ml` / `fl oz`) support.
  - **Quick Add Row** for instant logging of common foods.
- **Vitamins & Minerals Tracking:**
  - Tracks 10 essential nutrients (**Vitamin A, C, D, E, B12, Folate, Iron, Calcium, Potassium, and Fiber**) automatically across all 79 built-in foods, AI Vision estimates, manual entry, and quick-log supplements (`+ Multivitamin`, `+ Vit D3`, `+ Vit C`, `+ B12`, `+ Iron`, `+ Calcium`, `+ Fiber`).
  - Sex-specific daily RDA targets, daily coverage score badge, expandable nutrient bars, and undoable supplement reset.
- **Upgraded Hydration System:**
  - Auto-calculated weight-based water goal (`~35 ml/kg`, rounded to nearest 50 ml / 1 fl oz) with 1-tap apply in Profile.
  - Interactive cup droplet grid, gradient progress bar, `-250 / +250 / +500 / Custom` controls (`ml` or `fl oz`), reset with Undo, and Hydration Analytics chart with goal streaks.
- **Adaptive TDEE & Smart Surplus/Deficit Engine (MacroFactor-Style):**
  - Smooths noisy daily weigh-ins with an exponential moving average (**EMA Trend Weight**) and infers real-world calorie burn from logged food intake + trend weight slope over a 28-day lookback window (`AdaptiveTdeeEngine`).
  - Blends formula TDEE with observed TDEE by confidence level and enforces **body-weight-percentage pacing caps** (`<= 1.0%/wk` & `<= 30% TDEE` for fat loss; lean-gain cap `<= 0.6% BW/wk` for muscle gain) plus metabolic safety floors (`1,200 / 1,500 kcal`) and goal-taper reminders.
  - Shows a 1-tap **"Apply Smart Target"** recommendation card in Analytics when real-world burn drifts `>= 75 kcal/day` from your current budget.
- **Floating Dumbbell Button, Workout Logger & Rest Timer (133 Exercises):**
  - Persistent purple **Dumbbell button** (floating action button + Home header shortcut) opens the 4-tab workout logger (**Exercises**, **Routines**, **Cardio**, **+ Custom**).
  - **133 built-in exercises** across Chest, Back, Legs, Shoulders, Biceps, Triceps, Core, Full Body, and Cardio, searchable and filterable by muscle group and equipment.
  - Built-in & custom **Workout Routines** (Push, Pull, Legs, Full Body, plus custom saved templates) that pre-load exercises with target sets and reps.
  - Log **sets, weight (`kg` / `lb`), reps, warmup sets (`W`), notes, and MET/AI calorie burn**, with automatic **Previous Session pre-fill**, inline **Rest Countdown Timer** (`60s / 90s / 120s / 180s`, `±15s`), live **total volume**, and **Epley 1RM PR** detection.
  - Save custom exercises & routines to storage (included in JSON backups) and tap any logged workout on Home to edit sets.
- **Global Units (`Metric` / `Imperial`) & Scheduled Reminders:**
  - Switch between **Metric (`kg • cm • ml`)** and **Imperial (`lb • in • fl oz`)** across onboarding, profile, weigh-ins, water tracker, workouts, and charts.
  - Configurable local daily notifications (`flutter_local_notifications`) for **Hydration**, **Evening Meal Log**, and **Morning Weigh-In** with custom reminder times.
- **Strength & Overall Analytics (`7D / 30D / 90D / ALL`):**
  - **Adaptive Energy Card:** Formula vs Adaptive Burn, confidence badge, EMA trend weight, and smart target sync.
  - **Calorie & Energy Overview:** Average intake, burned, net calories, on-target rate, logging streak, and Under / On-Target / Over breakdown bar.
  - **Macro Distribution Donut Chart:** Interactive `fl_chart` donut showing caloric split % (`Protein / Carbs / Fat`) with target progress bars.
  - **Hydration & Vitamin Analytics:** Period averages, goal hit rates, streaks, strongest/lowest nutrient callouts with food tips.
  - **Strength & Workouts Analytics:** Period total volume (`kg` / `lb`), working sets, total reps, muscle-group set breakdown bars, and top Estimated 1RM PRs.
  - **Weight Trend & Adherence Charts:** Smooth raw-scale + EMA Trend + Goal lines with `kg` / `lb` axis labels and goal-aware 7-day calorie adherence bars.
- **Personalized Biometrics & Onboarding:** Calculates exact BMR and TDEE via the **Mifflin-St Jeor equation** across a 5-screen setup wizard (Welcome + 4 numbered steps) with Metric/Imperial & Macro Style selection.
- **Customizable Aesthetics & Themes:** Instant Light Frost and Deep Dark modes with 7 vibrant gradient accent themes.
- **Data Privacy & Portability:** Completely local persistence via `shared_preferences` with full JSON backup export & restore (including custom foods, custom exercises, recipes & routines).

> ⚠️ **Security Note:** Do not store live Gemini or OpenRouter API keys in a public repository. Supply keys via `--dart-define` or user settings in Profile, and rotate any previously committed keys.

> 📖 **Full System Documentation:** For complete architectural specifications and deep-dive documentation, see [PROJECT_OVERVIEW.md](PROJECT_OVERVIEW.md).

---

## 🏗️ Architecture & Project Structure

```
lib/
├── main.dart                          # Root app entrypoint, MultiProvider, theme routing
├── core/
│   ├── adaptive_tdee.dart             # EMA weight-trend & adaptive surplus/deficit engine
│   ├── constants.dart                 # Color palettes, accent swatches, storage keys
│   ├── progress_evaluator.dart        # Goal-aware smart coaching feedback engine
│   ├── stats_calculator.dart          # Period calorie, macro, hydration, vitamin & strength stats
│   ├── theme.dart                     # Material 3 dynamic theme generator
│   └── utils.dart                     # Mifflin-St Jeor nutrition/water calculator & date helpers
├── data/
│   ├── exercise_database.dart         # 133 built-in exercises with METs, muscle groups & tips
│   ├── food_database.dart             # 79 built-in food items with macros (plus custom saved foods)
│   └── micronutrient_data.dart        # USDA-aligned vitamin & mineral data for all built-in foods
├── models/
│   ├── ai_message.dart                # Chat messages and suggested food vision options
│   ├── daily_log.dart                 # Daily food, workout, water & supplement aggregate entity
│   ├── exercise_definition.dart       # Exercise library metadata & MET burn calculator
│   ├── exercise_entry.dart            # Logged workout with sets, weight, reps, volume & 1RM
│   ├── food_entry.dart                # Logged food item with meal type, macros & micronutrients
│   ├── food_item.dart                 # Food database item entity
│   ├── micronutrients.dart            # 10 essential vitamins/minerals + supplement presets
│   ├── user_profile.dart              # Profile, units, macro preset, reminders & adaptive config
│   ├── weight_entry.dart              # Weight tracking history entry
│   ├── recipe.dart                      # Multi-ingredient saved recipes
│   └── workout_routine.dart             # Built-in & custom workout routine templates
├── providers/
│   ├── app_provider.dart              # Global app state, logs, profile, theme, persistence
│   └── ai_chat_provider.dart          # AI chat sessions, Gemini photo vision analyzer
├── services/
│   ├── ai_service.dart                # Google Gemini / OpenRouter connector (chat, vision, tips)
│   ├── notification_service.dart      # Scheduled local reminders (water, meals, weigh-in)
│   ├── open_food_facts_service.dart   # Barcode product lookup via Open Food Facts API
│   └── storage_service.dart           # SharedPreferences JSON persistence layer
└── screens/
    ├── home/
    │   ├── home_screen.dart           # Core daily dashboard view
    │   └── widgets/                   # Modular home cards (Ring, Macros, Water, Vitamins, Spark, Meals)
    ├── stats/
    │   ├── stats_screen.dart          # Adaptive card, weekly/trend charts, adherence & workouts
    │   └── widgets/                   # Period stats, macro donut, hydration, vitamins & strength cards
    ├── chat/
    │   └── ai_chat_screen.dart        # AI Nutritionist chatbot & camera photo analyzer
    ├── profile/
    │   └── profile_screen.dart        # Biometrics, units, macro presets, reminders & backups
    ├── onboarding/
    │   └── onboarding_screen.dart     # Welcome + 4-step interactive onboarding calculation flow
    ├── log/
    │   ├── add_food_modal.dart        # Foods & Scan, Recipes, and manual food logging modal
    │   ├── add_exercise_modal.dart    # 4-tab workout logger (Exercises, Routines, Cardio, + Custom)
    │   └── barcode_scanner_sheet.dart   # Live camera barcode scanner + Open Food Facts preview
    └── main_navigation_screen.dart    # Frosted bottom nav bar with Food & Dumbbell actions
```

---

## 🚀 How to Run & Build

### Prerequisites:
- **Flutter SDK:** `>= 3.29.0` (`Dart >= 3.8.0 < 4.0.0`, CI runs Flutter `3.50.3` / Dart `3.14.3` on `stable`)
- **Android SDK:** `minSdk 24`, `compileSdk 36`, Gradle `9.5.0`, AGP `9.3.1`, Kotlin `2.4.20`, core library desugaring enabled (Java 21 toolchain, bytecode target 17)
- **Android Studio / Xcode** for mobile emulation or deployment

### Running Locally:
```bash
# 1. Fetch dependencies
flutter pub get

# 2. Run on connected device or simulator
flutter run
```

### Building Release APK:
```bash
flutter build apk --release
```

### Continuous Integration (CI):
The repository contains `.github/workflows/build_pipeline.yml` which runs `flutter analyze --no-fatal-warnings --no-fatal-infos`, executes unit tests (`flutter test`), compiles an unsigned Android Release APK, and uploads it as a build artifact on push.
