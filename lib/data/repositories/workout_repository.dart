import '../models/workout.dart';
import '../storage/hive_service.dart';

class WorkoutRepository {
  final HiveService _hiveService;

  WorkoutRepository(this._hiveService);

  List<Workout> getAll() {
    return _hiveService.getWorkouts()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Workout? getById(String id) {
    try {
      return _hiveService.getWorkouts().firstWhere((w) => w.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> save(Workout workout) async {
    await _hiveService.saveWorkout(workout);
  }

  Future<void> delete(String id) async {
    await _hiveService.deleteWorkout(id);
  }

  List<Workout> getByDateRange(DateTime start, DateTime end) {
    return _hiveService
        .getWorkouts()
        .where((w) => w.date.isAfter(start) && w.date.isBefore(end))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  int getTotalCount() {
    return _hiveService.getWorkouts().length;
  }

  int getTotalVolume() {
    return _hiveService.getWorkouts().fold<int>(0, (sum, workout) {
      return sum + workout.exercises.fold<int>(0, (exSum, exercise) {
        return exSum + exercise.sets.fold<int>(0, (setSum, set) {
          return setSum + (set.weight * set.reps).toInt();
        });
      });
    });
  }

  int getTotalDuration() {
    return _hiveService
        .getWorkouts()
        .fold<int>(0, (sum, workout) => sum + workout.durationSeconds);
  }
}
