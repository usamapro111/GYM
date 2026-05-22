import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../providers/app_providers.dart';

class WorkoutsScreen extends ConsumerWidget {
  const WorkoutsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workouts = ref.watch(workoutsProvider);
    final prebuilt = workouts.where((w) => w.isPrebuilt).toList();
    final custom = workouts.where((w) => !w.isPrebuilt).toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Workouts'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Programs'),
              Tab(text: 'My Workouts'),
              Tab(text: 'History'),
            ],
            indicatorColor: AppTheme.primaryDark,
            labelColor: AppTheme.primaryDark,
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push('/workouts/create'),
          icon: const Icon(Icons.add),
          label: const Text('Create'),
        ),
        body: TabBarView(
          children: [
            // Programs Tab
            _ProgramsTab(prebuilt: prebuilt),
            // My Workouts Tab
            custom.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.fitness_center,
                    title: 'No custom workouts',
                    subtitle: 'Tap + to create your first workout',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: custom.length,
                    itemBuilder: (context, i) =>
                        _WorkoutCard(workout: custom[i]),
                  ),
            // History Tab
            _HistoryTab(),
          ],
        ),
      ),
    );
  }
}

class _ProgramsTab extends StatelessWidget {
  final List<dynamic> prebuilt;
  const _ProgramsTab({required this.prebuilt});

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<dynamic>>{};
    for (final w in prebuilt) {
      grouped.putIfAbsent(w.split as String, () => []).add(w);
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        for (final split in grouped.keys) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8, top: 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryDark.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.folder,
                    color: AppTheme.primaryDark,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  split,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const Spacer(),
                Text(
                  '${grouped[split]!.length} workouts',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
              ],
            ),
          ),
          ...grouped[split]!.map((w) => _WorkoutCard(workout: w)),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  final dynamic workout;
  const _WorkoutCard({required this.workout});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GradientCard(
        onTap: () => context.push('/workouts/detail/${workout.id}'),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryDark.withValues(alpha: 0.2),
                    AppTheme.accentCyan.withValues(alpha: 0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Icon(
                  Icons.fitness_center,
                  color: AppTheme.primaryDark,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    workout.name as String,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${(workout.exercises as List).length} exercises • ${workout.difficulty}',
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

class _HistoryTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(sessionsProvider);
    if (sessions.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.history,
        title: 'No workout history',
        subtitle: 'Complete a workout to see it here',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: sessions.length,
      itemBuilder: (context, i) {
        final s = sessions[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: GradientCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.successGreen.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: AppTheme.successGreen,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.workoutName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${s.durationMinutes} min • ${s.totalVolumeKg.toInt()} kg volume',
                        style: TextStyle(color: Colors.grey[500], fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${s.startTime.day}/${s.startTime.month}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '${s.startTime.hour}:${s.startTime.minute.toString().padLeft(2, '0')}',
                      style: TextStyle(color: Colors.grey[500], fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
