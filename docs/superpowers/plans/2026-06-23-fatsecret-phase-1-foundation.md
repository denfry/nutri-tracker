# FatSecret-аналог — Phase 1: Каркас + БД + Профиль/Цель + Dashboard — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Собрать каркас Flutter-приложения с локальной БД (Drift), вводом профиля, расчётом персональной цели по калориям/БЖУ и главным экраном, показывающим цель против съеденного (пока 0).

**Architecture:** Feature-first + чистая архитектура (data / domain / presentation). Состояние — Riverpod. Хранилище — Drift (SQLite) со всеми таблицами схемы v1, заданными сразу (чтобы миграции были стабильны при добавлении фич в следующих фазах). Чистая бизнес-логика (расчёт цели) изолирована и покрыта тестами.

**Tech Stack:** Flutter, Dart, flutter_riverpod, drift + drift_flutter, go_router, uuid, intl.

## Global Constraints

- Платформа: Android, фреймворк Flutter (Dart). Код должен компилироваться без iOS-специфики.
- Управление состоянием: только Riverpod (`flutter_riverpod`). Без других менеджеров состояния.
- Локальная БД: Drift. Схема версии 1 содержит ВСЕ таблицы MVP (заданы в Task 3), даже если фича появится позже — это исключает миграции внутри MVP.
- Офлайн-first: ни одна функция Phase 1 не обращается к сети.
- Sync-задел: каждая таблица пользовательских данных имеет поля `id` (TEXT, UUID), `updatedAt` (DateTime), `isDirty` (bool, default false), `isDeleted` (bool, default false).
- Формула BMR — Миффлина–Сан Жеора (точные коэффициенты в Task 2).
- Язык интерфейса — русский (строки UI на русском).
- Тесты: чистая логика и репозитории покрываются обязательно; запуск `flutter test`.
- Сборка/тесты выполняются на машине разработчика (Flutter SDK + Android SDK + JDK). В песочнице агента сеть к pub.dev ограничена — `flutter pub get` и `flutter test` запускает разработчик локально.

---

## File Structure

Создаётся в Phase 1:

- `pubspec.yaml` — зависимости и метаданные пакета.
- `analysis_options.yaml` — линтер.
- `lib/main.dart` — точка входа, `ProviderScope`.
- `lib/app/app.dart` — корневой `MaterialApp.router`.
- `lib/app/router.dart` — конфигурация `go_router`.
- `lib/app/theme.dart` — тема приложения.
- `lib/core/database/tables.dart` — определения всех таблиц Drift.
- `lib/core/database/database.dart` — класс `AppDatabase` (`@DriftDatabase`).
- `lib/core/database/database.g.dart` — генерируется build_runner (не редактируется руками).
- `lib/core/database/database_provider.dart` — Riverpod-провайдер БД.
- `lib/core/utils/ids.dart` — генерация UUID.
- `lib/features/profile/domain/goal_models.dart` — `Sex`, `ActivityLevel`, `GoalType`, `GoalInput`, `NutritionGoal`.
- `lib/features/profile/domain/goal_calculator.dart` — чистый калькулятор цели.
- `lib/features/profile/domain/profile.dart` — модель `Profile`.
- `lib/features/profile/data/profile_repository.dart` — репозиторий профиля (Drift).
- `lib/features/profile/presentation/profile_providers.dart` — провайдеры профиля.
- `lib/features/profile/presentation/profile_screen.dart` — экран онбординга/редактирования.
- `lib/features/dashboard/presentation/dashboard_providers.dart` — провайдеры главного экрана.
- `lib/features/dashboard/presentation/dashboard_screen.dart` — главный экран.
- `lib/shared/widgets/macro_ring.dart` — виджет прогресс-кольца.
- `test/features/profile/goal_calculator_test.dart`
- `test/features/profile/profile_repository_test.dart`
- `test/core/database/database_test.dart`
- `test/features/dashboard/dashboard_screen_test.dart`

---

## Task 1: Каркас проекта и зависимости

**Files:**
- Create: `pubspec.yaml`
- Create: `analysis_options.yaml`
- Create: `lib/main.dart`
- Create: `test/smoke_test.dart`

**Interfaces:**
- Consumes: ничего.
- Produces: рабочий Flutter-проект, на котором проходит `flutter test`.

- [ ] **Step 1: Сгенерировать каркас Flutter-проекта**

Run:
```bash
flutter create --org ru.fatsecret --project-name nutri_tracker --platforms=android .
```
Expected: создаётся стандартная структура Flutter в текущей папке (`lib/`, `android/`, `pubspec.yaml`).

- [ ] **Step 2: Заменить `pubspec.yaml` на проектный**

Полное содержимое `pubspec.yaml`:
```yaml
name: nutri_tracker
description: Трекер питания со сканером штрихкодов и Честного знака.
publish_to: 'none'
version: 0.1.0+1

environment:
  sdk: ^3.5.0
  flutter: ">=3.24.0"

dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^2.5.1
  drift: ^2.20.0
  drift_flutter: ^0.2.0
  go_router: ^14.2.0
  uuid: ^4.4.0
  intl: ^0.19.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
  drift_dev: ^2.20.0
  build_runner: ^2.4.11

flutter:
  uses-material-design: true
  assets:
    - assets/data/
```

