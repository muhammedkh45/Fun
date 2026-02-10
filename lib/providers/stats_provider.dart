import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'workout_provider.dart';
import '../data/models/workout.dart';

// Calculated stats based on workouts
final statsProvider = Provider<WorkoutStats>((ref) {
  final workouts = ref.watch(workoutsProvider);
  return WorkoutStats.fromWorkouts(workouts);
});

class WorkoutStats {
  final int totalWorkouts;
  final int totalVolume;
  final int totalDuration;
  final int currentStreak;
  final String favoriteExercise;
  final int totalSets;
  final int totalExercises;
  final DateTime? lastWorkoutDate;

  WorkoutStats({
    required this.totalWorkouts,
    required this.totalVolume,
    required this.totalDuration,
    required this.currentStreak,
    required this.favoriteExercise,
    required this.totalSets,
    required this.totalExercises,
    this.lastWorkoutDate,
  });

  factory WorkoutStats.fromWorkouts(List<Workout> workouts) {
    if (workouts.isEmpty) {
      return WorkoutStats(
        totalWorkouts: 0,
        totalVolume: 0,
        totalDuration: 0,
        currentStreak: 0,
        favoriteExercise: 'None yet',
        totalSets: 0,
        totalExercises: 0,
      );
    }

    // Calculate total volume
    final totalVolume = workouts.fold<int>(0, (sum, workout) {
      return sum + workout.exercises.fold<int>(0, (exSum, exercise) {
        return exSum + exercise.sets.fold<int>(0, (setSum, set) {
          return setSum + (set.weight * set.reps).toInt();
        });
      });
    });

    // Calculate total duration
    final totalDuration = workouts.fold<int>(
      0,
      (sum, workout) => sum + workout.durationSeconds,
    );

    // Calculate total sets
    final totalSets = workouts.fold<int>(0, (sum, workout) {
      return sum + workout.exercises.fold<int>(0, (exSum, exercise) {
        return exSum + exercise.sets.length;
      });
    });

    // Calculate total exercises
    final totalExercises = workouts.fold<int>(0, (sum, workout) {
      return sum + workout.exercises.length;
    });

    // Calculate streak
    final streak = _calculateStreak(workouts);

    // Find favorite exercise
    final favoriteExercise = _findFavoriteExercise(workouts);

    return WorkoutStats(
      totalWorkouts: workouts.length,
      totalVolume: totalVolume,
      totalDuration: totalDuration,
      currentStreak: streak,
      favoriteExercise: favoriteExercise,
      totalSets: totalSets,
      totalExercises: totalExercises,
      lastWorkoutDate: workouts.first.date,
    );
  }

  static int _calculateStreak(List<Workout> workouts) {
    if (workouts.isEmpty) return 0;

    final dates = workouts
        .map((w) => DateTime(w.date.year, w.date.month, w.date.day))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    final today = DateTime.now();
    final currentDate = DateTime(today.year, today.month, today.day);

    int streak = 0;
    DateTime checkDate = currentDate;

    for (final date in dates) {
      final diff = checkDate.difference(date).inDays;
      if (diff == 0 || diff == 1) {
        streak++;
        checkDate = date;
      } else {
        break;
      }
    }

    return streak;
  }

  static String _findFavoriteExercise(List<Workout> workouts) {
    if (workouts.isEmpty) return 'None yet';

    final exerciseCounts = <String, int>{};
    for (final workout in workouts) {
      for (final exercise in workout.exercises) {
        exerciseCounts[exercise.name] = (exerciseCounts[exercise.name] ?? 0) + 1;
      }
    }

    if (exerciseCounts.isEmpty) return 'None yet';

    return exerciseCounts.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }

  // Helper getters
  String get formattedTotalVolume {
    if (totalVolume >= 1000) {
      return '${(totalVolume / 1000).round()}k';
    }
    return totalVolume.toString();
  }

  String get formattedTotalDuration {
    final hours = totalDuration ~/ 3600;
    if (hours > 0) {
      return '${hours}h';
    }
    final minutes = totalDuration ~/ 60;
    return '${minutes}m';
  }

  double get averageWorkoutDuration {
    if (totalWorkouts == 0) return 0;
    return totalDuration / totalWorkouts;
  }

  double get averageVolume {
    if (totalWorkouts == 0) return 0;
    return totalVolume / totalWorkouts;
  }
}
