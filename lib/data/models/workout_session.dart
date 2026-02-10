import 'package:freezed_annotation/freezed_annotation.dart';
import 'exercise.dart';

part 'workout_session.freezed.dart';
part 'workout_session.g.dart';

@freezed
class WorkoutSession with _$WorkoutSession {
  const factory WorkoutSession({
    required DateTime startTime,
    @Default([]) List<Exercise> exercises,
    @Default(true) bool isActive,
  }) = _WorkoutSession;

  factory WorkoutSession.fromJson(Map<String, dynamic> json) =>
      _$WorkoutSessionFromJson(json);
}
