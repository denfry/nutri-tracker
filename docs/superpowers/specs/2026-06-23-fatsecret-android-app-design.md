# Design: Android Nutrition Tracking App (FatSecret Analogue)

Date: 2026-06-23
Status: approved (brainstorm complete, ready for the planning stage)

## 1. Overview and Goal

A mobile Android app (built with Flutter) for nutrition tracking modeled on
FatSecret, with a focus on the Russian market. Key capabilities: scanning
barcodes and "Chestny Znak (Честный знак)" codes to recognize products, searching
a product database, a food diary with calorie and macro (protein/fat/carbs)
counting, calculation of a personal target, and tracking of weight, water and
activity.

The app is offline-first: everything except lookups against the external product
database by barcode works without a network. Data is stored locally on the
device, but the data schema is designed so that cloud sync can be added later
without rework.

## 2. Technology Stack

- **Platform:** Android (Flutter / Dart). An iOS build may be added in the future.
- **State management:** Riverpod.
- **Local DB:** Drift (SQLite with type-safe queries and migrations).
- **Scanning:** `mobile_scanner` (built on ML Kit) — supports EAN-13/UPC-A
  (regular barcodes) and Data Matrix (Chestny Znak) with a single camera.
- **Navigation:** `go_router`.
- **Networking:** HTTP client (`dio` or `http`) for Open Food Facts.

## 3. MVP Scope

### Included in v1

Required core:
- Profile and calorie/macro target calculation.
- Product search in the local RU reference database.
- Barcode and Chestny Znak scanner → product from the local DB / Open Food Facts.
- Food diary: meals (breakfast/lunch/dinner/snack), adding servings.
- Daily summary: calories and macros eaten vs. target, progress rings.
- Adding a custom product manually (if none is found).

Extensions (confirmed for v1):
- Weight tracking + trend chart.
- Custom dishes/recipes (a combination of ingredients with automatic nutrition calculation).
- Water tracking.
- Activity/workout tracking (calories burned).

### Deliberately NOT in v1 (YAGNI)

Cloud sync and accounts (only groundwork in the data schema), social features, a
ready-made recipe catalog, import from other trackers, home screen widgets, an
iOS build. All of this comes as separate iterations after a working MVP.

## 4. Architecture

Feature-first + clean architecture. Each feature is isolated and consists of
three layers: `data` (repositories, data sources), `domain` (models and business
logic), `presentation` (screens and Riverpod providers). Modules are independent,
testable in isolation, and communicate through explicit interfaces.

Directory structure:

```
lib/
  main.dart
  app/            # router (go_router), theme, root widget
  core/
    database/     # Drift: tables + DAOs + migrations
    datasources/  # openfoodfacts_api, gtin_parser (Chestny Znak)
    sync/          # stubs/interfaces for future sync
    utils/ errors/
  features/
    profile/       # profile, target calculation
    dashboard/     # daily summary: macro rings, remaining calories
    diary/         # diary, meals
    foods/         # search, product card, custom product form
    scanner/       # camera, barcode + Chestny Znak
    dishes/        # custom dishes/recipes
    weight/        # weight + chart
    water/         # water
    activity/      # activity/workouts
  shared/          # reusable widgets, UI kit
assets/data/ru_foods_seed.*   # bundled RU product reference
test/
```

## 5. Data Model (Drift Tables)

Every table with user data gets the fields `id` (UUID), `updated_at`, `is_dirty`,
`is_deleted` — this is groundwork for future sync (see section 13).

- **`food_items`** — product catalog (nutrition per 100 g):
  `id, source (local | off | user), gtin (nullable), name, brand (nullable),
  kcal_100, protein_100, fat_100, carbs_100, default_serving_g`.
  Products found in Open Food Facts (`source = off`) are cached here, as are
  user-created ones (`source = user`).
- **`food_portions`** — named servings of a product:
  `id, food_id, label ("1 pc", "glass"), grams`.
- **`dishes`** — custom dishes/recipes: `id, name, total_grams (or servings)`.
- **`dish_ingredients`** — dish composition: `id, dish_id, food_id, grams`.
  A dish's nutrition is computed from its ingredients.
- **`diary_entries`** — diary records:
  `id, date, meal_type (breakfast | lunch | dinner | snack),
  food_id (nullable), dish_id (nullable), grams,
  snapshot_kcal, snapshot_protein, snapshot_fat, snapshot_carbs`.
  The nutrition snapshot is fixed at the time of the entry so that edits to a
  product do not change past diary entries.
- **`weight_entries`** — `id, date, weight_kg`.
- **`water_entries`** — `id, date, amount_ml`.
- **`activity_entries`** — `id, date, name, kcal_burned, duration_min`.
- **`user_profile`** — a single row:
  `id, sex, age (or birth_year), height_cm, weight_kg, activity_level,
  goal (lose | maintain | gain), target_weight_kg,
  calorie_goal, protein_goal, fat_goal, carbs_goal`.

## 6. Data Sources and Search

The product repository works as a cascade:

1. **Search by name** — local DB only (`food_items`): fast and offline. Includes
   the bundled RU reference + the OFF cache + user-created products.
