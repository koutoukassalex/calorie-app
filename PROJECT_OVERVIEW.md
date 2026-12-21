# 🥑 CaLtrack-AI — Complete System Overview & Feature Guide

> **Production-Grade AI-Powered Calorie, Macro, and Weight Loss Pace Tracker for Android & iOS**  
> *Built with Flutter • Material 3 • Google Gemini Vision & AI Coach • Offline-First Persistence*

---

## 📖 What is CaLtrack-AI?

**CaLtrack-AI** is a mobile health, nutrition, and body composition application designed to eliminate the friction of traditional calorie counting. 

Instead of tedious manual entry, CaLtrack-AI integrates **multimodal AI computer vision** to detect food from photos, calculates personalized energy expenditure using clinical **Mifflin-St Jeor biometrics**, allows users to choose **how fast they want to lose weight per week**, tracks daily progress with mood and energy indicators, and provides **intelligent coaching messages** that evaluate whether the user is on track, in a surplus, undereating, or in a temporary scale plateau.

---

## 🌟 Core Features & Modules

### 1. ⚡ Choose Your Weekly Loss Speed (Pace Selector)
Users have total control over their weight loss or muscle gain timeline:
* **Custom Pace Options**:
  * 🐢 **Relaxed:** `-0.25 kg / week` (mild `-275 kcal/day` deficit)
  * ⚡ **Standard (Recommended):** `-0.50 kg / week` (`-550 kcal/day` deficit)
  * 🔥 **Active:** `-0.75 kg / week` (`-825 kcal/day` deficit)
  * 🚀 **Aggressive:** `-1.00 kg / week` (`-1,100 kcal/day` deficit)
* **Interactive Fine-Tuning Slider:** Adjust anywhere from `0.10` to `1.50 kg / week` in `0.05 kg` increments.
* **Scientific Formula:** Grounded in energy balance:
  $$\text{Daily Deficit} = \frac{\text{Weekly Pace (kg)} \times 7,700\text{ kcal}}{7} = \text{Weekly Pace} \times 1,100\text{ kcal/day}$$
* **Metabolic Floor Protection:** Enforces minimum safe calorie intake ($1,200\text{ kcal}$ for females, $1,500\text{ kcal}$ for males) to prevent metabolic slowdown.
* **Goal Milestone Estimator:** Automatically projects the estimated number of weeks and exact target date to reach the user's goal weight.

---

### 2. 📝 Dedicated "Progress" Tab & Daily Logging Hub
The navigation bar features a dedicated **Progress** tab (`Icons.trending_up_rounded`) dedicated to body composition tracking:
* **Quick Progress Logger:**
  * One-tap weight entry with numeric stepper (`-0.1` and `+0.1 kg`).
  * Date picker to record today's weigh-in or backfill past dates.
  * **Daily Feeling & Energy Selector:**
    * 🚀 *High Energy*
    * 😊 *Great & Light*
    * ⚖️ *Consistent*
    * 🥱 *Fatigued / Sore*
    * 💧 *Water Retention / Bloated*
  * **Reflection Notes:** Log notes like *"Morning fasted weigh-in, post-leg day"*.
* **Weigh-in History List:** Chronological card list showing weigh-in date, body weight, goal-aware diff compared to previous weigh-in (e.g., `-0.4 kg` / `+0.4 kg`), feeling tag, notes, expandable full list, and delete capability. Backfilled past weigh-ins preserve your latest current weight.

---

### 3. 🧠 Smart Coaching Feedback Engine ("Doing Good or Not")
Powered by the intelligent `ProgressEvaluator` engine, the app actively assesses calorie adherence and weight velocity for **Lose Fat**, **Maintain**, and **Build Muscle** goals (ignoring partial days under 300 kcal):

| Status Badge | Condition | Coaching Feedback Message |
| :--- | :--- | :--- |
| 🟢 **On Track (Optimal)** | Lose: deficit near target; Maintain: within ±250 kcal of TDEE; Gain: lean surplus on target | Goal-specific positive feedback with projected target date for lose/gain goals |
| 🟡 **Needs Adjustment / Overshooting Surplus** | Lose: deficit too small; Maintain: drifting above/below TDEE; Gain: surplus too low or >400 kcal above target | Actionable adjustments tailored to the active goal |
| 🔵 **Eating Too Little** | Lose goal calories below safe floor or deficit $> 1,200\text{ kcal}$ | Warns against excessive deficit and suggests clean calorie additions |
| 🟣 **Plateau Notice** | Scale unchanged for $7+$ days despite deficit | Explains water retention and recommends hydration/sleep/waist tracking |
| 🏆 **Milestone Achieved** | Reached a 2.5 kg mark or 50%/98%+ goal (lose/gain) | Celebrates milestone discipline |
| ⚪ **Need More Data** | Fewer than 2 full days ($\ge 300\text{ kcal}$) logged this week | Prompts consistent meal logging |

