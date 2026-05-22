import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class BodyMetrics {
  final String id;
  final DateTime date;
  final double? weight;
  final double? bodyFat;
  final double? bmi;
  final double? chest;
  final double? arms;
  final double? waist;
  final double? thighs;
  final String notes;

  BodyMetrics({
    String? id,
    DateTime? date,
    this.weight,
    this.bodyFat,
    this.bmi,
    this.chest,
    this.arms,
    this.waist,
    this.thighs,
    this.notes = '',
  }) : id = id ?? _uuid.v4(),
       date = date ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'weight': weight,
    'bodyFat': bodyFat,
    'bmi': bmi,
    'chest': chest,
    'arms': arms,
    'waist': waist,
    'thighs': thighs,
    'notes': notes,
  };

  factory BodyMetrics.fromJson(Map<String, dynamic> json) => BodyMetrics(
    id: json['id'] as String,
    date: DateTime.parse(json['date'] as String),
    weight: (json['weight'] as num?)?.toDouble(),
    bodyFat: (json['bodyFat'] as num?)?.toDouble(),
    bmi: (json['bmi'] as num?)?.toDouble(),
    chest: (json['chest'] as num?)?.toDouble(),
    arms: (json['arms'] as num?)?.toDouble(),
    waist: (json['waist'] as num?)?.toDouble(),
    thighs: (json['thighs'] as num?)?.toDouble(),
    notes: json['notes'] as String? ?? '',
  );
}

class FoodEntry {
  final String id;
  final String name;
  final double calories;
  final double protein;
  final double carbs;
  final double fats;
  final DateTime date;
  final String mealType;

  FoodEntry({
    String? id,
    required this.name,
    required this.calories,
    this.protein = 0,
    this.carbs = 0,
    this.fats = 0,
    DateTime? date,
    this.mealType = 'Snack',
  }) : id = id ?? _uuid.v4(),
       date = date ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'calories': calories,
    'protein': protein,
    'carbs': carbs,
    'fats': fats,
    'date': date.toIso8601String(),
    'mealType': mealType,
  };

  factory FoodEntry.fromJson(Map<String, dynamic> json) => FoodEntry(
    id: json['id'] as String,
    name: json['name'] as String,
    calories: (json['calories'] as num).toDouble(),
    protein: (json['protein'] as num?)?.toDouble() ?? 0,
    carbs: (json['carbs'] as num?)?.toDouble() ?? 0,
    fats: (json['fats'] as num?)?.toDouble() ?? 0,
    date: DateTime.parse(json['date'] as String),
    mealType: json['mealType'] as String? ?? 'Snack',
  );
}

class WaterIntake {
  final String id;
  final DateTime date;
  final double amountMl;

  WaterIntake({String? id, DateTime? date, required this.amountMl})
    : id = id ?? _uuid.v4(),
      date = date ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'amountMl': amountMl,
  };

  factory WaterIntake.fromJson(Map<String, dynamic> json) => WaterIntake(
    id: json['id'] as String,
    date: DateTime.parse(json['date'] as String),
    amountMl: (json['amountMl'] as num).toDouble(),
  );
}

class UserProfile {
  final String name;
  final double? height;
  final double? weight;
  final int? age;
  final String goal;
  final String experienceLevel;
  final String preferredUnit;
  final int dailyCalorieGoal;
  final double dailyProteinGoal;
  final double dailyCarbsGoal;
  final double dailyFatsGoal;
  final double dailyWaterGoalMl;
  final int currentStreak;
  final DateTime? lastWorkoutDate;
  final int totalWorkouts;