2. **Search by GTIN (barcode/Chestny Znak):** local DB first → if not found, a
   barcode request to **Open Food Facts** → on success the result is cached in
   `food_items` (`source = off`) and no longer requires the network.
3. **Not found anywhere** → the "custom product" form with the GTIN pre-filled.

The bundled RU reference of basic products (for example, "buckwheat", "chicken
breast", "apple") ships as an asset (`assets/data/ru_foods_seed.*`) and is loaded
into Drift on first launch. A dataset with a clear license is needed (open
datasets based on Skurikhin's chemical composition tables); the specific source
and its license are verified at the planning stage (see section 14).

## 7. Scanning: Barcode + Chestny Znak

One camera (`mobile_scanner`), EAN-13/UPC-A and Data Matrix formats.

Flow:
1. The scanner screen continuously picks up codes.
2. Code type detection:
   - Regular barcode (EAN-13/UPC-A) → the value is the GTIN.
   - Chestny Znak (Data Matrix) → a GS1 string with separators (FNC1 / ASCII 29).
     The `gtin_parser` parser extracts application identifier `01` (GTIN-14,
     fixed length of 14 digits) and normalizes it (drops the leading zero down
     to EAN-13 when needed). The other fields of a CZ code (serial number `21`,
     crypto tail) are ignored for nutrition purposes.
3. GTIN lookup cascade (see section 6).
4. If not found → the "custom product" form with the GTIN filled in.
5. Product card → choose serving/weight → add to the selected diary meal.

## 8. Target Calculation and Daily Aggregation

**Calorie target (profile):** BMR by the Mifflin–St Jeor formula:
- men: `10·weight(kg) + 6.25·height(cm) − 5·age + 5`
- women: `10·weight(kg) + 6.25·height(cm) − 5·age − 161`

Then `TDEE = BMR · activity factor` (1.2 sedentary … 1.9 very high). By goal:
a deficit of ~15–20% (weight loss), TDEE (maintenance), a surplus (gain).
Default macro targets: protein ~1.6 g/kg, fat 25–30% of calories, the remainder
as carbs; values can be edited manually.

**Daily summary (dashboard):** progress rings — eaten vs. target for calories and
each macro. Calories burned through activity are optionally added to the daily
limit (behavior controlled by a setting).

## 9. Screens and User Flows

- **Onboarding / profile:** enter sex, age, height, weight, activity and goal →
  targets are calculated.
- **Dashboard (main):** date, macro rings, remaining calories, quick access to
  meals, water, weight.
- **Diary:** list of the day's meals, adding/deleting/editing servings.
- **Product search/add:** search bar, results, product card, scanner button,
  custom product form.
- **Scanner:** camera, recognition, transition to the card/form.
- **Dishes/recipes:** creating a dish from ingredients, adding a dish to the diary.
- **Weight:** weight entry, trend chart.
- **Water:** daily counter with a target.
- **Activity:** logging workouts and calories burned.

## 10. Error Handling and Offline

Offline-first: everything except requests to Open Food Facts works without a network.
- No network while scanning → a clear message + an offer to add the product
  manually (locally).
- Camera without permission → an explanation screen with a button to open settings.
- Code not recognized / invalid GTIN → a soft error + manual barcode entry as a
  fallback.
- OFF requests — with a timeout, without UI crashes, with a clear loading state.

## 11. Testing

TDD where justified. Coverage priorities:
- **Unit tests of pure logic:** target calculator (BMR/TDEE/macros), GTIN/Chestny
  Znak parser, daily aggregation. This is the heart of the logic — covered first.
- **Repository tests:** on in-memory Drift.
- **Widget tests** of key screens (dashboard, diary, search).

## 12. Build and Tooling (Windows), Risks

Building and running the APK on the machine requires: Flutter SDK, Android SDK +
platform tools (Android Studio or command-line tools), JDK, and a device/emulator.

**Risk/dependency:** network access in the agent environment is limited to an
allowlist of domains (pub.dev and Android dependency repositories are not on it),
so `flutter pub get` and Android dependency downloads may not work from the
sandbox. The actual build is done on the user's machine. The agent prepares the
code and configs; the tooling installation and build verification steps are
spelled out in the implementation plan. This is a dependency, not a design
blocker.

## 13. Groundwork for Sync

All user tables contain `id` (UUID), `updated_at`, `is_dirty`, `is_deleted`. The
write logic marks changed rows with `is_dirty = true`. Interfaces (for example,
`SyncService`) are placed in `core/sync/`, without an implementation for now.
This allows adding a cloud (Supabase/Firebase) and two-way last-write-wins sync
later without migrating existing data.

## 14. Open Questions / To Check at the Planning Stage

- The specific source and license of the RU dataset of basic products (based on
  Skurikhin / open datasets). Protected data from "Kalorizator"/health-diet must
  not be used directly.
- The exact format and edge cases of the Chestny Znak Data Matrix string (FNC1
  separators, presence of a leading zero, non-standard product groups) — pin
  down with tests on real code samples.
- Open Food Facts API terms of use (attribution, limits).
- (Later, outside the MVP) the possibility of connecting the National Catalog /
  FatSecret API.
