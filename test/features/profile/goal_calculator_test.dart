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
    expect(GoalCalculator.activityFactor(ActivityLevel.light), 1.375);
    expect(GoalCalculator.activityFactor(ActivityLevel.moderate), 1.55);
    expect(GoalCalculator.activityFactor(ActivityLevel.active), 1.725);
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

  test('цель на набор = профицит 10%', () {
    const bulk = GoalInput(
      sex: Sex.male,
      age: 30,
      heightCm: 180,
      weightKg: 80,
      activity: ActivityLevel.sedentary,
      goal: GoalType.gain,
    );
    expect(GoalCalculator.calculate(bulk).calories, 2350);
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