---

### 4. 📊 Rich Statistics & Interactive Analytics
* **Adaptive TDEE & Smart Surplus/Deficit Engine:** Uses an EMA-smoothed weight trend (`AdaptiveTdeeEngine`) + food logs over 28 days to estimate real-world TDEE, applies body-weight-percentage pacing caps (`<= 1%/wk` & `<= 30% TDEE` cut; `<= 0.6% BW/wk` lean gain) and safe floors, and offers 1-tap target calibration.
* **Barcode Scanner & Open Food Facts Lookup:** Integrated `mobile_scanner` camera barcode scanning + manual UPC/EAN lookup via Open Food Facts (`OpenFoodFactsService`) returning macros and micronutrients, with 1-tap Save & Log.
* **Saved Multi-Ingredient Recipes & Copy Yesterday:** Create multi-serving recipes (`Recipe`) from built-in/custom ingredients, log fractional servings, or copy yesterday's meals / full day in 1 tap.
* **Floating Dumbbell Button, Routines & Rest Timer:** Purple dumbbell FAB + Home header shortcut open a 133-exercise library (`ExerciseDatabase`) and **Workout Routines** (Push / Pull / Legs / Full Body + Custom) with set-by-set **weight (`kg`/`lb`), reps, warmup sets, inline rest countdown timer (`60–180s`, `±15s`), previous-session auto-fill, volume, and Epley 1RM PRs**.
* **Global Units, Macro Presets & Daily Reminders:** App-wide **Metric (`kg • cm • ml`) / Imperial (`lb • in • fl oz`)** switch, 4 **Macro Diet Presets** (*Balanced*, *High Protein*, *Low Carb / Keto*, *Athletic Endurance*), and scheduled local reminders (`NotificationService`) for Hydration, Meals, and Morning Weigh-In.
* **Global Analytics Filter (`7D / 30D / 90D / ALL`):** Drives Adaptive Energy Card, Calorie & Energy Overview, Macro Distribution Donut Chart, Hydration Analytics, Vitamins & Minerals Analytics, Strength & Workouts Analytics (volume, muscle sets, top PRs), and Weight History (with Scale + EMA Trend + Goal lines).
* **Vitamins & Minerals System:** Tracks 10 nutrients (Vitamins A/C/D/E/B12, Folate, Iron, Calcium, Potassium, Fiber) across all 79 built-in foods (`micronutrient_data.dart`), manual entries, AI Vision estimates, and quick-log supplements on Home.
* **Upgraded Water System:** Weight-based daily target (`~35 ml/kg`), interactive tappable cup droplets, `-250/+250/+500/Custom ml` controls, and Undo on reset.
* **Goal Journey Milestone Tracker:**
  * Starting Weight $\rightarrow$ Current Weight $\rightarrow$ Goal Weight.
  * Animated progress bar with percentage complete and kilograms remaining.
* **Interactive Weight History Chart:**
  * Powered by `fl_chart` with smooth bezier curve interpolation.
  * Dashed horizontal green reference line for target goal weight.
  * Timeframe filter chips: **7D**, **30D**, **90D**, **ALL**.
* **Weekly Calorie Adherence Bar Chart:**
  * 7-day intake breakdown color-coded by adherence:
    * 🟢 Green: Within deficit target
    * 🟡 Amber: Borderline / near maintenance
    * 🔴 Red: Caloric surplus
* **Macronutrient Ratio Breakdown:**
  * Protein, Carbohydrate, and Fat intake averages vs daily gram targets.

---

### 5. 📸 Multimodal AI Food Scanner (Gemini Vision)
* Take a photo or upload an image of any meal.
* Google Gemini Flash (`gemini-2.5-flash` with model fallbacks) scans the visual components, estimates serving sizes (supports both `grams` and `portion` JSON fields), identifies macronutrients, and returns structured suggestions.
* Pick Breakfast, Lunch, Dinner, or Snacks directly on each card and log with 1 tap.

---

### 6. 🤖 Interactive AI Nutritionist Coach
* Context-grounded nutritional assistant with recent conversation history.
* Automatically incorporates the user's name, biometrics, target goals, calories eaten, burned energy, and recent chat turns into each prompt.
* Provides tailored meal suggestions, recipes, motivation, and a clear-chat action.

