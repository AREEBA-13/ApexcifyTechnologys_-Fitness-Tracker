class DailyGoal {
  final int steps;
  final int calories;
  final int workouts;
  final int water;

  DailyGoal({
    required this.steps,
    required this.calories,
    required this.workouts,
    required this.water,
  });

  Map<String, dynamic> toMap() {
    return {
      'steps': steps,
      'calories': calories,
      'workouts': workouts,
      'water': water,
    };
  }

  factory DailyGoal.fromMap(Map<String, dynamic> map) {
    return DailyGoal(
      steps: map['steps']?.toInt() ?? 10000,
      calories: map['calories']?.toInt() ?? 500,
      workouts: map['workouts']?.toInt() ?? 1,
      water: map['water']?.toInt() ?? 2000,
    );
  }
}
