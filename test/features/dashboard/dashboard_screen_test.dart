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
    GoRoute(path: '/', builder: (ctx, st) => const DashboardScreen()),
    GoRoute(
        path: '/profile',
        builder: (ctx, st) => const Scaffold(body: Text('profile-stub'))),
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