---

### 7. 🎨 Personalization & Aesthetics
* **Dynamic Material 3 UI:** Gradient cards, SweepGradient calorie ring, fluid animations, and clean contrast.
* **Dark Mode & Light Mode:** Seamless toggle.
* **7 Gradient Accent Palettes:** Emerald Aurora, Electric Cobalt, Cosmic Violet, Crimson Sunset, Sunset Amber, Mystic Teal, and Neon Fuchsia.
* **Auto-Sync Targets:** One-tap recalculation in Profile plus optional automatic recalculation whenever new weigh-ins are logged.
* **100% Offline-First:** Fast local storage via `shared_preferences` for profile, daily logs, weigh-ins, and custom foods with JSON export/import backup.

---

## 📂 Architecture & Directory Map

```
lib/
├── main.dart                           # App entry point, MultiProvider & Theme routing
├── core/
│   ├── adaptive_tdee.dart              # EMA weight trend & adaptive surplus/deficit engine
│   ├── constants.dart                  # Accent palettes, UI tokens, storage keys
│   ├── progress_evaluator.dart         # Smart coaching & progress feedback engine
│   ├── stats_calculator.dart           # Overall period calorie, macro, water, vitamin & strength stats
│   ├── theme.dart                      # Material 3 theme configurations
│   └── utils.dart                      # Mifflin-St Jeor equation, water goal & weekly pace math
├── data/
│   ├── exercise_database.dart          # 133 built-in exercises (strength, bodyweight & cardio)
│   ├── food_database.dart              # 79 built-in foods with calories & macros (plus custom saved foods)
│   └── micronutrient_data.dart         # Vitamin, mineral & fiber data for all built-in foods
├── models/
│   ├── ai_message.dart                 # AI chat messages & suggested food items
│   ├── daily_log.dart                  # Daily food diary, workouts, water & supplement aggregate
│   ├── exercise_definition.dart        # Exercise catalog model & MET estimator
│   ├── exercise_entry.dart             # Workout logging model with ExerciseSet (weight, reps, 1RM)
│   ├── food_entry.dart                 # Meal entry model with macros & micronutrients
│   ├── food_item.dart                  # Food database item model
│   ├── micronutrients.dart             # 10 essential vitamins/minerals & supplement presets
│   ├── recipe.dart                     # Multi-ingredient recipes & per-serving scaling
│   ├── user_profile.dart               # User biometrics, units, macro presets & reminders
│   ├── weight_entry.dart               # Weigh-in entry with mood & reflection notes
│   └── workout_routine.dart            # Built-in Push/Pull/Legs/Full-Body & custom routines
├── providers/
│   ├── app_provider.dart               # Global app state, logging methods, persistence
│   └── ai_chat_provider.dart           # AI chat state & Gemini vision photo analyzer
├── screens/
│   ├── main_navigation_screen.dart     # Bottom navigation, quick-add sheet & dumbbell FAB
│   ├── home/
│   │   └── home_screen.dart            # Calorie ring, budget math, macros, water, vitamins, copy
│   ├── stats/
│   │   └── stats_screen.dart           # Progress Hub: adaptive TDEE, overall stats, charts
│   ├── chat/
│   │   └── ai_chat_screen.dart         # AI Nutritionist Coach chat interface
│   ├── profile/
│   │   └── profile_screen.dart         # Pace slider, units, macro presets, reminders, backup
│   ├── onboarding/
│   │   └── onboarding_screen.dart      # Welcome + 4-step wizard with units & macro style
│   └── log/
│       ├── add_food_modal.dart         # Food search, barcode scan, recipes & manual entry
│       ├── add_exercise_modal.dart     # 133+ exercise library, routines, sets/reps & timer
│       └── barcode_scanner_sheet.dart  # Camera & manual barcode scanner
└── services/
    ├── ai_service.dart                 # Gemini API & OpenRouter fallback integration
    ├── notification_service.dart       # Scheduled daily local reminders
    ├── open_food_facts_service.dart    # Barcode nutrition & micronutrient lookup
    └── storage_service.dart            # Local persistence & JSON export/import
```

---

## 🛠️ GitHub Actions Build & Release

The repository includes an automated CI/CD pipeline at `.github/workflows/build_pipeline.yml`:
* Automatically runs on pushes to `main`.
* Sets up Java 17, Flutter stable, and Android SDK build tools.
* Runs `flutter analyze --no-fatal-warnings --no-fatal-infos` and `flutter test`.
* Compiles release-mode APK and produces `caltrack-ai-android-apk`.
