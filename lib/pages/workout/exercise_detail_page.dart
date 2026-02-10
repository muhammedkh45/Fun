import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../providers/session_provider.dart';
import '../../data/models/exercise_set.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_card.dart';
import '../../core/theme/app_colors.dart';

class ExerciseDetailPage extends ConsumerStatefulWidget {
  final String exerciseId;

  const ExerciseDetailPage({
    super.key,
    required this.exerciseId,
  });

  @override
  ConsumerState<ExerciseDetailPage> createState() =>
      _ExerciseDetailPageState();
}

class _ExerciseDetailPageState extends ConsumerState<ExerciseDetailPage> {
  double _weight = 135;
  int _reps = 10;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final exercise =
          ref.read(sessionProvider.notifier).getExercise(widget.exerciseId);
      if (exercise != null && exercise.sets.isNotEmpty) {
        final lastSet = exercise.sets.last;
        setState(() {
          _weight = lastSet.weight;
          _reps = lastSet.reps;
        });
      }
    });
  }

  void _addSet() {
    final set = ExerciseSet(
      id: const Uuid().v4(),
      weight: _weight,
      reps: _reps,
      isCompleted: false,
    );
    ref.read(sessionProvider.notifier).addSet(widget.exerciseId, set);
  }

  void _repeatLastSet() {
    _addSet();
  }

  @override
  Widget build(BuildContext context) {
    final exercise =
        ref.watch(sessionProvider.notifier).getExercise(widget.exerciseId);

    if (exercise == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/workout');
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.go('/workout'),
        ),
        title: Text(exercise.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Existing sets
            if (exercise.sets.isNotEmpty) ...[
              const Text(
                'Sets',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              ...exercise.sets.asMap().entries.map((entry) {
                final idx = entry.key;
                final set = entry.value;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    color: set.isCompleted
                        ? AppColors.burgundyOverlay10
                        : AppColors.surface,
                    borderColor:
                        set.isCompleted ? AppColors.burgundy : null,
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            ref
                                .read(sessionProvider.notifier)
                                .toggleSetComplete(widget.exerciseId, set.id);
                          },
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: set.isCompleted
                                    ? AppColors.burgundy
                                    : AppColors.textSecondary,
                                width: 2,
                              ),
                              color: set.isCompleted
                                  ? AppColors.burgundy
                                  : Colors.transparent,
                            ),
                            child: set.isCompleted
                                ? const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 20,
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Set ${idx + 1}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${set.weight.toInt()} lbs × ${set.reps}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          color: AppColors.destructive,
                          onPressed: () {
                            ref
                                .read(sessionProvider.notifier)
                                .deleteSet(widget.exerciseId, set.id);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 24),
            ],

            // Add set section
            Text(
              exercise.sets.isEmpty ? 'First Set' : 'Next Set',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),

            // Weight input
            AppCard(
              child: Column(
                children: [
                  const Text(
                    'Weight (lbs)',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${_weight.toInt()}',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() => _weight = (_weight - 5).clamp(0, double.infinity));
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.surfaceVariant,
                            foregroundColor: AppColors.textPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.remove, size: 20),
                              SizedBox(width: 8),
                              Text('5'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() => _weight += 5);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.surfaceVariant,
                            foregroundColor: AppColors.textPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add, size: 20),
                              SizedBox(width: 8),
                              Text('5'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Reps input
            AppCard(
              child: Column(
                children: [
                  const Text(
                    'Reps',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '$_reps',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() => _reps = (_reps - 1).clamp(1, 999));
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.surfaceVariant,
                            foregroundColor: AppColors.textPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.remove, size: 20),
                              SizedBox(width: 8),
                              Text('1'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() => _reps++);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.surfaceVariant,
                            foregroundColor: AppColors.textPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add, size: 20),
                              SizedBox(width: 8),
                              Text('1'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Buttons
            AppButton(
              text: 'Add Set',
              onPressed: _addSet,
              isFullWidth: true,
              height: 56,
            ),
            if (exercise.sets.isNotEmpty) ...[
              const SizedBox(height: 12),
              AppButton(
                text: 'Repeat Last Set',
                onPressed: _repeatLastSet,
                isOutlined: true,
                isFullWidth: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
