import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class Exercise {
  final String id;
  final String name;
  final String muscleGroup;
  final String? secondaryMuscle;
  final String equipment;
  final String difficulty;
  final String instructions;
  final String tips;
  final String imageUrl;
  final bool isCustom;

  Exercise({
    String? id,
    required this.name,
    required this.muscleGroup,
    this.secondaryMuscle,
    required this.equipment,
    required this.difficulty,
    this.instructions = '',
    this.tips = '',
    this.imageUrl = '',
    this.isCustom = false,
  }) : id = id ?? _uuid.v4();

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'muscleGroup': muscleGroup,
    'secondaryMuscle': secondaryMuscle,
    'equipment': equipment,
    'difficulty': difficulty,
    'instructions': instructions,
    'tips': tips,
    'imageUrl': imageUrl,
    'isCustom': isCustom,
  };

  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
    id: json['id'] as String,
    name: json['name'] as String,
    muscleGroup: json['muscleGroup'] as String,
    secondaryMuscle: json['secondaryMuscle'] as String?,
    equipment: json['equipment'] as String,
    difficulty: json['difficulty'] as String,
    instructions: json['instructions'] as String? ?? '',
    tips: json['tips'] as String? ?? '',
    imageUrl: json['imageUrl'] as String? ?? '',
    isCustom: json['isCustom'] as bool? ?? false,
  );

  Exercise copyWith({
    String? name,
    String? muscleGroup,
    String? secondaryMuscle,
    String? equipment,
    String? difficulty,
    String? instructions,
    String? tips,
    String? imageUrl,
    bool? isCustom,
  }) => Exercise(
    id: id,
    name: name ?? this.name,
    muscleGroup: muscleGroup ?? this.muscleGroup,
    secondaryMuscle: secondaryMuscle ?? this.secondaryMuscle,
    equipment: equipment ?? this.equipment,
    difficulty: difficulty ?? this.difficulty,
    instructions: instructions ?? this.instructions,
    tips: tips ?? this.tips,
    imageUrl: imageUrl ?? this.imageUrl,
    isCustom: isCustom ?? this.isCustom,
  );
}

class ExerciseSet {
  final int setNumber;
  final double weight;
  final int reps;
  final bool isCompleted;
  final bool isWarmup;

  ExerciseSet({
    required this.setNumber,
    this.weight = 0,
    this.reps = 0,
    this.isCompleted = false,
    this.isWarmup = false,
  });

  Map<String, dynamic> toJson() => {
    'setNumber': setNumber,
    'weight': weight,
    'reps': reps,
    'isCompleted': isCompleted,
    'isWarmup': isWarmup,
  };

  factory ExerciseSet.fromJson(Map<String, dynamic> json) => ExerciseSet(
    setNumber: json['setNumber'] as int,
    weight: (json['weight'] as num).toDouble(),
    reps: json['reps'] as int,
    isCompleted: json['isCompleted'] as bool? ?? false,
    isWarmup: json['isWarmup'] as bool? ?? false,
  );

  ExerciseSet copyWith({
    int? setNumber,
    double? weight,
    int? reps,
    bool? isCompleted,
    bool? isWarmup,
  }) => ExerciseSet(
    setNumber: setNumber ?? this.setNumber,
    weight: weight ?? this.weight,
    reps: reps ?? this.reps,
    isCompleted: isCompleted ?? this.isCompleted,
    isWarmup: isWarmup ?? this.isWarmup,
  );
}

class WorkoutExercise {
  final String exerciseId;
  final String exerciseName;
  final String muscleGroup;
  final List<ExerciseSet> sets;
  final int restSeconds;
  final String notes;

  WorkoutExercise({
    required this.exerciseId,
    required this.exerciseName,
    required this.muscleGroup,
    List<ExerciseSet>? sets,
    this.restSeconds = 90,
    this.notes = '',
  }) : sets =
           sets ??
           [
             ExerciseSet(setNumber: 1),
             ExerciseSet(setNumber: 2),
             ExerciseSet(setNumber: 3),
           ];

  Map<String, dynamic> toJson() => {
    'exerciseId': exerciseId,
    'exerciseName': exerciseName,
    'muscleGroup': muscleGroup,
    'sets': sets.map((s) => s.toJson()).toList(),
    'restSeconds': restSeconds,
    'notes': notes,
  };

  factory WorkoutExercise.fromJson(Map<String, dynamic> json) =>
      WorkoutExercise(
        exerciseId: json['exerciseId'] as String,
        exerciseName: json['exerciseName'] as String,
        muscleGroup: json['muscleGroup'] as String,
        sets: (json['sets'] as List)
            .map((s) => ExerciseSet.fromJson(s as Map<String, dynamic>))
            .toList(),
        restSeconds: json['restSeconds'] as int? ?? 90,
        notes: json['notes'] as String? ?? '',
      );

  WorkoutExercise copyWith({
    String? exerciseId,
    String? exerciseName,
    String? muscleGroup,
    List<ExerciseSet>? sets,
    int? restSeconds,
    String? notes,
  }) => WorkoutExercise(
    exerciseId: exerciseId ?? this.exerciseId,
    exerciseName: exerciseName ?? this.exerciseName,
    muscleGroup: muscleGroup ?? this.muscleGroup,
    sets: sets ?? this.sets,
    restSeconds: restSeconds ?? this.restSeconds,
    notes: notes ?? this.notes,
  );
}
