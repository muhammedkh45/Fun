import '../models/workout_session.dart';
import '../models/exercise.dart';
import '../models/exercise_set.dart';
import '../storage/hive_service.dart';

class SessionRepository {
  final HiveService _hiveService;

  SessionRepository(this._hiveService);

  WorkoutSession? getCurrent() {
    return _hiveService.getSession();
  }

  Future<void> save(WorkoutSession session) async {
    await _hiveService.saveSession(session);
  }

  Future<void> clear() async {
    await _hiveService.clearSession();
  }

  Exercise? getExerciseById(WorkoutSession session, String exerciseId) {
    try {
      return session.exercises.firstWhere((ex) => ex.id == exerciseId);
    } catch (e) {
      return null;
    }
  }

  WorkoutSession addExercise(WorkoutSession session, Exercise exercise) {
    return session.copyWith(
      exercises: [...session.exercises, exercise],
    );
  }

  WorkoutSession updateExercise(
    WorkoutSession session,
    String exerciseId,
    Exercise updatedExercise,
  ) {
    final exercises = session.exercises.map((ex) {
      return ex.id == exerciseId ? updatedExercise : ex;
    }).toList();

    return session.copyWith(exercises: exercises);
  }

  WorkoutSession addSet(
    WorkoutSession session,
    String exerciseId,
    ExerciseSet set,
  ) {
    final exercises = session.exercises.map((ex) {
      if (ex.id == exerciseId) {
        return ex.copyWith(sets: [...ex.sets, set]);
      }
      return ex;
    }).toList();

    return session.copyWith(exercises: exercises);
  }

  WorkoutSession toggleSetComplete(
    WorkoutSession session,
    String exerciseId,
    String setId,
  ) {
    final exercises = session.exercises.map((ex) {
      if (ex.id == exerciseId) {
        final sets = ex.sets.map((s) {
          return s.id == setId ? s.copyWith(isCompleted: !s.isCompleted) : s;
        }).toList();
        return ex.copyWith(sets: sets);
      }
      return ex;
    }).toList();

    return session.copyWith(exercises: exercises);
  }

  WorkoutSession deleteSet(
    WorkoutSession session,
    String exerciseId,
    String setId,
  ) {
    final exercises = session.exercises.map((ex) {
      if (ex.id == exerciseId) {
        final sets = ex.sets.where((s) => s.id != setId).toList();
        return ex.copyWith(sets: sets);
      }
      return ex;
    }).toList();

    return session.copyWith(exercises: exercises);
  }

  int getCurrentDuration(WorkoutSession session) {
    return DateTime.now().difference(session.startTime).inSeconds;
  }

  int getCompletedSetsCount(WorkoutSession session) {
    return session.exercises.fold<int>(0, (sum, exercise) {
      return sum + exercise.sets.where((s) => s.isCompleted).length;
    });
  }

  int getTotalSetsCount(WorkoutSession session) {
    return session.exercises.fold<int>(0, (sum, exercise) {
      return sum + exercise.sets.length;
    });
  }
}
