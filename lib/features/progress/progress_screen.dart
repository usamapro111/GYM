import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../providers/app_providers.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(sessionsProvider);
    final bodyMetrics = ref.watch(bodyMetricsProvider);

    final totalVolume = sessions.fold(0.0, (sum, s) => sum + s.totalVolumeKg);
    final totalMinutes = sessions.fold(0, (sum, s) => sum + s.durationMinutes);
    final weekSessions = sessions
        .where((s) => DateTime.now().difference(s.startTime).inDays < 7)
        .length;

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Stats overview
          GradientCard(
            gradientColors: [
              AppTheme.primaryDark.withValues(alpha: 0.15),
              AppTheme.accentCyan.withValues(alpha: 0.05),
            ],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                StatTile(
                  label: 'This Week',
                  value: weekSessions.toString(),
                  icon: Icons.calendar_today,
                  color: AppTheme.primaryDark,
                ),
                StatTile(
                  label: 'Total Vol.',
                  value: '${(totalVolume / 1000).toStringAsFixed(1)}t',
                  icon: Icons.fitness_center,
                  color: AppTheme.accentOrange,
                ),
                StatTile(
                  label: 'Hours',
                  value: (totalMinutes / 60).toStringAsFixed(1),
                  icon: Icons.timer,
                  color: AppTheme.accentCyan,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Navigation Cards
          _NavCard(
            title: 'Body Metrics',
            subtitle: bodyMetrics.isNotEmpty
                ? 'Last: ${bodyMetrics.first.weight?.toStringAsFixed(1) ?? '-'} kg'
                : 'Track your body measurements',
            icon: Icons.monitor_weight,
            color: AppTheme.primaryDark,
            onTap: () => context.push('/progress/body'),
          ),
          const SizedBox(height: 12),
          _NavCard(
            title: 'Nutrition Tracker',
            subtitle: 'Calories, macros & water',
            icon: Icons.restaurant_menu,
            color: AppTheme.accentOrange,
            onTap: () => context.push('/progress/nutrition'),
          ),
          const SizedBox(height: 24),

          // Workout history chart placeholder
          Text(
            'Workout Activity',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          GradientCard(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final day in [
                      'Mon',
                      'Tue',
                      'Wed',
                      'Thu',
                      'Fri',
                      'Sat',
                      'Sun',
                    ])
                      Column(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: _hasWorkout(sessions, day)
                                  ? AppTheme.primaryDark
                                  : AppTheme.primaryDark.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              _hasWorkout(sessions, day)
                                  ? Icons.check
                                  : Icons.remove,
                              size: 16,
                              color: _hasWorkout(sessions, day)
                                  ? Colors.black
                                  : Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            day,
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // PR Tracker
          Text(
            'Personal Records',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          if (sessions.isEmpty)
            const GradientCard(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Complete workouts to track PRs',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
            )
          else
            ..._getPRs(sessions).entries
                .take(5)
                .map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GradientCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.warningYellow.withValues(
                                alpha: 0.15,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.emoji_events,
                              color: AppTheme.warningYellow,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.key,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  'Best: ${entry.value.toStringAsFixed(1)} kg',
                                  style: TextStyle(
                                    color: AppTheme.primaryDark,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  bool _hasWorkout(List<dynamic> sessions, String day) {
    final dayMap = {
      'Mon': 1,
      'Tue': 2,
      'Wed': 3,
      'Thu': 4,
      'Fri': 5,
      'Sat': 6,
      'Sun': 7,
    };
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final targetDay = startOfWeek.add(Duration(days: (dayMap[day] ?? 1) - 1));
    return sessions.any((s) {
      final d = s.startTime as DateTime;
      return d.year == targetDay.year &&
          d.month == targetDay.month &&
          d.day == targetDay.day;
    });
  }

  Map<String, double> _getPRs(List<dynamic> sessions) {
    final prs = <String, double>{};
    for (final s in sessions) {
      for (final e in s.exercises) {
        for (final set in e.sets) {
          if (set.isCompleted && set.weight > 0) {
            final current = prs[e.exerciseName as String] ?? 0;
            if ((set.weight as double) > current) {
              prs[e.exerciseName as String] = set.weight as double;
            }
          }
        }
      }
    }
    return prs;
  }
}

class _NavCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _NavCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GradientCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey[500], fontSize: 13),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }
}
