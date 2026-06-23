import 'package:drift/native.dart';
import 'package:drift/drift.dart' show Value;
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

    final row = await db.select(db.userProfiles).getSingle();
    expect(row.isDirty, isTrue);
  });

  test('повторный save перезаписывает единственный профиль', () async {
    await repo.save(input);
    await repo.save(input.copyWithWeight(90));
    final all = await db.select(db.userProfiles).get();
    expect(all, hasLength(1));
    final loaded = await repo.getProfile();
    expect(loaded!.input.weightKg, 90);
  });

  test('getProfile возвращает null для soft-deleted профиля', () async {
    await repo.save(input);
    await db.update(db.userProfiles).write(
      const UserProfilesCompanion(isDeleted: Value(true)),
    );
    expect(await repo.getProfile(), isNull);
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