- [ ] **Step 3: Заменить `analysis_options.yaml`**

Полное содержимое:
```yaml
include: package:flutter_lints/flutter.yaml

analyzer:
  exclude:
    - "**/*.g.dart"

linter:
  rules:
    prefer_const_constructors: true
    avoid_print: true
```

- [ ] **Step 4: Создать каталог ассетов (заглушка, чтобы сборка не падала)**

Run:
```bash
mkdir -p assets/data && printf '[]' > assets/data/ru_foods_seed.json
```
Expected: появляется `assets/data/ru_foods_seed.json` с пустым массивом (реальные данные — Phase 2).

- [ ] **Step 5: Заменить `lib/main.dart` на минимальный**

Полное содержимое `lib/main.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(const ProviderScope(child: _Bootstrap()));
}

class _Bootstrap extends StatelessWidget {
  const _Bootstrap();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(body: Center(child: Text('NutriTracker'))),
    );
  }
}
```

- [ ] **Step 6: Написать smoke-тест**

Полное содержимое `test/smoke_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('toolchain works', () {
    expect(1 + 1, 2);
  });
}
```

- [ ] **Step 7: Установить зависимости и запустить тест**

Run:
```bash
flutter pub get
flutter test test/smoke_test.dart
```
Expected: `flutter pub get` успешно; тест PASS (`All tests passed!`).

- [ ] **Step 8: Commit**

```bash
git add pubspec.yaml analysis_options.yaml lib/main.dart test/smoke_test.dart assets/ android/ .gitignore
git commit -m "chore: каркас Flutter-проекта и зависимости"
```

---

## Task 2: Калькулятор цели (чистая логика, TDD)

**Files:**
- Create: `lib/features/profile/domain/goal_models.dart`
- Create: `lib/features/profile/domain/goal_calculator.dart`
- Test: `test/features/profile/goal_calculator_test.dart`

**Interfaces:**
- Consumes: ничего.
- Produces:
  - `enum Sex { male, female }`
  - `enum ActivityLevel { sedentary, light, moderate, active, veryActive }`
  - `enum GoalType { lose, maintain, gain }`
  - `class GoalInput { final Sex sex; final int age; final double heightCm; final double weightKg; final ActivityLevel activity; final GoalType goal; const GoalInput({required ...}); }`
  - `class NutritionGoal { final int calories; final int proteinG; final int fatG; final int carbsG; const NutritionGoal({required ...}); }`
  - `class GoalCalculator { static double bmr(GoalInput i); static double activityFactor(ActivityLevel a); static double tdee(GoalInput i); static NutritionGoal calculate(GoalInput i); }`

- [ ] **Step 1: Создать модели**

Полное содержимое `lib/features/profile/domain/goal_models.dart`:
```dart
enum Sex { male, female }

enum ActivityLevel { sedentary, light, moderate, active, veryActive }

enum GoalType { lose, maintain, gain }

class GoalInput {
  final Sex sex;
  final int age;
  final double heightCm;
  final double weightKg;
  final ActivityLevel activity;
  final GoalType goal;

  const GoalInput({
    required this.sex,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.activity,
    required this.goal,
  });
}

class NutritionGoal {
  final int calories;
  final int proteinG;
  final int fatG;
  final int carbsG;

  const NutritionGoal({
    required this.calories,
    required this.proteinG,
    required this.fatG,
    required this.carbsG,
  });
}
```

- [ ] **Step 2: Написать падающие тесты калькулятора**

Полное содержимое `test/features/profile/goal_calculator_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:nutri_tracker/features/profile/domain/goal_models.dart';
import 'package:nutri_tracker/features/profile/domain/goal_calculator.dart';

void main() {
  const male = GoalInput(
    sex: Sex.male,
    age: 30,
    heightCm: 180,
    weightKg: 80,
    activity: ActivityLevel.sedentary,
    goal: GoalType.maintain,
  );

  const female = GoalInput(
    sex: Sex.female,
    age: 30,
    heightCm: 180,
    weightKg: 80,
    activity: ActivityLevel.sedentary,
    goal: GoalType.maintain,
  );

  test('BMR по Миффлину для мужчины', () {
    // 10*80 + 6.25*180 - 5*30 + 5 = 1780
    expect(GoalCalculator.bmr(male), closeTo(1780, 0.001));
  });

  test('BMR по Миффлину для женщины', () {
    // 10*80 + 6.25*180 - 5*30 - 161 = 1614
    expect(GoalCalculator.bmr(female), closeTo(1614, 0.001));
  });

  test('коэффициенты активности', () {
    expect(GoalCalculator.activityFactor(ActivityLevel.sedentary), 1.2);
    expect(GoalCalculator.activityFactor(ActivityLevel.veryActive), 1.9);
  });

  test('TDEE = BMR * фактор активности', () {
    // 1780 * 1.2 = 2136
    expect(GoalCalculator.tdee(male), closeTo(2136, 0.001));
  });

  test('цель на поддержание = TDEE по калориям', () {
    final g = GoalCalculator.calculate(male);
    expect(g.calories, 2136);
  });

  test('цель на похудение = дефицит 20%', () {
    const cut = GoalInput(
      sex: Sex.male,
      age: 30,
      heightCm: 180,
      weightKg: 80,
      activity: ActivityLevel.sedentary,
      goal: GoalType.lose,
    );
    // 2136 * 0.8 = 1708.8 -> 1709
    expect(GoalCalculator.calculate(cut).calories, 1709);
  });

  test('макросы: белок 1.6 г/кг, жиры 27.5% калорий, остальное углеводы', () {
    final g = GoalCalculator.calculate(male);
    // белок: 1.6*80 = 128
    expect(g.proteinG, 128);
    // жиры: (2136*0.275)/9 = 65.26... -> 65
    expect(g.fatG, 65);
    // углеводы: (2136 - 128*4 - 65*9)/4 = (2136 - 512 - 585)/4 = 1039/4 = 259.75 -> 260
    expect(g.carbsG, 260);
  });
}
```

