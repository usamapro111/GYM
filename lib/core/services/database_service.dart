import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../constants/app_constants.dart';
import '../../models/exercise.dart';
import '../../models/workout.dart';
import '../../models/user_data.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._();
  factory DatabaseService() => _instance;
  DatabaseService._();

  late Box<String> _exercisesBox;
  late Box<String> _workoutsBox;
  late Box<String> _sessionsBox;
  late Box<String> _bodyMetricsBox;
  late Box<String> _foodEntriesBox;
  late Box<String> _profileBox;
  late Box<String> _chatMessagesBox;
  late Box<String> _settingsBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _exercisesBox = await Hive.openBox<String>(AppConstants.exercisesBox);
    _workoutsBox = await Hive.openBox<String>(AppConstants.workoutsBox);
    _sessionsBox = await Hive.openBox<String>(AppConstants.sessionsBox);
    _bodyMetricsBox = await Hive.openBox<String>(AppConstants.bodyMetricsBox);
    _foodEntriesBox = await Hive.openBox<String>(AppConstants.foodEntriesBox);
    _profileBox = await Hive.openBox<String>(AppConstants.profileBox);
    _chatMessagesBox = await Hive.openBox<String>(AppConstants.chatMessagesBox);
    _settingsBox = await Hive.openBox<String>(AppConstants.settingsBox);
  }

  // ──── EXERCISES ────
  List<Exercise> getAllExercises() {
    return _exercisesBox.values
        .map(
          (json) => Exercise.fromJson(jsonDecode(json) as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> saveExercise(Exercise exercise) async {
    await _exercisesBox.put(exercise.id, jsonEncode(exercise.toJson()));
  }

  Future<void> saveAllExercises(List<Exercise> exercises) async {
    final Map<String, String> entries = {
      for (final e in exercises) e.id: jsonEncode(e.toJson()),
    };
    await _exercisesBox.putAll(entries);
  }

  Future<void> deleteExercise(String id) async => _exercisesBox.delete(id);

  // ──── WORKOUTS ────
  List<Workout> getAllWorkouts() {
    return _workoutsBox.values
        .map(
          (json) => Workout.fromJson(jsonDecode(json) as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> saveWorkout(Workout workout) async {
    await _workoutsBox.put(workout.id, jsonEncode(workout.toJson()));
  }

  Future<void> deleteWorkout(String id) async => _workoutsBox.delete(id);

  // ──── SESSIONS ────
  List<WorkoutSession> getAllSessions() {
    return _sessionsBox.values
        .map(
          (json) =>
              WorkoutSession.fromJson(jsonDecode(json) as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> saveSession(WorkoutSession session) async {
    await _sessionsBox.put(session.id, jsonEncode(session.toJson()));
  }

  Future<void> deleteSession(String id) async => _sessionsBox.delete(id);

  // ──── BODY METRICS ────
  List<BodyMetrics> getAllBodyMetrics() {
    return _bodyMetricsBox.values
        .map(
          (json) =>
              BodyMetrics.fromJson(jsonDecode(json) as Map<String, dynamic>),
        )
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> saveBodyMetrics(BodyMetrics metrics) async {
    await _bodyMetricsBox.put(metrics.id, jsonEncode(metrics.toJson()));
  }

  Future<void> deleteBodyMetrics(String id) async => _bodyMetricsBox.delete(id);

  // ──── FOOD ENTRIES ────
  List<FoodEntry> getAllFoodEntries() {
    return _foodEntriesBox.values
        .map(
          (json) =>
              FoodEntry.fromJson(jsonDecode(json) as Map<String, dynamic>),
        )
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  List<FoodEntry> getFoodEntriesForDate(DateTime date) {
    return getAllFoodEntries().where((entry) {
      return entry.date.year == date.year &&
          entry.date.month == date.month &&
          entry.date.day == date.day;
    }).toList();
  }

  Future<void> saveFoodEntry(FoodEntry entry) async {
    await _foodEntriesBox.put(entry.id, jsonEncode(entry.toJson()));
  }

  Future<void> deleteFoodEntry(String id) async => _foodEntriesBox.delete(id);

  // ──── WATER INTAKE ────
  List<WaterIntake> getAllWaterIntakes() {
    final raw = _settingsBox.get('waterIntakes');
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => WaterIntake.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> addWaterIntake(WaterIntake intake) async {
    final all = getAllWaterIntakes();
    all.add(intake);
    await _settingsBox.put(
      'waterIntakes',
      jsonEncode(all.map((e) => e.toJson()).toList()),
    );
  }

  double getWaterIntakeForDate(DateTime date) {
    return getAllWaterIntakes()
        .where(
          (w) =>
              w.date.year == date.year &&
              w.date.month == date.month &&
              w.date.day == date.day,
        )
        .fold(0.0, (sum, w) => sum + w.amountMl);
  }

  // ──── PROFILE ────
  UserProfile getProfile() {
    final raw = _profileBox.get('profile');
    if (raw == null) return UserProfile();
    return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveProfile(UserProfile profile) async {
    await _profileBox.put('profile', jsonEncode(profile.toJson()));
  }

  // ──── CHAT MESSAGES ────
  List<ChatMessage> getChatMessages() {
    return _chatMessagesBox.values
        .map(
          (json) =>
              ChatMessage.fromJson(jsonDecode(json) as Map<String, dynamic>),
        )
        .toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }

  Future<void> saveChatMessage(ChatMessage message) async {
    await _chatMessagesBox.put(message.id, jsonEncode(message.toJson()));
  }

  Future<void> clearChat() async => _chatMessagesBox.clear();

  // ──── SETTINGS ────
  bool isDarkMode() =>
      _settingsBox.get('darkMode', defaultValue: 'true') == 'true';
  Future<void> setDarkMode(bool val) async =>
      _settingsBox.put('darkMode', val.toString());

  String getPreferredUnit() => _settingsBox.get('unit', defaultValue: 'kg')!;
  Future<void> setPreferredUnit(String unit) async =>
      _settingsBox.put('unit', unit);

  // ──── CHECK SEED ────
  bool get isExercisesSeeded => _exercisesBox.isNotEmpty;
  bool get isWorkoutsSeeded => _workoutsBox.values.any((v) {
    final w = Workout.fromJson(jsonDecode(v) as Map<String, dynamic>);
    return w.isPrebuilt;
  });
}
