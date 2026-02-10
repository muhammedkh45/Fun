import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../providers/session_provider.dart';
import '../../providers/workout_provider.dart';
import '../../data/models/workout.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/stat_card.dart';
import '../../core/theme/app_colors.dart';

class WorkoutSummaryPage extends ConsumerStatefulWidget {
  const WorkoutSummaryPage({super.key});

  @override
  ConsumerState<WorkoutSummaryPage> createState() =>
      _WorkoutSummaryPageState();
}

class _WorkoutSummaryPageState extends ConsumerState<WorkoutSummaryPage> {
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final hrs = seconds ~/ 3600;
    final mins = (seconds % 3600) ~/ 60;
    if (hrs > 0) {
      return '${hrs}h ${mins}m';
    }
    return '${mins}m';
  }

  int _calculateVolume(session) {
    return session.exercises.fold<int>(0, (sum, exercise) {
      return sum + exercise.sets.fold<int>(0, (setSum, set) {
        return setSum + (set.weight * set.reps).toInt();
      });
    });
  }

  Future<void> _saveWorkout() async {
    final session = ref.read(sessionProvider);
    if (session == null) return;

    final duration = DateTime.now().difference(session.startTime).inSeconds;

    final workout = Workout(
      id: const Uuid().v4(),
      date: DateTime.now(),
      durationSeconds: duration,
      exercises: session.exercises,
      notes: _notesController.text.isEmpty ? null : _notesController.text,
    );

    await ref.read(workoutsProvider.notifier).addWorkout(workout);
    await ref.read(sessionProvider.notifier).clearSession();

    if (mounted) {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);

    if (session == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/');
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final duration = DateTime.now().difference(session.startTime).inSeconds;
    final volume = _calculateVolume(session);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 32),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.burgundyOverlay20,
                  borderRadius: BorderRadius.circular(40),
                ),
                child: const Icon(
                  Icons.celebration,
                  size: 40,
                  color: AppColors.burgundy,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Workout Complete!',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Great job crushing it today 💪',
                style: TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      icon: Icons.schedule,
                      value: _formatTime(duration),
                      label: 'Duration',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      icon: Icons.fitness_center,
                      value: '${session.exercises.length}',
                      label: 'Exercises',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      icon: Icons.trending_up,
                      value: '${(volume / 1000).round()}k',
                      label: 'Total lbs',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Workout Notes (Optional)',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _notesController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: 'How did you feel? Any PRs?',
                          filled: true,
                          fillColor: AppColors.background,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.surface),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              AppButton(
                text: 'Save Workout',
                onPressed: _saveWorkout,
                isFullWidth: true,
                height: 56,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