- [ ] **Step 3: Запустить тесты — убедиться, что падают**

Run: `flutter test test/features/profile/goal_calculator_test.dart`
Expected: FAIL (Target of URI doesn't exist: goal_calculator.dart / GoalCalculator не определён).

- [ ] **Step 4: Реализовать калькулятор**

Полное содержимое `lib/features/profile/domain/goal_calculator.dart`:
```dart
import 'goal_models.dart';

class GoalCalculator {
  static double bmr(GoalInput i) {
    final base = 10 * i.weightKg + 6.25 * i.heightCm - 5 * i.age;
    return i.sex == Sex.male ? base + 5 : base - 161;
  }

  static double activityFactor(ActivityLevel a) {
    switch (a) {
      case ActivityLevel.sedentary:
        return 1.2;
      case ActivityLevel.light:
        return 1.375;
      case ActivityLevel.moderate:
        return 1.55;
      case ActivityLevel.active:
        return 1.725;
      case ActivityLevel.veryActive:
        return 1.9;
    }
  }

  static double tdee(GoalInput i) => bmr(i) * activityFactor(i.activity);

  static NutritionGoal calculate(GoalInput i) {
    final tdeeValue = tdee(i);
    final calories = switch (i.goal) {
      GoalType.lose => tdeeValue * 0.8,
      GoalType.maintain => tdeeValue,
      GoalType.gain => tdeeValue * 1.1,
    };

    final proteinG = (1.6 * i.weightKg).round();
    final fatG = (calories * 0.275 / 9).round();
    final remainingKcal = calories - proteinG * 4 - fatG * 9;
    final carbsG = (remainingKcal / 4).round().clamp(0, 100000);

    return NutritionGoal(
      calories: calories.round(),
      proteinG: proteinG,
      fatG: fatG,
      carbsG: carbsG,
    );
  }
}
```

- [ ] **Step 5: Запустить тесты — убедиться, что проходят**

Run: `flutter test test/features/profile/goal_calculator_test.dart`
Expected: PASS (все 7 тестов).

- [ ] **Step 6: Commit**

```bash
git add lib/features/profile/domain/ test/features/profile/goal_calculator_test.dart
git commit -m "feat: калькулятор цели по калориям и БЖУ (Миффлин-Сан Жеор)"
```

---

## Task 3: Схема БД (Drift, все таблицы v1)

**Files:**
- Create: `lib/core/database/tables.dart`
- Create: `lib/core/database/database.dart`
- Create: `lib/core/utils/ids.dart`
- Test: `test/core/database/database_test.dart`

**Interfaces:**
- Consumes: ничего.
- Produces:
  - Таблицы: `FoodItems, FoodPortions, Dishes, DishIngredients, DiaryEntries, WeightEntries, WaterEntries, ActivityEntries, UserProfiles`.
  - `class AppDatabase extends _$AppDatabase { AppDatabase([QueryExecutor? e]); int get schemaVersion; }` — конструктор принимает опциональный `QueryExecutor` (для in-memory тестов).
  - `String newId()` в `ids.dart` — генерация UUID v4.

- [ ] **Step 1: Создать генератор id**

Полное содержимое `lib/core/utils/ids.dart`:
```dart
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

String newId() => _uuid.v4();
```

- [ ] **Step 2: Создать определения таблиц**

Полное содержимое `lib/core/database/tables.dart`:
```dart
import 'package:drift/drift.dart';

// --- Каталог продуктов ---
class FoodItems extends Table {
  TextColumn get id => text()();
  TextColumn get source => text()(); // 'local' | 'off' | 'user'
  TextColumn get gtin => text().nullable()();
  TextColumn get name => text()();
  TextColumn get brand => text().nullable()();
  RealColumn get kcal100 => real()();
  RealColumn get protein100 => real()();
  RealColumn get fat100 => real()();
  RealColumn get carbs100 => real()();
  RealColumn get defaultServingG => real().withDefault(const Constant(100))();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get isDirty => boolean().withDefault(const Constant(false))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class FoodPortions extends Table {
  TextColumn get id => text()();
  TextColumn get foodId => text()();
  TextColumn get label => text()();
  RealColumn get grams => real()();

  @override
  Set<Column> get primaryKey => {id};
}

// --- Свои блюда/рецепты ---
class Dishes extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get isDirty => boolean().withDefault(const Constant(false))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class DishIngredients extends Table {
  TextColumn get id => text()();
  TextColumn get dishId => text()();
  TextColumn get foodId => text()();
  RealColumn get grams => real()();

  @override
  Set<Column> get primaryKey => {id};
}

// --- Дневник ---
class DiaryEntries extends Table {
  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()(); // дата приёма (без времени)
  TextColumn get mealType => text()(); // breakfast|lunch|dinner|snack
  TextColumn get foodId => text().nullable()();
  TextColumn get dishId => text().nullable()();
  RealColumn get grams => real()();
  RealColumn get snapshotKcal => real()();
  RealColumn get snapshotProtein => real()();
  RealColumn get snapshotFat => real()();
  RealColumn get snapshotCarbs => real()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get isDirty => boolean().withDefault(const Constant(false))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// --- Вес/вода/активность ---
class WeightEntries extends Table {
  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()();
  RealColumn get weightKg => real()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get isDirty => boolean().withDefault(const Constant(false))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class WaterEntries extends Table {
  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()();
  IntColumn get amountMl => integer()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get isDirty => boolean().withDefault(const Constant(false))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class ActivityEntries extends Table {
  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get name => text()();
  IntColumn get kcalBurned => integer()();
  IntColumn get durationMin => integer().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get isDirty => boolean().withDefault(const Constant(false))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// --- Профиль (одна строка, id = 'me') ---
class UserProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get sex => text()();
  IntColumn get age => integer()();
  RealColumn get heightCm => real()();
  RealColumn get weightKg => real()();
  TextColumn get activityLevel => text()();
  TextColumn get goalType => text()();
  RealColumn get targetWeightKg => real().nullable()();
  IntColumn get calorieGoal => integer()();
  IntColumn get proteinGoal => integer()();
  IntColumn get fatGoal => integer()();
  IntColumn get carbsGoal => integer()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get isDirty => boolean().withDefault(const Constant(false))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
```

- [ ] **Step 3: Создать класс базы**

Полное содержимое `lib/core/database/database.dart`:
```dart
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    FoodItems,
    FoodPortions,
    Dishes,
    DishIngredients,
    DiaryEntries,
    WeightEntries,
    WaterEntries,
    ActivityEntries,
    UserProfiles,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'nutri_tracker'));

  @override
  int get schemaVersion => 1;
}
```

- [ ] **Step 4: Сгенерировать код Drift**

Run (на этой машине обычный `dart run build_runner build` падает на AOT-компиляции — нужен флаг `--force-jit`; и dart должен быть из Flutter SDK, т.к. системный `dart` на PATH старее SDK-ограничения `^3.10.3`):
```bash
C:/flutter/bin/dart run build_runner build --force-jit --delete-conflicting-outputs
```
Expected: создаётся `lib/core/database/database.g.dart`, сборка без ошибок. `database.g.dart` коммитится как исходник.

- [ ] **Step 5: Написать тест БД (in-memory)**

Полное содержимое `test/core/database/database_test.dart`:
```dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutri_tracker/core/database/database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('пустая БД: профиль отсутствует', () async {
    final profiles = await db.select(db.userProfiles).get();
    expect(profiles, isEmpty);
  });

  test('вставка и чтение продукта', () async {
    await db.into(db.foodItems).insert(
          FoodItemsCompanion.insert(
            id: 'f1',
            source: 'local',
            name: 'Гречка',
            kcal100: 343,
            protein100: 13,
            fat100: 3.4,
            carbs100: 62,
            updatedAt: DateTime(2026, 1, 1),
          ),
        );
    final rows = await db.select(db.foodItems).get();
    expect(rows, hasLength(1));
    expect(rows.first.name, 'Гречка');
  });
}
```

- [ ] **Step 6: Запустить тест БД**

Run: `flutter test test/core/database/database_test.dart`
Expected: PASS (оба теста).

- [ ] **Step 7: Commit**

```bash
git add lib/core/database/ lib/core/utils/ids.dart test/core/database/database_test.dart
git commit -m "feat: схема Drift со всеми таблицами MVP v1 и sync-полями"
```

---

## Task 4: Репозиторий профиля (Drift, TDD)

**Files:**
- Create: `lib/features/profile/domain/profile.dart`
- Create: `lib/features/profile/data/profile_repository.dart`
- Test: `test/features/profile/profile_repository_test.dart`

**Interfaces:**
- Consumes: `AppDatabase` (Task 3); `GoalInput`, `GoalType`, `Sex`, `ActivityLevel`, `NutritionGoal`, `GoalCalculator` (Task 2); `newId` не нужен (профиль с фиксированным id `'me'`).
- Produces:
  - `class Profile { final GoalInput input; final double? targetWeightKg; final NutritionGoal goal; const Profile({required this.input, this.targetWeightKg, required this.goal}); }`
  - `class ProfileRepository { ProfileRepository(this._db); Future<Profile?> getProfile(); Future<Profile> save(GoalInput input, {double? targetWeightKg}); }`
    - `save` вычисляет `NutritionGoal` через `GoalCalculator.calculate`, записывает строку профиля (id `'me'`) и возвращает собранный `Profile`.

- [ ] **Step 1: Создать модель Profile**

Полное содержимое `lib/features/profile/domain/profile.dart`:
```dart
import 'goal_models.dart';

class Profile {
  final GoalInput input;
  final double? targetWeightKg;
  final NutritionGoal goal;

  const Profile({
    required this.input,
    this.targetWeightKg,
    required this.goal,
  });
}
```

- [ ] **Step 2: Написать падающие тесты репозитория**

Полное содержимое `test/features/profile/profile_repository_test.dart`:
```dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutri_tracker/core/database/database.dart';
import 'package:nutri_tracker/features/profile/data/profile_repository.dart';
import 'package:nutri_tracker/features/profile/domain/goal_models.dart';

void main() {
  late AppDatabase db;
  late ProfileRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = ProfileRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  const input = GoalInput(
    sex: Sex.male,
    age: 30,
    heightCm: 180,
    weightKg: 80,
    activity: ActivityLevel.sedentary,
    goal: GoalType.maintain,
  );

  test('getProfile возвращает null, если профиля нет', () async {
    expect(await repo.getProfile(), isNull);
  });

  test('save вычисляет цель и сохраняет профиль', () async {
    final saved = await repo.save(input, targetWeightKg: 75);
    expect(saved.goal.calories, 2136);
    expect(saved.targetWeightKg, 75);

    final loaded = await repo.getProfile();
    expect(loaded, isNotNull);
    expect(loaded!.input.age, 30);
    expect(loaded.input.sex, Sex.male);
    expect(loaded.goal.proteinG, 128);
  });

  test('повторный save перезаписывает единственный профиль', () async {
    await repo.save(input);
    await repo.save(input.copyWithWeight(90));
    final all = await db.select(db.userProfiles).get();
    expect(all, hasLength(1));
    final loaded = await repo.getProfile();
    expect(loaded!.input.weightKg, 90);
  });
}

extension on GoalInput {
  GoalInput copyWithWeight(double w) => GoalInput(
        sex: sex,
        age: age,
        heightCm: heightCm,
        weightKg: w,
        activity: activity,
        goal: goal,
      );
}
```

- [ ] **Step 3: Запустить тесты — убедиться, что падают**

Run: `flutter test test/features/profile/profile_repository_test.dart`
Expected: FAIL (ProfileRepository не определён).

- [ ] **Step 4: Реализовать репозиторий**

Полное содержимое `lib/features/profile/data/profile_repository.dart`:
```dart
import 'package:drift/drift.dart';

import '../../../core/database/database.dart';
import '../domain/goal_calculator.dart';
import '../domain/goal_models.dart';
import '../domain/profile.dart';

const _profileId = 'me';

class ProfileRepository {
  final AppDatabase _db;

  ProfileRepository(this._db);

  Future<Profile?> getProfile() async {
    final row = await (_db.select(_db.userProfiles)
          ..where((t) => t.id.equals(_profileId)))
        .getSingleOrNull();
    if (row == null || row.isDeleted) return null;
    return _rowToProfile(row);
  }

  Future<Profile> save(GoalInput input, {double? targetWeightKg}) async {
    final goal = GoalCalculator.calculate(input);
    final companion = UserProfilesCompanion.insert(
      id: _profileId,
      sex: input.sex.name,
      age: input.age,
      heightCm: input.heightCm,
      weightKg: input.weightKg,
      activityLevel: input.activity.name,
      goalType: input.goal.name,
      targetWeightKg: Value(targetWeightKg),
      calorieGoal: goal.calories,
      proteinGoal: goal.proteinG,
      fatGoal: goal.fatG,
      carbsGoal: goal.carbsG,
      updatedAt: DateTime.now(),
      isDirty: const Value(true),
    );
    await _db.into(_db.userProfiles).insertOnConflictUpdate(companion);
    return Profile(input: input, targetWeightKg: targetWeightKg, goal: goal);
  }

  Profile _rowToProfile(UserProfile row) {
    final input = GoalInput(
      sex: Sex.values.byName(row.sex),
      age: row.age,
      heightCm: row.heightCm,
      weightKg: row.weightKg,
      activity: ActivityLevel.values.byName(row.activityLevel),
      goal: GoalType.values.byName(row.goalType),
    );
    return Profile(
      input: input,
      targetWeightKg: row.targetWeightKg,
      goal: NutritionGoal(
        calories: row.calorieGoal,
        proteinG: row.proteinGoal,
        fatG: row.fatGoal,
        carbsG: row.carbsGoal,
      ),
    );
  }
}
```

- [ ] **Step 5: Запустить тесты — убедиться, что проходят**

Run: `flutter test test/features/profile/profile_repository_test.dart`
Expected: PASS (3 теста).

- [ ] **Step 6: Commit**

```bash
git add lib/features/profile/domain/profile.dart lib/features/profile/data/ test/features/profile/profile_repository_test.dart
git commit -m "feat: репозиторий профиля с расчётом и сохранением цели"
```

---

## Task 5: Оболочка приложения (тема, роутер, провайдер БД)

**Files:**
- Create: `lib/core/database/database_provider.dart`
- Create: `lib/app/theme.dart`
- Create: `lib/app/router.dart`
- Create: `lib/app/app.dart`
- Modify: `lib/main.dart`

**Interfaces:**
- Consumes: `AppDatabase` (Task 3).
- Produces:
  - `final databaseProvider = Provider<AppDatabase>(...)` — синглтон БД на время жизни приложения.
  - `final appRouterProvider = Provider<GoRouter>(...)` — маршруты `/` (dashboard) и `/profile`.
  - `class App extends ConsumerWidget` — `MaterialApp.router`.
  - `ThemeData buildAppTheme()`.

- [ ] **Step 1: Провайдер БД**

Полное содержимое `lib/core/database/database_provider.dart`:
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
```

- [ ] **Step 2: Тема**

Полное содержимое `lib/app/theme.dart`:
```dart
import 'package:flutter/material.dart';

ThemeData buildAppTheme() {
  return ThemeData(
    colorSchemeSeed: const Color(0xFF2E7D32),
    useMaterial3: true,
    brightness: Brightness.light,
  );
}
```

- [ ] **Step 3: Роутер**

Полное содержимое `lib/app/router.dart`:
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/profile/presentation/profile_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
  );
});
```

- [ ] **Step 4: Корневой виджет**

Полное содержимое `lib/app/app.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';
import 'theme.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'NutriTracker',
      theme: buildAppTheme(),
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
```

- [ ] **Step 5: Обновить точку входа**

Полное содержимое `lib/main.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

void main() {
  runApp(const ProviderScope(child: App()));
}
```

- [ ] **Step 6: Проверить компиляцию через анализатор**

Run: `flutter analyze`
Expected: ошибок нет. (Предупреждения о неиспользуемых импортах недопустимы — на этом шаге `DashboardScreen` и `ProfileScreen` ещё не существуют, поэтому шаг завершится ошибкой импорта — это ожидаемо; переходим к Task 6/7, которые создают эти экраны, и повторно прогоняем analyze в Task 7. Не коммитим до Task 6.)

> Примечание для исполнителя: Task 5, 6, 7 образуют один связный блок (оболочка + два экрана). Коммит — в конце Task 7, когда `flutter analyze` и виджет-тест зелёные.

---

## Task 6: Экран профиля (онбординг/редактирование)

**Files:**
- Create: `lib/features/profile/presentation/profile_providers.dart`
- Create: `lib/features/profile/presentation/profile_screen.dart`

**Interfaces:**
- Consumes: `databaseProvider` (Task 5); `ProfileRepository` (Task 4); `GoalInput` и enums (Task 2).
- Produces:
  - `final profileRepositoryProvider = Provider<ProfileRepository>(...)`
  - `final profileProvider = FutureProvider<Profile?>(...)` — текущий профиль.
  - `class ProfileScreen extends ConsumerStatefulWidget` — форма ввода и кнопка «Сохранить».

- [ ] **Step 1: Провайдеры профиля**

Полное содержимое `lib/features/profile/presentation/profile_providers.dart`:
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../data/profile_repository.dart';
import '../domain/profile.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(databaseProvider));
});

