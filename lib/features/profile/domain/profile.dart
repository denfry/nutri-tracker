import 'goal_models.dart';

class Profile {
  final GoalInput input;
  final double? targetWeightKg;
  final NutritionGoal goal;

  const Profile({
    required this.input,
    this.targetWeightKg,
    required this.goal,
  });
}
