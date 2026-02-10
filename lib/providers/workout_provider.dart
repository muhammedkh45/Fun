import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/workout.dart';
import '../data/storage/hive_service.dart';
import '../data/repositories/workout_repository.dart';

final hiveServiceProvider = Provider<HiveService>((ref) {
  return HiveService.instance;
});

final workoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  final hiveService = ref.watch(hiveServiceProvider);
  return WorkoutRepository(hiveService);
});

final workoutsProvider = StateNotifierProvider<WorkoutsNotifier, List<Workout>>((ref) {
  final repository = ref.watch(workoutRepositoryProvider);
  return WorkoutsNotifier(repository);
});

class WorkoutsNotifier extends StateNotifier<List<Workout>> {
  final WorkoutRepository _repository;

  WorkoutsNotifier(this._repository) : super([]) {
    _loadWorkouts();
  }

  void _loadWorkouts() {
    state = _repository.getAll();
  }

  Future<void> addWorkout(Workout workout) async {
    await _repository.save(workout);
    _loadWorkouts();
  }

  Future<void> deleteWorkout(String id) async {
    await _repository.delete(id);
    _loadWorkouts();
  }

  void refresh() {
    _loadWorkouts();
  }
}

