import 'package:fitness_tracker/data/models/workout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../providers/workout_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/stat_card.dart';
import '../../widgets/common/app_card.dart';
import '../../core/theme/app_colors.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workouts = ref.watch(workoutsProvider);
    
    final totalVolume = _calculateTotalVolume(workouts);
    final streak = _calculateStreak(workouts);
    final lastWorkout = workouts.isNotEmpty ? workouts.first : null;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              const Text(
                'Ready to train?',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Let\'s make today count 💪',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 24),
              AppButton(
                text: 'Start Workout',
                onPressed: () {
                  ref.read(sessionProvider.notifier).startSession();
                  context.go('/workout');
                },
                isFullWidth: true,
                height: 56,
              ),
              const SizedBox(height: 32),
              const Text(
                'Today\'s Stats',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      icon: Icons.fitness_center,
                      value: '${workouts.length}',
                      label: 'Workouts',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      icon: Icons.trending_up,
                      value: '${(totalVolume / 1000).round()}k',
                      label: 'Total lbs',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      icon: Icons.local_fire_department,
                      value: '$streak',
                      label: 'Day streak',
                    ),
                  ),
                ],
              ),
              if (lastWorkout != null) ...[
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Last Workout',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        DateFormat('EEEE, MMM d').format(lastWorkout.date),
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${lastWorkout.exercises.length} exercises • ${(lastWorkout.durationSeconds / 60).round()} min',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  int _calculateTotalVolume(List<Workout> workouts) {
    return workouts.fold<double>(0.0, (sum, workout) {
      return sum + workout.exercises.fold<double>(0.0, (exSum, exercise) {
        return exSum + exercise.sets.fold<double>(0.0, (setSum, set) {
          // Usually, we only count volume for completed sets
          if (!set.isCompleted) return setSum;
          return setSum + (set.weight * set.reps);
        });
      });
    }).toInt();
  }

  int _calculateStreak(List workouts) {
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
}