final profileProvider = FutureProvider<Profile?>((ref) {
  return ref.watch(profileRepositoryProvider).getProfile();
});
```

- [ ] **Step 2: Экран профиля**

Полное содержимое `lib/features/profile/presentation/profile_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/goal_models.dart';
import 'profile_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  Sex _sex = Sex.male;
  ActivityLevel _activity = ActivityLevel.moderate;
  GoalType _goal = GoalType.maintain;
  final _age = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();

  @override
  void dispose() {
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final input = GoalInput(
      sex: _sex,
      age: int.parse(_age.text),
      heightCm: double.parse(_height.text),
      weightKg: double.parse(_weight.text),
      activity: _activity,
      goal: _goal,
    );
    await ref.read(profileRepositoryProvider).save(input);
    ref.invalidate(profileProvider);
    if (mounted) context.go('/');
  }

  String? _num(String? v) =>
      (v == null || double.tryParse(v) == null) ? 'Введите число' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<Sex>(
              value: _sex,
              decoration: const InputDecoration(labelText: 'Пол'),
              items: const [
                DropdownMenuItem(value: Sex.male, child: Text('Мужской')),
                DropdownMenuItem(value: Sex.female, child: Text('Женский')),
              ],
              onChanged: (v) => setState(() => _sex = v!),
            ),
            TextFormField(
              controller: _age,
              decoration: const InputDecoration(labelText: 'Возраст'),
              keyboardType: TextInputType.number,
              validator: _num,
            ),
            TextFormField(
              controller: _height,
              decoration: const InputDecoration(labelText: 'Рост, см'),
              keyboardType: TextInputType.number,
              validator: _num,
            ),
            TextFormField(
              controller: _weight,
              decoration: const InputDecoration(labelText: 'Вес, кг'),
              keyboardType: TextInputType.number,
              validator: _num,
            ),
            DropdownButtonFormField<ActivityLevel>(
              value: _activity,
              decoration: const InputDecoration(labelText: 'Активность'),
              items: const [
                DropdownMenuItem(
                    value: ActivityLevel.sedentary, child: Text('Сидячая')),
                DropdownMenuItem(
                    value: ActivityLevel.light, child: Text('Лёгкая')),
                DropdownMenuItem(
                    value: ActivityLevel.moderate, child: Text('Средняя')),
                DropdownMenuItem(
                    value: ActivityLevel.active, child: Text('Высокая')),
                DropdownMenuItem(
                    value: ActivityLevel.veryActive,
                    child: Text('Очень высокая')),
              ],
              onChanged: (v) => setState(() => _activity = v!),
            ),
            DropdownButtonFormField<GoalType>(
              value: _goal,
              decoration: const InputDecoration(labelText: 'Цель'),
              items: const [
                DropdownMenuItem(
                    value: GoalType.lose, child: Text('Похудение')),
                DropdownMenuItem(
                    value: GoalType.maintain, child: Text('Поддержание')),
                DropdownMenuItem(value: GoalType.gain, child: Text('Набор')),
              ],
              onChanged: (v) => setState(() => _goal = v!),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }
}
```

> Коммит в конце Task 7.

---

## Task 7: Главный экран (Dashboard) с кольцами цели

**Files:**
- Create: `lib/shared/widgets/macro_ring.dart`
- Create: `lib/features/dashboard/presentation/dashboard_providers.dart`
- Create: `lib/features/dashboard/presentation/dashboard_screen.dart`
- Test: `test/features/dashboard/dashboard_screen_test.dart`

**Interfaces:**
- Consumes: `databaseProvider` (Task 5); `profileProvider`, `profileRepositoryProvider` (Task 6); `AppDatabase` таблица `diaryEntries` (Task 3).
- Produces:
  - `class DayTotals { final double kcal, protein, fat, carbs; const DayTotals(...); static const zero = DayTotals(...); }`
  - `final consumedTodayProvider = FutureProvider<DayTotals>(...)` — сумма снимков КБЖУ из `diaryEntries` за сегодня (пустой дневник → нули). Используется и в Phase 2.
  - `class DashboardScreen extends ConsumerWidget`.
  - `class MacroRing extends StatelessWidget { const MacroRing({required this.label, required this.value, required this.goal}); }`

- [ ] **Step 1: Виджет кольца**

Полное содержимое `lib/shared/widgets/macro_ring.dart`:
```dart
import 'package:flutter/material.dart';

