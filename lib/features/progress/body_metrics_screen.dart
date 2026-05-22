import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../models/user_data.dart';
import '../../providers/app_providers.dart';

class BodyMetricsScreen extends ConsumerStatefulWidget {
  const BodyMetricsScreen({super.key});

  @override
  ConsumerState<BodyMetricsScreen> createState() => _BodyMetricsScreenState();
}

class _BodyMetricsScreenState extends ConsumerState<BodyMetricsScreen> {
  void _addMetrics() {
    final weightCtrl = TextEditingController();
    final bodyFatCtrl = TextEditingController();
    final chestCtrl = TextEditingController();
    final armsCtrl = TextEditingController();
    final waistCtrl = TextEditingController();
    final thighsCtrl = TextEditingController();
    final profile = ref.read(profileProvider);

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
              'Add Body Metrics',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: weightCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Weight (kg)'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: bodyFatCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Body Fat %'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: chestCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Chest (cm)'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: armsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Arms (cm)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: waistCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Waist (cm)'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: thighsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Thighs (cm)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Save',
              icon: Icons.check,
              onTap: () {
                final weight = double.tryParse(weightCtrl.text);
                final heightM = (profile.height ?? 170) / 100;
                ref
                    .read(bodyMetricsProvider.notifier)
                    .add(
                      BodyMetrics(
                        weight: weight,
                        bodyFat: double.tryParse(bodyFatCtrl.text),
                        bmi: weight != null
                            ? weight / (heightM * heightM)
                            : null,
                        chest: double.tryParse(chestCtrl.text),
                        arms: double.tryParse(armsCtrl.text),
                        waist: double.tryParse(waistCtrl.text),
                        thighs: double.tryParse(thighsCtrl.text),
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

  @override
  Widget build(BuildContext context) {
    final metrics = ref.watch(bodyMetricsProvider);
    final weightData = metrics
        .where((m) => m.weight != null)
        .take(10)
        .toList()
        .reversed
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Body Metrics'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addMetrics,
        child: const Icon(Icons.add),
      ),
      body: metrics.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.monitor_weight,
              title: 'No metrics recorded',
              subtitle: 'Tap + to log your body measurements',
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (metrics.first.weight != null || metrics.first.bmi != null)
                  GradientCard(
                    gradientColors: [
                      AppTheme.primaryDark.withValues(alpha: 0.15),
                      AppTheme.accentCyan.withValues(alpha: 0.05),
                    ],
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        if (metrics.first.weight != null)
                          StatTile(
                            label: 'Weight',
                            value:
                                '${metrics.first.weight!.toStringAsFixed(1)} kg',
                            icon: Icons.monitor_weight,
                            color: AppTheme.primaryDark,
                          ),
                        if (metrics.first.bodyFat != null)
                          StatTile(
                            label: 'Body Fat',
                            value:
                                '${metrics.first.bodyFat!.toStringAsFixed(1)}%',
                            icon: Icons.percent,
                            color: AppTheme.accentOrange,
                          ),
                        if (metrics.first.bmi != null)
                          StatTile(
                            label: 'BMI',
                            value: metrics.first.bmi!.toStringAsFixed(1),
                            icon: Icons.speed,
                            color: AppTheme.accentCyan,
                          ),
                      ],
                    ),
                  ),
                if (weightData.length >= 2) ...[
                  const SizedBox(height: 24),
                  Text(
                    'Weight Trend',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 200,
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: const FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: weightData
                                .asMap()
                                .entries
                                .map(
                                  (e) =>
                                      FlSpot(e.key.toDouble(), e.value.weight!),
                                )
                                .toList(),
                            isCurved: true,
                            color: AppTheme.primaryDark,
                            barWidth: 3,
                            dotData: const FlDotData(show: true),
                            belowBarData: BarAreaData(
                              show: true,
                              color: AppTheme.primaryDark.withValues(
                                alpha: 0.1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Text(
                  'History',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                ...metrics
                    .take(20)
                    .map(
                      (m) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: GradientCard(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Text(
                                '${m.date.day}/${m.date.month}/${m.date.year}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Spacer(),
                              if (m.weight != null)
                                _MetricChip(
                                  '${m.weight!.toStringAsFixed(1)} kg',
                                  AppTheme.primaryDark,
                                ),
                              if (m.bodyFat != null)
                                _MetricChip(
                                  '${m.bodyFat!.toStringAsFixed(1)}%',
                                  AppTheme.accentOrange,
                                ),
                              if (m.bmi != null)
                                _MetricChip(
                                  'BMI ${m.bmi!.toStringAsFixed(1)}',
                                  AppTheme.accentCyan,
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
}

class _MetricChip extends StatelessWidget {
  final String text;
  final Color color;
  const _MetricChip(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
