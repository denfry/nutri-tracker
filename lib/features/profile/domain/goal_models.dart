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