class MacroRing extends StatelessWidget {
  final String label;
  final double value;
  final double goal;

  const MacroRing({
    super.key,
    required this.label,
    required this.value,
    required this.goal,
  });

  @override
  Widget build(BuildContext context) {
    final progress = goal <= 0 ? 0.0 : (value / goal).clamp(0.0, 1.0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 64,
          height: 64,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(value: progress, strokeWidth: 6),
              Text('${value.round()}'),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(label),
        Text('из ${goal.round()}',
            style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
```

- [ ] **Step 2: Провайдеры dashboard**

Полное содержимое `lib/features/dashboard/presentation/dashboard_providers.dart`:
```dart
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/database/database_provider.dart';

class DayTotals {
  final double kcal;
  final double protein;
  final double fat;
  final double carbs;

  const DayTotals({
    required this.kcal,
    required this.protein,
    required this.fat,
    required this.carbs,
  });

  static const zero = DayTotals(kcal: 0, protein: 0, fat: 0, carbs: 0);
}

final consumedTodayProvider = FutureProvider<DayTotals>((ref) async {
  final db = ref.watch(databaseProvider);
  final now = DateTime.now();
  final dayStart = DateTime(now.year, now.month, now.day);
  final dayEnd = dayStart.add(const Duration(days: 1));

  final rows = await (db.select(db.diaryEntries)
        ..where((t) =>
            t.isDeleted.equals(false) &
            t.date.isBiggerOrEqualValue(dayStart) &
            t.date.isSmallerThanValue(dayEnd)))
      .get();

  var kcal = 0.0, protein = 0.0, fat = 0.0, carbs = 0.0;
  for (final r in rows) {
    kcal += r.snapshotKcal;
    protein += r.snapshotProtein;
    fat += r.snapshotFat;
    carbs += r.snapshotCarbs;
  }
  return DayTotals(kcal: kcal, protein: protein, fat: fat, carbs: carbs);
});
```

- [ ] **Step 3: Главный экран**

Полное содержимое `lib/features/dashboard/presentation/dashboard_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/macro_ring.dart';
import '../../profile/presentation/profile_providers.dart';
import 'dashboard_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);
    final consumedAsync = ref.watch(consumedTodayProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Сегодня'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => context.go('/profile'),
          ),
        ],
      ),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Ошибка: $e')),
        data: (profile) {
          if (profile == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Заполните профиль, чтобы рассчитать цель'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.go('/profile'),
                    child: const Text('Заполнить профиль'),
                  ),
                ],
              ),
            );
          }
          final goal = profile.goal;
          final totals = consumedAsync.valueOrNull ?? DayTotals.zero;
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text('Калории',
                            style: Theme.of(context).textTheme.titleMedium),
                        Text(
                          '${totals.kcal.round()} / ${goal.calories} ккал',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    MacroRing(
                        label: 'Белки',
                        value: totals.protein,
                        goal: goal.proteinG.toDouble()),
                    MacroRing(
                        label: 'Жиры',
                        value: totals.fat,
                        goal: goal.fatG.toDouble()),
                    MacroRing(
                        label: 'Углеводы',
                        value: totals.carbs,
                        goal: goal.carbsG.toDouble()),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
```

- [ ] **Step 4: Виджет-тест главного экрана**

Полное содержимое `test/features/dashboard/dashboard_screen_test.dart`:
```dart
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nutri_tracker/core/database/database.dart';
import 'package:nutri_tracker/core/database/database_provider.dart';
import 'package:nutri_tracker/features/dashboard/presentation/dashboard_screen.dart';
import 'package:nutri_tracker/features/profile/data/profile_repository.dart';
import 'package:nutri_tracker/features/profile/domain/goal_models.dart';

Widget _wrap(AppDatabase db) {
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, __) => const DashboardScreen()),
    GoRoute(
        path: '/profile',
        builder: (_, __) => const Scaffold(body: Text('profile-stub'))),
  ]);
  return ProviderScope(
    overrides: [databaseProvider.overrideWithValue(db)],
    child: MaterialApp.router(routerConfig: router),
  );
}

