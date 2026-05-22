import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../providers/app_providers.dart';

class ExercisesScreen extends ConsumerWidget {
  const ExercisesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exercises = ref.watch(filteredExercisesProvider);
    final selectedMuscle = ref.watch(exerciseMuscleFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercise Library'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: TextField(
              onChanged: (v) =>
                  ref.read(exerciseSearchProvider.notifier).set(v),
              decoration: const InputDecoration(
                hintText: 'Search exercises...',
                prefixIcon: Icon(Icons.search),
                suffixIcon: Icon(Icons.tune),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: MuscleGroupChip(
                    label: 'All',
                    isSelected: selectedMuscle == null,
                    onTap: () => ref
                        .read(exerciseMuscleFilterProvider.notifier)
                        .set(null),
                  ),
                ),
                ...AppConstants.muscleGroups.map(
                  (m) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: MuscleGroupChip(
                      label: m,
                      isSelected: selectedMuscle == m,
                      onTap: () => ref
                          .read(exerciseMuscleFilterProvider.notifier)
                          .set(selectedMuscle == m ? null : m),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              '${exercises.length} exercises',
              style: TextStyle(color: Colors.grey[500], fontSize: 13),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: exercises.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.search_off,
                    title: 'No exercises found',
                    subtitle: 'Try adjusting your filters',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: exercises.length,
                    itemBuilder: (context, index) {
                      final e = exercises[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: GradientCard(
                          onTap: () =>
                              context.push('/exercises/detail/${e.id}'),
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryDark.withValues(
                                    alpha: 0.15,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Text(
                                    AppConstants.muscleGroupEmojis[e
                                            .muscleGroup] ??
                                        '💪',
                                    style: const TextStyle(fontSize: 22),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      e.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        _Tag(
                                          e.muscleGroup,
                                          AppTheme.primaryDark,
                                        ),
                                        const SizedBox(width: 6),
                                        _Tag(e.equipment, Colors.grey),
                                        if (e.difficulty == 'Advanced') ...[
                                          const SizedBox(width: 6),
                                          _Tag(
                                            e.difficulty,
                                            AppTheme.accentOrange,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                color: Colors.grey,
                              ),
                            ],
                          ),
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

class _Tag extends StatelessWidget {
  final String text;
  final Color color;
  const _Tag(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }
}
