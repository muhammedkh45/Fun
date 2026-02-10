import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/workout_session.dart';
import '../data/models/exercise.dart';
import '../data/models/exercise_set.dart';
import '../data/storage/hive_service.dart';
import '../data/repositories/session_repository.dart';

final hiveServiceProvider = Provider<HiveService>((ref) {
  return HiveService.instance;
});

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  final hiveService = ref.watch(hiveServiceProvider);
  return SessionRepository(hiveService);
});

final sessionProvider = StateNotifierProvider<SessionNotifier, WorkoutSession?>((ref) {
  final repository = ref.read(sessionRepositoryProvider);
  return SessionNotifier(repository);
});

class SessionNotifier extends StateNotifier<WorkoutSession?> {
  final SessionRepository _repository;

  SessionNotifier(this._repository) : super(null) {
    _loadSession();
  }

  void _loadSession() {
    state = _repository.getCurrent();
  }

  Future<void> startSession() async {
    final session = WorkoutSession(
      startTime: DateTime.now(),
      exercises: [],
      isActive: true,
    );
    await _repository.save(session);
    state = session;
  }

  Future<void> addExercise(Exercise exercise) async {
    if (state == null) return;
    
    final updatedSession = _repository.addExercise(state!, exercise);
    await _repository.save(updatedSession);
    state = updatedSession;
  }

  Future<void> updateExercise(String exerciseId, Exercise updatedExercise) async {
    if (state == null) return;
    
    final updatedSession = _repository.updateExercise(state!, exerciseId, updatedExercise);
    await _repository.save(updatedSession);
    state = updatedSession;
  }

  Future<void> addSet(String exerciseId, ExerciseSet set) async {
    if (state == null) return;
    
    final updatedSession = _repository.addSet(state!, exerciseId, set);
    await _repository.save(updatedSession);
    state = updatedSession;
  }

  Future<void> toggleSetComplete(String exerciseId, String setId) async {
    if (state == null) return;
    
    final updatedSession = _repository.toggleSetComplete(state!, exerciseId, setId);
    await _repository.save(updatedSession);
    state = updatedSession;
  }

  Future<void> deleteSet(String exerciseId, String setId) async {
    if (state == null) return;
    
    final updatedSession = _repository.deleteSet(state!, exerciseId, setId);
    await _repository.save(updatedSession);
    state = updatedSession;
  }

  Future<void> clearSession() async {
    await _repository.clear();
    state = null;
  }

  Exercise? getExercise(String exerciseId) {
    if (state == null) return null;
    return _repository.getExerciseById(state!, exerciseId);
  }
}

