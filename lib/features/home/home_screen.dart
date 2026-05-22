import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../providers/app_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final sessions = ref.watch(sessionsProvider);
    final workouts = ref.watch(workoutsProvider);
    final foodEntries = ref.watch(foodEntriesProvider);
    final water = ref.watch(waterIntakeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final todayFood = foodEntries.where((e) {
      final now = DateTime.now();
      return e.date.year == now.year &&
          e.date.month == now.month &&
          e.date.day == now.day;
    }).toList();
    final todayCalories = todayFood.fold(0.0, (sum, e) => sum + e.calories);
    final todayProtein = todayFood.fold(0.0, (sum, e) => sum + e.protein);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            floating: true,
            pinned: true,
            backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, ${profile.name} 👋',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const Text(
                    'GymPro AI',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () {},
              ),
              const SizedBox(width: 8),
            ],
          ),

          // ── Stats Row ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: GradientCard(
                gradientColors: [
                  AppTheme.primaryDark.withValues(alpha: 0.15),
                  AppTheme.accentCyan.withValues(alpha: 0.05),
                ],
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    StatTile(
                      label: 'Streak',
                      value: '${profile.currentStreak} 🔥',
                      icon: Icons.local_fire_department,
                      color: AppTheme.accentOrange,
                    ),
                    StatTile(
                      label: 'Workouts',
                      value: '${sessions.length}',
                      icon: Icons.fitness_center,
                      color: AppTheme.primaryDark,
                    ),
                    StatTile(
                      label: 'Calories',
                      value: '${todayCalories.toInt()}',
                      icon: Icons.restaurant,
                      color: AppTheme.warningYellow,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Today's Workout ──
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Today\'s Workout',
              onSeeAll: () => context.go('/workouts'),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: workouts.isEmpty
                  ? GradientCard(
                      onTap: () => context.go('/workouts'),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.add_circle_outline,
                            size: 40,
                            color: AppTheme.primaryDark,
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'No workout planned',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  'Tap to browse workouts',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  : GradientCard(
                      onTap: () =>
                          context.go('/workouts/detail/${workouts.first.id}'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryDark.withValues(
                                    alpha: 0.15,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.fitness_center,
                                  color: AppTheme.primaryDark,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      workouts.first.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      '${workouts.first.exercises.length} exercises • ${workouts.first.split}',
                                      style: TextStyle(
                                        color: Colors.grey[500],
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.play_circle_fill,
                                color: AppTheme.primaryDark,
                                size: 40,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 6,
                            children: workouts.first.targetMuscles
                                .take(4)
                                .map(
                                  (m) => Chip(
                                    label: Text(
                                      m,
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                    padding: EdgeInsets.zero,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    visualDensity: VisualDensity.compact,
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
            ),
          ),

          // ── Calorie Tracker ──
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Today\'s Nutrition',
              onSeeAll: () => context.go('/progress/nutrition'),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GradientCard(
                onTap: () => context.go('/progress/nutrition'),
                child: Row(
                  children: [
                    CircularProgress(
                      progress: todayCalories / profile.dailyCalorieGoal,
                      size: 80,
                      color: AppTheme.accentOrange,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${todayCalories.toInt()}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            '/ ${profile.dailyCalorieGoal}',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        children: [
                          _MacroRow(
                            'Protein',
                            todayProtein,
                            profile.dailyProteinGoal,
                            AppTheme.primaryDark,
                          ),
                          const SizedBox(height: 8),
                          _MacroRow(
                            'Carbs',
                            todayFood.fold(0.0, (s, e) => s + e.carbs),
                            profile.dailyCarbsGoal,
                            AppTheme.accentCyan,
                          ),
                          const SizedBox(height: 8),
                          _MacroRow(
                            'Fats',
                            todayFood.fold(0.0, (s, e) => s + e.fats),
                            profile.dailyFatsGoal,
                            AppTheme.warningYellow,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Water Intake ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: GradientCard(
                child: Row(
                  children: [
                    const Icon(
                      Icons.water_drop,
                      color: Color(0xFF42A5F5),
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Water Intake',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${(water / 1000).toStringAsFixed(1)}L / ${(profile.dailyWaterGoalMl / 1000).toStringAsFixed(1)}L',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 6),
                          LinearProgressIndicator(
                            value: (water / profile.dailyWaterGoalMl).clamp(
                              0,
                              1,
                            ),
                            backgroundColor: const Color(
                              0xFF42A5F5,
                            ).withValues(alpha: 0.15),
                            valueColor: const AlwaysStoppedAnimation(
                              Color(0xFF42A5F5),
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton.filled(
                      onPressed: () =>
                          ref.read(waterIntakeProvider.notifier).add(250),
                      icon: const Icon(Icons.add, size: 20),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFF42A5F5),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Quick Actions ──
          SliverToBoxAdapter(child: SectionHeader(title: 'Quick Actions')),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.library_books,
                      label: 'Exercises',
                      color: AppTheme.primaryDark,
                      onTap: () => context.push('/exercises'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.smart_toy,
                      label: 'AI Coach',
                      color: AppTheme.accentCyan,
                      onTap: () => context.go('/ai-coach'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.monitor_weight,
                      label: 'Body',
                      color: AppTheme.accentOrange,
                      onTap: () => context.go('/progress/body'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Recent Activity ──
          SliverToBoxAdapter(child: SectionHeader(title: 'Recent Activity')),
          if (sessions.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Text(
                  'No workouts completed yet. Start your first workout! 💪',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final session = sessions[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 4,
                  ),
                  child: GradientCard(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryDark.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.check_circle,
                            color: AppTheme.primaryDark,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                session.workoutName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${session.durationMinutes} min • ${session.totalVolumeKg.toInt()} kg',
                                style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          _formatDate(session.startTime),
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }, childCount: sessions.take(5).length),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays}d ago';
  }
}

class _MacroRow extends StatelessWidget {
  final String label;
  final double current;
  final double goal;
  final Color color;

  const _MacroRow(this.label, this.current, this.goal, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 55,
          child: Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
        ),
        Expanded(
          child: LinearProgressIndicator(
            value: (current / goal).clamp(0, 1),
            backgroundColor: color.withValues(alpha: 0.15),
            valueColor: AlwaysStoppedAnimation(color),
            borderRadius: BorderRadius.circular(4),
            minHeight: 6,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${current.toInt()}g',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
