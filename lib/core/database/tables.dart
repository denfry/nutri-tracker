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
