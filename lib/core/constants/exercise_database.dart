import '../../data/models/exercise_category.dart';

class ExerciseDatabase {
  static const Map<ExerciseCategory, List<String>> exercises = {
    ExerciseCategory.chest: [
      'Bench Press',
      'Incline Press',
      'Dumbbell Flyes',
      'Push-ups',
      'Cable Flyes',
    ],
    ExerciseCategory.back: [
      'Deadlift',
      'Pull-ups',
      'Barbell Row',
      'Lat Pulldown',
      'Cable Row',
    ],
    ExerciseCategory.legs: [
      'Squat',
      'Leg Press',
      'Lunges',
      'Leg Curl',
      'Calf Raises',
    ],
    ExerciseCategory.shoulders: [
      'Overhead Press',
      'Lateral Raises',
      'Front Raises',
      'Rear Delt Flyes',
      'Arnold Press',
    ],
    ExerciseCategory.arms: [
      'Bicep Curls',
      'Tricep Dips',
      'Hammer Curls',
      'Skull Crushers',
      'Cable Curls',
    ],
    ExerciseCategory.cardio: [
      'Treadmill',
      'Rowing',
      'Bike',
      'Elliptical',
      'Stairs',
    ],
  };

  static List<String> getAllExercises() {
    return exercises.values.expand((list) => list).toList();
  }

  static List<String> getExercisesByCategory(ExerciseCategory category) {
    return exercises[category] ?? [];
  }

  static ExerciseCategory? getCategoryForExercise(String exerciseName) {
    for (final entry in exercises.entries) {
      if (entry.value.contains(exerciseName)) {
        return entry.key;
      }
    }
    return null;
  }
}