  UserProfile({
    this.name = 'Athlete',
    this.height,
    this.weight,
    this.age,
    this.goal = 'Muscle Gain',
    this.experienceLevel = 'Intermediate',
    this.preferredUnit = 'kg',
    this.dailyCalorieGoal = 2500,
    this.dailyProteinGoal = 150,
    this.dailyCarbsGoal = 300,
    this.dailyFatsGoal = 80,
    this.dailyWaterGoalMl = 3000,
    this.currentStreak = 0,
    this.lastWorkoutDate,
    this.totalWorkouts = 0,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'height': height,
    'weight': weight,
    'age': age,
    'goal': goal,
    'experienceLevel': experienceLevel,
    'preferredUnit': preferredUnit,
    'dailyCalorieGoal': dailyCalorieGoal,
    'dailyProteinGoal': dailyProteinGoal,
    'dailyCarbsGoal': dailyCarbsGoal,
    'dailyFatsGoal': dailyFatsGoal,
    'dailyWaterGoalMl': dailyWaterGoalMl,
    'currentStreak': currentStreak,
    'lastWorkoutDate': lastWorkoutDate?.toIso8601String(),
    'totalWorkouts': totalWorkouts,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    name: json['name'] as String? ?? 'Athlete',
    height: (json['height'] as num?)?.toDouble(),
    weight: (json['weight'] as num?)?.toDouble(),
    age: json['age'] as int?,
    goal: json['goal'] as String? ?? 'Muscle Gain',
    experienceLevel: json['experienceLevel'] as String? ?? 'Intermediate',
    preferredUnit: json['preferredUnit'] as String? ?? 'kg',
    dailyCalorieGoal: json['dailyCalorieGoal'] as int? ?? 2500,
    dailyProteinGoal: (json['dailyProteinGoal'] as num?)?.toDouble() ?? 150,
    dailyCarbsGoal: (json['dailyCarbsGoal'] as num?)?.toDouble() ?? 300,
    dailyFatsGoal: (json['dailyFatsGoal'] as num?)?.toDouble() ?? 80,
    dailyWaterGoalMl: (json['dailyWaterGoalMl'] as num?)?.toDouble() ?? 3000,
    currentStreak: json['currentStreak'] as int? ?? 0,
    lastWorkoutDate: json['lastWorkoutDate'] != null
        ? DateTime.parse(json['lastWorkoutDate'] as String)
        : null,
    totalWorkouts: json['totalWorkouts'] as int? ?? 0,
  );

  UserProfile copyWith({
    String? name,
    double? height,
    double? weight,
    int? age,
    String? goal,
    String? experienceLevel,
    String? preferredUnit,
    int? dailyCalorieGoal,
    double? dailyProteinGoal,
    double? dailyCarbsGoal,
    double? dailyFatsGoal,
    double? dailyWaterGoalMl,
    int? currentStreak,
    DateTime? lastWorkoutDate,
    int? totalWorkouts,
  }) => UserProfile(
    name: name ?? this.name,
    height: height ?? this.height,
    weight: weight ?? this.weight,
    age: age ?? this.age,
    goal: goal ?? this.goal,
    experienceLevel: experienceLevel ?? this.experienceLevel,
    preferredUnit: preferredUnit ?? this.preferredUnit,
    dailyCalorieGoal: dailyCalorieGoal ?? this.dailyCalorieGoal,
    dailyProteinGoal: dailyProteinGoal ?? this.dailyProteinGoal,
    dailyCarbsGoal: dailyCarbsGoal ?? this.dailyCarbsGoal,
    dailyFatsGoal: dailyFatsGoal ?? this.dailyFatsGoal,
    dailyWaterGoalMl: dailyWaterGoalMl ?? this.dailyWaterGoalMl,
    currentStreak: currentStreak ?? this.currentStreak,
    lastWorkoutDate: lastWorkoutDate ?? this.lastWorkoutDate,
    totalWorkouts: totalWorkouts ?? this.totalWorkouts,
  );
}

class ChatMessage {
  final String id;
  final String content;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    String? id,
    required this.content,
    required this.isUser,
    DateTime? timestamp,
  }) : id = id ?? _uuid.v4(),
       timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'content': content,
    'isUser': isUser,
    'timestamp': timestamp.toIso8601String(),
  };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    id: json['id'] as String,
    content: json['content'] as String,
    isUser: json['isUser'] as bool,
    timestamp: DateTime.parse(json['timestamp'] as String),
  );
}
