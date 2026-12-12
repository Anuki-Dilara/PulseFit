enum FitnessGoalType { weeklyWorkoutCount, weeklyExerciseDuration }

class FitnessGoal {
  const FitnessGoal({
    required this.type,
    required this.title,
    required this.description,
    required this.targetValue,
    required this.currentValue,
    required this.unit,
  });

  final FitnessGoalType type;
  final String title;
  final String description;
  final int targetValue;
  final int currentValue;
  final String unit;
  //calculate progress as a value between 0 and 1
  double get progress {
    if (targetValue <= 0) return 0;
    return (currentValue / targetValue).clamp(0.0, 1.0).toDouble();
  }

  // Display goal completion as percentage
  int get progressPercentage {
    return (progress * 100).round();
  }

  // Ccheck the target achieved
  bool get isCompleted {
    return currentValue >= targetValue;
  }

  //calculate the remaining amount
  int get remainingValue {
    return (targetValue - currentValue).clamp(0, targetValue);
  }

  //display current progress against target
  String get progressLabel {
    return '$currentValue / $targetValue $unit';
  }
}
