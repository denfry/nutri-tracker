import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
