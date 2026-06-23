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
