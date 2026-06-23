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
