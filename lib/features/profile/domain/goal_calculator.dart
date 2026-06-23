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
