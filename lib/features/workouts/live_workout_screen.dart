import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../models/exercise.dart';
import '../../models/workout.dart';
import '../../providers/app_providers.dart';

class LiveWorkoutScreen extends ConsumerStatefulWidget {
  final String workoutId;
  const LiveWorkoutScreen({super.key, required this.workoutId});

  @override
  ConsumerState<LiveWorkoutScreen> createState() => _LiveWorkoutScreenState();
}

class _LiveWorkoutScreenState extends ConsumerState<LiveWorkoutScreen> {
  late List<WorkoutExercise> _exercises;
  late String _workoutName;
  int _currentExIdx = 0;
  int _currentSetIdx = 0;
  int _restSeconds = 0;
  Timer? _restTimer;
  Timer? _durationTimer;
  int _elapsedSeconds = 0;
  bool _isResting = false;
  final Map<String, TextEditingController> _weightControllers = {};
  final Map<String, TextEditingController> _repsControllers = {};

  @override
  void initState() {
    super.initState();
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSeconds++);
    });
  }

  @override
  void dispose() {
    _restTimer?.cancel();
    _durationTimer?.cancel();
    for (final c in _weightControllers.values) {
      c.dispose();
    }
    for (final c in _repsControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _startRest(int seconds) {
    setState(() {
      _isResting = true;
      _restSeconds = seconds;
    });
    _restTimer?.cancel();
    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_restSeconds <= 0) {
        timer.cancel();
        setState(() => _isResting = false);
      } else {
        setState(() => _restSeconds--);
      }
    });
  }

  void _completeSet() {
    final key = '$_currentExIdx-$_currentSetIdx';
    final weight = double.tryParse(_weightControllers[key]?.text ?? '') ?? 0;
    final reps = int.tryParse(_repsControllers[key]?.text ?? '') ?? 0;

    setState(() {
      _exercises[_currentExIdx] = _exercises[_currentExIdx].copyWith(
        sets: List.from(_exercises[_currentExIdx].sets)
          ..[_currentSetIdx] = _exercises[_currentExIdx].sets[_currentSetIdx]
              .copyWith(isCompleted: true, weight: weight, reps: reps),
      );

      if (_currentSetIdx < _exercises[_currentExIdx].sets.length - 1) {
        _currentSetIdx++;
        _startRest(_exercises[_currentExIdx].restSeconds);
      } else if (_currentExIdx < _exercises.length - 1) {
        _currentExIdx++;
        _currentSetIdx = 0;
        _startRest(_exercises[_currentExIdx].restSeconds);
      }
    });
  }

  void _finishWorkout() {
    _restTimer?.cancel();
    _durationTimer?.cancel();
    final totalVolume = _exercises.fold(
      0.0,
      (sum, ex) =>
          sum +
          ex.sets
              .where((s) => s.isCompleted)
              .fold(0.0, (s, set) => s + set.weight * set.reps),
    );

    final session = WorkoutSession(
      workoutId: widget.workoutId,
      workoutName: _workoutName,
      exercises: _exercises,
      durationMinutes: (_elapsedSeconds / 60).round(),
      totalVolumeKg: totalVolume,
      endTime: DateTime.now(),
      isCompleted: true,
    );

    ref.read(sessionsProvider.notifier).addSession(session);
    final profile = ref.read(profileProvider);
    ref
        .read(profileProvider.notifier)
        .update(
          profile.copyWith(
            totalWorkouts: profile.totalWorkouts + 1,
            lastWorkoutDate: DateTime.now(),
            currentStreak: profile.currentStreak + 1,
          ),
        );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('🎉 Workout Complete!', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.emoji_events,
              size: 64,
              color: AppTheme.warningYellow,
            ),
            const SizedBox(height: 16),
            Text(
              'Duration: ${session.durationMinutes} min',
              style: const TextStyle(fontSize: 16),
            ),
            Text(
              'Volume: ${totalVolume.toInt()} kg',
              style: const TextStyle(fontSize: 16),
            ),
            Text(
              'Exercises: ${_exercises.length}',
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.go('/home');
              },
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final workouts = ref.watch(workoutsProvider);
    final workout = workouts.firstWhere(
      (w) => w.id == widget.workoutId,
      orElse: () => workouts.first,
    );

    if (_exercises.isEmpty || _workoutName.isEmpty) {
      _exercises = workout.exercises
          .map(
            (e) => e.copyWith(
              sets: e.sets.map((s) => s.copyWith(isCompleted: false)).toList(),
            ),
          )
          .toList();
      _workoutName = workout.name;
    }

    final currentEx = _exercises[_currentExIdx];
    final currentSet = currentEx.sets[_currentSetIdx];
    final key = '$_currentExIdx-$_currentSetIdx';

    _weightControllers.putIfAbsent(
      key,
      () => TextEditingController(
        text: currentSet.weight > 0 ? currentSet.weight.toString() : '',
      ),
    );
    _repsControllers.putIfAbsent(
      key,
      () => TextEditingController(
        text: currentSet.reps > 0 ? currentSet.reps.toString() : '',
      ),
    );

    final completedSets = _exercises.fold(
      0,
      (sum, e) => sum + e.sets.where((s) => s.isCompleted).length,
    );
    final totalSets = _exercises.fold(0, (sum, e) => sum + e.sets.length);
    final progress = totalSets > 0 ? completedSets / totalSets : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(_workoutName),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('End Workout?'),
                content: const Text('Your progress will be lost.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Continue'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      context.pop();
                    },
                    child: const Text(
                      'End',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                _formatTime(_elapsedSeconds),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: AppTheme.primaryDark,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: progress,
            backgroundColor: AppTheme.primaryDark.withValues(alpha: 0.15),
            valueColor: const AlwaysStoppedAnimation(AppTheme.primaryDark),
            minHeight: 4,
          ),
          if (_isResting)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24),
              color: AppTheme.accentCyan.withValues(alpha: 0.1),
              child: Column(
                children: [
                  const Text(
                    'REST',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.accentCyan,
                    ),
                  ),
                  Text(
                    _formatTime(_restSeconds),
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.accentCyan,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      _restTimer?.cancel();
                      setState(() => _isResting = false);
                    },
                    child: const Text(
                      'Skip Rest',
                      style: TextStyle(color: AppTheme.accentCyan),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Exercise ${_currentExIdx + 1} of ${_exercises.length}',
                  style: TextStyle(color: Colors.grey[500], fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  currentEx.exerciseName,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  currentEx.muscleGroup,
                  style: TextStyle(color: AppTheme.primaryDark, fontSize: 14),
                ),
                const SizedBox(height: 20),
                ...List.generate(currentEx.sets.length, (i) {
                  final set = currentEx.sets[i];
                  final setKey = '$_currentExIdx-$i';
                  final isActive = i == _currentSetIdx;
                  _weightControllers.putIfAbsent(
                    setKey,
                    () => TextEditingController(
                      text: set.weight > 0 ? set.weight.toString() : '',
                    ),
                  );
                  _repsControllers.putIfAbsent(
                    setKey,
                    () => TextEditingController(
                      text: set.reps > 0 ? set.reps.toString() : '',
                    ),
                  );
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: set.isCompleted
                          ? AppTheme.successGreen.withValues(alpha: 0.1)
                          : isActive
                          ? AppTheme.primaryDark.withValues(alpha: 0.08)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isActive
                            ? AppTheme.primaryDark.withValues(alpha: 0.3)
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: set.isCompleted
                                ? AppTheme.successGreen
                                : AppTheme.primaryDark.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: set.isCompleted
                                ? const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 18,
                                  )
                                : Text(
                                    '${i + 1}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Row(
                            children: [
                              SizedBox(
                                width: 80,
                                child: TextField(
                                  controller: _weightControllers[setKey],
                                  enabled: isActive && !set.isCompleted,
                                  keyboardType: TextInputType.number,
                                  style: const TextStyle(fontSize: 14),
                                  decoration: const InputDecoration(
                                    labelText: 'kg',
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    isDense: true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              SizedBox(
                                width: 60,
                                child: TextField(
                                  controller: _repsControllers[setKey],
                                  enabled: isActive && !set.isCompleted,
                                  keyboardType: TextInputType.number,
                                  style: const TextStyle(fontSize: 14),
                                  decoration: const InputDecoration(
                                    labelText: 'reps',
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    isDense: true,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isActive && !set.isCompleted)
                          IconButton(
                            icon: const Icon(
                              Icons.check_circle,
                              color: AppTheme.primaryDark,
                              size: 28,
                            ),
                            onPressed: _completeSet,
                          ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _finishWorkout,
                icon: const Icon(Icons.flag),
                label: const Text('Finish Workout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.successGreen,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
