import 'package:hive_flutter/hive_flutter.dart';
import 'dart:convert';
import '../models/workout.dart';
import '../models/workout_session.dart';

class HiveService {
  static const String _workoutsBox = 'workouts';
  static const String _sessionBox = 'session';

  static HiveService? _instance;
  static HiveService get instance {
    _instance ??= HiveService._();
    return _instance!;
  }

  HiveService._();

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<String>(_workoutsBox);
    await Hive.openBox<String>(_sessionBox);
  }

  Box<String> get _workouts => Hive.box<String>(_workoutsBox);
  Box<String> get _session => Hive.box<String>(_sessionBox);

  // Workouts
  List<Workout> getWorkouts() {
    final workoutsJson = _workouts.values.toList();
    return workoutsJson
        .map((json) => Workout.fromJson(jsonDecode(json) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveWorkout(Workout workout) async {
    await _workouts.put(workout.id, jsonEncode(workout.toJson()));
  }

  Future<void> deleteWorkout(String id) async {
    await _workouts.delete(id);
  }

  // Session
  WorkoutSession? getSession() {
    final sessionJson = _session.get('current');
    if (sessionJson == null) return null;
    return WorkoutSession.fromJson(jsonDecode(sessionJson) as Map<String, dynamic>);
  }

  Future<void> saveSession(WorkoutSession session) async {
    await _session.put('current', jsonEncode(session.toJson()));
  }

  Future<void> clearSession() async {
    await _session.delete('current');
  }
}
