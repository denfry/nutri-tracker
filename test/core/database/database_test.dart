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
