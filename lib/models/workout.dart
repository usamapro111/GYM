import 'package:uuid/uuid.dart';
import 'exercise.dart';

const _uuid = Uuid();

class Workout {
  final String id;
  final String name;
  final String description;
  final String split;
  final String difficulty;
  final List<WorkoutExercise> exercises;
  final bool isPrebuilt;
  final DateTime createdAt;

  Workout({
    String? id,
    required this.name,
    this.description = '',
    this.split = 'Custom',
    this.difficulty = 'Intermediate',
    List<WorkoutExercise>? exercises,
    this.isPrebuilt = false,
    DateTime? createdAt,
  }) : id = id ?? _uuid.v4(),
       exercises = exercises ?? [],
       createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'split': split,
    'difficulty': difficulty,
    'exercises': exercises.map((e) => e.toJson()).toList(),
    'isPrebuilt': isPrebuilt,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Workout.fromJson(Map<String, dynamic> json) => Workout(
    id: json['id'] as String,
    name: json['name'] as String,
    description: json['description'] as String? ?? '',
    split: json['split'] as String? ?? 'Custom',
    difficulty: json['difficulty'] as String? ?? 'Intermediate',
    exercises:
        (json['exercises'] as List?)
            ?.map((e) => WorkoutExercise.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [],
    isPrebuilt: json['isPrebuilt'] as bool? ?? false,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  Workout copyWith({
    String? name,
    String? description,
    String? split,
    String? difficulty,
    List<WorkoutExercise>? exercises,
    bool? isPrebuilt,
  }) => Workout(
    id: id,
    name: name ?? this.name,
    description: description ?? this.description,
    split: split ?? this.split,
    difficulty: difficulty ?? this.difficulty,
    exercises: exercises ?? this.exercises,
    isPrebuilt: isPrebuilt ?? this.isPrebuilt,
    createdAt: createdAt,
  );

  int get totalSets => exercises.fold(0, (sum, e) => sum + e.sets.length);
  List<String> get targetMuscles =>
      exercises.map((e) => e.muscleGroup).toSet().toList();
}

class WorkoutSession {
  final String id;
  final String workoutId;
  final String workoutName;
  final List<WorkoutExercise> exercises;
  final DateTime startTime;
  final DateTime? endTime;
  final int durationMinutes;
  final double totalVolumeKg;
  final bool isCompleted;

  WorkoutSession({
    String? id,
    required this.workoutId,
    required this.workoutName,
    List<WorkoutExercise>? exercises,
    DateTime? startTime,
    this.endTime,
    this.durationMinutes = 0,
    this.totalVolumeKg = 0,
    this.isCompleted = false,
  }) : id = id ?? _uuid.v4(),
       exercises = exercises ?? [],
       startTime = startTime ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'workoutId': workoutId,
    'workoutName': workoutName,
    'exercises': exercises.map((e) => e.toJson()).toList(),
    'startTime': startTime.toIso8601String(),
    'endTime': endTime?.toIso8601String(),
    'durationMinutes': durationMinutes,
    'totalVolumeKg': totalVolumeKg,
    'isCompleted': isCompleted,
  };

  factory WorkoutSession.fromJson(Map<String, dynamic> json) => WorkoutSession(
    id: json['id'] as String,
    workoutId: json['workoutId'] as String,
    workoutName: json['workoutName'] as String,
    exercises:
        (json['exercises'] as List?)
            ?.map((e) => WorkoutExercise.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [],
    startTime: DateTime.parse(json['startTime'] as String),
    endTime: json['endTime'] != null
        ? DateTime.parse(json['endTime'] as String)
        : null,
    durationMinutes: json['durationMinutes'] as int? ?? 0,
    totalVolumeKg: (json['totalVolumeKg'] as num?)?.toDouble() ?? 0,
    isCompleted: json['isCompleted'] as bool? ?? false,
  );

  WorkoutSession copyWith({
    List<WorkoutExercise>? exercises,
    DateTime? endTime,
    int? durationMinutes,
    double? totalVolumeKg,
    bool? isCompleted,
  }) => WorkoutSession(
    id: id,
    workoutId: workoutId,
    workoutName: workoutName,
    exercises: exercises ?? this.exercises,
    startTime: startTime,
    endTime: endTime ?? this.endTime,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    totalVolumeKg: totalVolumeKg ?? this.totalVolumeKg,
    isCompleted: isCompleted ?? this.isCompleted,
  );
}