void main() {
  testWidgets('без профиля показывает призыв заполнить', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(_wrap(db));
    await tester.pumpAndSettle();

    expect(find.text('Заполнить профиль'), findsOneWidget);
  });

  testWidgets('с профилем показывает цель по калориям', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await ProfileRepository(db).save(const GoalInput(
      sex: Sex.male,
      age: 30,
      heightCm: 180,
      weightKg: 80,
      activity: ActivityLevel.sedentary,
      goal: GoalType.maintain,
    ));

    await tester.pumpWidget(_wrap(db));
    await tester.pumpAndSettle();

    expect(find.textContaining('2136 ккал'), findsOneWidget);
  });
}
```

- [ ] **Step 5: Прогнать анализатор и все тесты**

Run:
```bash
flutter analyze
flutter test
```
Expected: `flutter analyze` — без ошибок; `flutter test` — все тесты PASS (smoke, goal_calculator, database, profile_repository, dashboard_screen).

- [ ] **Step 6: Commit (оболочка + профиль + dashboard)**

```bash
git add lib/ test/
git commit -m "feat: оболочка приложения, экран профиля и главный экран с целью"
```

---

## Self-Review

**1. Покрытие спеки (Phase 1 scope):**
- Профиль и расчёт цели (Миффлин) → Task 2 (логика), Task 4 (хранение), Task 6 (UI). ✓
- Локальная БД Drift со всеми таблицами и sync-полями → Task 3. ✓
- Итог дня против цели, кольца → Task 7. ✓
- Офлайн-first (никакой сети в Phase 1) → выполнено: ни одна задача не ходит в сеть. ✓
- Задел под синхронизацию (id/updatedAt/isDirty/isDeleted) → Task 3 на всех пользовательских таблицах. ✓
- Поиск, сканер, дневник-ввод, расширения — НЕ в Phase 1 (Phases 2–5). Зафиксировано в дорожной карте. ✓

**2. Проверка плейсхолдеров:** код приведён полностью в каждом шаге; «заглушка» ассета (`[]`) — намеренная и заполняется в Phase 2; `consumedTodayProvider` возвращает реальные нули из пустой таблицы (не плейсхолдер). Нет «TODO/добавьте обработку ошибок». ✓

**3. Согласованность типов:** `GoalInput`, `NutritionGoal`, `Profile`, `DayTotals`, `ProfileRepository.save/getProfile`, провайдеры (`databaseProvider`, `profileProvider`, `profileRepositoryProvider`, `consumedTodayProvider`), `MacroRing` — имена и сигнатуры совпадают между задачами, где используются. Сгенерированные Drift-классы (`UserProfilesCompanion`, `FoodItemsCompanion`, `UserProfile`) соответствуют таблицам Task 3. ✓
```
