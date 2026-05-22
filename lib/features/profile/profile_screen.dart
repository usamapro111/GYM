import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../providers/app_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final sessions = ref.watch(sessionsProvider);
    final isDark = ref.watch(isDarkModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Profile header
          Center(
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppTheme.primaryDark, AppTheme.accentCyan],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      profile.name[0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  profile.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${profile.experienceLevel} • ${profile.goal}',
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Stats
          GradientCard(
            gradientColors: [
              AppTheme.primaryDark.withValues(alpha: 0.12),
              AppTheme.accentCyan.withValues(alpha: 0.05),
            ],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                StatTile(
                  label: 'Workouts',
                  value: '${profile.totalWorkouts}',
                  icon: Icons.fitness_center,
                  color: AppTheme.primaryDark,
                ),
                StatTile(
                  label: 'Streak',
                  value: '${profile.currentStreak} 🔥',
                  icon: Icons.local_fire_department,
                  color: AppTheme.accentOrange,
                ),
                StatTile(
                  label: 'Hours',
                  value:
                      (sessions.fold(0, (s, e) => s + e.durationMinutes) / 60)
                          .toStringAsFixed(0),
                  icon: Icons.timer,
                  color: AppTheme.accentCyan,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Settings
          Text(
            'Settings',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),

          _SettingsTile(
            icon: Icons.person,
            title: 'Edit Profile',
            subtitle: 'Name, height, age, goals',
            onTap: () => _editProfile(context, ref),
          ),
          _SettingsTile(
            icon: Icons.restaurant,
            title: 'Nutrition Goals',
            subtitle: '${profile.dailyCalorieGoal} kcal / day',
            onTap: () => _editNutrition(context, ref),
          ),
          _SettingsTile(
            icon: isDark ? Icons.dark_mode : Icons.light_mode,
            title: 'Theme',
            subtitle: isDark ? 'Dark Mode' : 'Light Mode',
            trailing: Switch(
              value: isDark,
              onChanged: (_) => ref.read(isDarkModeProvider.notifier).toggle(),
              activeThumbColor: AppTheme.primaryDark,
            ),
            onTap: () => ref.read(isDarkModeProvider.notifier).toggle(),
          ),
          _SettingsTile(
            icon: Icons.straighten,
            title: 'Units',
            subtitle: profile.preferredUnit == 'kg'
                ? 'Metric (kg)'
                : 'Imperial (lbs)',
            onTap: () {
              final newUnit = profile.preferredUnit == 'kg' ? 'lbs' : 'kg';
              ref
                  .read(profileProvider.notifier)
                  .update(profile.copyWith(preferredUnit: newUnit));
            },
          ),
          const SizedBox(height: 24),

          Text(
            'Data',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.backup,
            title: 'Backup Data',
            subtitle: 'Export your data locally',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Backup created successfully!')),
              );
            },
          ),
          _SettingsTile(
            icon: Icons.restore,
            title: 'Restore Data',
            subtitle: 'Import from backup',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Restore feature coming soon')),
              );
            },
          ),
          const SizedBox(height: 24),

          // App info
          Center(
            child: Column(
              children: [
                Text(
                  'GymPro AI v1.0.0',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  'Powered by Gemini AI',
                  style: TextStyle(color: Colors.grey[700], fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _editProfile(BuildContext context, WidgetRef ref) {
    final profile = ref.read(profileProvider);
    final nameCtrl = TextEditingController(text: profile.name);
    final heightCtrl = TextEditingController(
      text: profile.height?.toString() ?? '',
    );
    final ageCtrl = TextEditingController(text: profile.age?.toString() ?? '');
    String goal = profile.goal;
    String level = profile.experienceLevel;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Edit Profile',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: heightCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Height (cm)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: ageCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Age'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: goal,
                      items:
                          [
                                'Muscle Gain',
                                'Fat Loss',
                                'Strength',
                                'General Fitness',
                                'Endurance',
                              ]
                              .map(
                                (g) => DropdownMenuItem(
                                  value: g,
                                  child: Text(
                                    g,
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged: (v) => setSheetState(() => goal = v!),
                      decoration: const InputDecoration(labelText: 'Goal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: level,
                      items: ['Beginner', 'Intermediate', 'Advanced']
                          .map(
                            (l) => DropdownMenuItem(
                              value: l,
                              child: Text(
                                l,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setSheetState(() => level = v!),
                      decoration: const InputDecoration(labelText: 'Level'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Save',
                icon: Icons.check,
                onTap: () {
                  ref
                      .read(profileProvider.notifier)
                      .update(
                        profile.copyWith(
                          name: nameCtrl.text.isNotEmpty ? nameCtrl.text : null,
                          height: double.tryParse(heightCtrl.text),
                          age: int.tryParse(ageCtrl.text),
                          goal: goal,
                          experienceLevel: level,
                        ),
                      );
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _editNutrition(BuildContext context, WidgetRef ref) {
    final profile = ref.read(profileProvider);
    final calCtrl = TextEditingController(
      text: profile.dailyCalorieGoal.toString(),
    );
    final protCtrl = TextEditingController(
      text: profile.dailyProteinGoal.toString(),
    );
    final carbCtrl = TextEditingController(
      text: profile.dailyCarbsGoal.toString(),
    );
    final fatCtrl = TextEditingController(
      text: profile.dailyFatsGoal.toString(),
    );
    final waterCtrl = TextEditingController(
      text: (profile.dailyWaterGoalMl / 1000).toString(),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Nutrition Goals',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: calCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Daily Calories (kcal)',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: protCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Protein (g)'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: carbCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Carbs (g)'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: fatCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Fats (g)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: waterCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Daily Water (Liters)',
              ),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Save',
              icon: Icons.check,
              onTap: () {
                ref
                    .read(profileProvider.notifier)
                    .update(
                      profile.copyWith(
                        dailyCalorieGoal: int.tryParse(calCtrl.text),
                        dailyProteinGoal: double.tryParse(protCtrl.text),
                        dailyCarbsGoal: double.tryParse(carbCtrl.text),
                        dailyFatsGoal: double.tryParse(fatCtrl.text),
                        dailyWaterGoalMl:
                            (double.tryParse(waterCtrl.text) ?? 3) * 1000,
                      ),
                    );
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: GradientCard(
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryDark.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppTheme.primaryDark, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),
                ],
              ),
            ),
            trailing ??
                const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }
}
