import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/exercise_database.dart';
import '../../data/models/exercise_category.dart';
import '../../data/models/exercise.dart';
import '../../providers/session_provider.dart';
import '../../widgets/common/app_card.dart';
import '../../core/theme/app_colors.dart';

class SelectExercisePage extends ConsumerStatefulWidget {
  const SelectExercisePage({super.key});

  @override
  ConsumerState<SelectExercisePage> createState() =>
      _SelectExercisePageState();
}

class _SelectExercisePageState extends ConsumerState<SelectExercisePage> {
  String _searchQuery = '';
  ExerciseCategory? _selectedCategory;

  List<String> get _filteredExercises {
    final exercises = _selectedCategory != null
        ? ExerciseDatabase.getExercisesByCategory(_selectedCategory!)
        : ExerciseDatabase.getAllExercises();

    if (_searchQuery.isEmpty) return exercises;

    return exercises
        .where((ex) => ex.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  void _selectExercise(String name) {
    final category = ExerciseDatabase.getCategoryForExercise(name)!;
    final exercise = Exercise(
      id: const Uuid().v4(),
      name: name,
      category: category,
      sets: [],
    );

    ref.read(sessionProvider.notifier).addExercise(exercise);
    context.go('/workout/exercise/${exercise.id}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/workout'),
        ),
        title: const Text('Add Exercise'),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: const InputDecoration(
                hintText: 'Search exercises...',
                prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
              ),
            ),
          ),

          // Category chips
          SizedBox(
            height: 50,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: ExerciseCategory.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = ExerciseCategory.values[index];
                final isSelected = _selectedCategory == category;

                return FilterChip(
                  label: Text(category.displayName),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedCategory = selected ? category : null;
                    });
                  },
                  backgroundColor: AppColors.surface,
                  selectedColor: AppColors.burgundy,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                  side: const BorderSide(color: Colors.transparent),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // Exercise list
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filteredExercises.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final exerciseName = _filteredExercises[index];
                final category =
                    ExerciseDatabase.getCategoryForExercise(exerciseName);

                return AppCard(
                  onTap: () => _selectExercise(exerciseName),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        exerciseName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        category?.displayName ?? '',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
