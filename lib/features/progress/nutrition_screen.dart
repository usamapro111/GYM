import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../models/user_data.dart';
import '../../providers/app_providers.dart';

class NutritionScreen extends ConsumerStatefulWidget {
  const NutritionScreen({super.key});

  @override
  ConsumerState<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends ConsumerState<NutritionScreen> {
  void _addFood() {
    final nameCtrl = TextEditingController();
    final calCtrl = TextEditingController();
    final protCtrl = TextEditingController();
    final carbCtrl = TextEditingController();
    final fatCtrl = TextEditingController();
    String mealType = 'Breakfast';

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
                'Add Food Entry',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Food Name',
                  prefixIcon: Icon(Icons.restaurant),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: mealType,
                      items: ['Breakfast', 'Lunch', 'Dinner', 'Snack']
                          .map(
                            (m) => DropdownMenuItem(value: m, child: Text(m)),
                          )
                          .toList(),
                      onChanged: (v) => setSheetState(() => mealType = v!),
                      decoration: const InputDecoration(labelText: 'Meal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: calCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Calories'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: protCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Protein (g)',
                      ),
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
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Add',
                icon: Icons.add,
                onTap: () {
                  if (nameCtrl.text.isEmpty || calCtrl.text.isEmpty) return;
                  ref
                      .read(foodEntriesProvider.notifier)
                      .add(
                        FoodEntry(
                          name: nameCtrl.text,
                          calories: double.parse(calCtrl.text),
                          protein: double.tryParse(protCtrl.text) ?? 0,
                          carbs: double.tryParse(carbCtrl.text) ?? 0,
                          fats: double.tryParse(fatCtrl.text) ?? 0,
                          mealType: mealType,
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

  @override
  Widget build(BuildContext context) {
    final entries = ref.watch(foodEntriesProvider);
    final profile = ref.watch(profileProvider);
    final water = ref.watch(waterIntakeProvider);

    final today = DateTime.now();
    final todayEntries = entries
        .where(
          (e) =>
              e.date.year == today.year &&
              e.date.month == today.month &&
              e.date.day == today.day,
        )
        .toList();
    final totalCal = todayEntries.fold(0.0, (s, e) => s + e.calories);
    final totalProt = todayEntries.fold(0.0, (s, e) => s + e.protein);
    final totalCarb = todayEntries.fold(0.0, (s, e) => s + e.carbs);
    final totalFat = todayEntries.fold(0.0, (s, e) => s + e.fats);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nutrition'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addFood,
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Calorie ring
          Center(
            child: CircularProgress(
              progress: totalCal / profile.dailyCalorieGoal,
              size: 120,
              color: AppTheme.accentOrange,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${totalCal.toInt()}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '/ ${profile.dailyCalorieGoal}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                  const Text(
                    'kcal',
                    style: TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Macro bars
          GradientCard(
            child: Column(
              children: [
                _MacroBar(
                  'Protein',
                  totalProt,
                  profile.dailyProteinGoal,
                  AppTheme.primaryDark,
                ),
                const SizedBox(height: 12),
                _MacroBar(
                  'Carbs',
                  totalCarb,
                  profile.dailyCarbsGoal,
                  AppTheme.accentCyan,
                ),
                const SizedBox(height: 12),
                _MacroBar(
                  'Fats',
                  totalFat,
                  profile.dailyFatsGoal,
                  AppTheme.warningYellow,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Water
          GradientCard(
            child: Row(
              children: [
                const Icon(
                  Icons.water_drop,
                  color: Color(0xFF42A5F5),
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Water',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${(water / 1000).toStringAsFixed(1)}L / ${(profile.dailyWaterGoalMl / 1000).toStringAsFixed(1)}L',
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: (water / profile.dailyWaterGoalMl).clamp(0, 1),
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
                const SizedBox(width: 8),
                Column(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.add_circle,
                        color: Color(0xFF42A5F5),
                      ),
                      onPressed: () =>
                          ref.read(waterIntakeProvider.notifier).add(250),
                    ),
                    const Text(
                      '+250ml',
                      style: TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Today\'s Meals',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          if (todayEntries.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No meals logged today',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ...todayEntries.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Dismissible(
                  key: Key(e.id),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) =>
                      ref.read(foodEntriesProvider.notifier).delete(e.id),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.delete, color: Colors.red),
                  ),
                  child: GradientCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.accentOrange.withValues(
                              alpha: 0.15,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            _mealIcon(e.mealType),
                            style: const TextStyle(fontSize: 18),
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
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${e.mealType} • P:${e.protein.toInt()}g C:${e.carbs.toInt()}g F:${e.fats.toInt()}g',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${e.calories.toInt()} kcal',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: AppTheme.accentOrange,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _mealIcon(String type) {
    switch (type) {
      case 'Breakfast':
        return '🍳';
      case 'Lunch':
        return '🥗';
      case 'Dinner':
        return '🍖';
      default:
        return '🍎';
    }
  }
}

class _MacroBar extends StatelessWidget {
  final String label;
  final double current;
  final double goal;
  final Color color;
  const _MacroBar(this.label, this.current, this.goal, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(
            label,
            style: TextStyle(fontSize: 13, color: Colors.grey[400]),
          ),
        ),
        Expanded(
          child: LinearProgressIndicator(
            value: (current / goal).clamp(0, 1),
            backgroundColor: color.withValues(alpha: 0.15),
            valueColor: AlwaysStoppedAnimation(color),
            borderRadius: BorderRadius.circular(4),
            minHeight: 8,
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 70,
          child: Text(
            '${current.toInt()} / ${goal.toInt()}g',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
