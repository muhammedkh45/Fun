import 'package:freezed_annotation/freezed_annotation.dart';
import 'exercise_category.dart';
import 'exercise_set.dart';

part 'exercise.freezed.dart';
part 'exercise.g.dart';

@freezed
class Exercise with _$Exercise {
  const factory Exercise({
    required String id,
    required String name,
    required ExerciseCategory category,
    @Default([]) List<ExerciseSet> sets,
  }) = _Exercise;

  factory Exercise.fromJson(Map<String, dynamic> json) =>
      _$ExerciseFromJson(json);
}
