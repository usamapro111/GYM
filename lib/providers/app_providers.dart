import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/database_service.dart';
import '../core/services/ai_service.dart';
import '../core/data/exercise_data.dart';
import '../core/data/workout_data.dart';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../models/user_data.dart';

// ──── Services ────
final databaseServiceProvider = Provider<DatabaseService>(
  (ref) => DatabaseService(),
);
final aiServiceProvider = Provider<AiService>((ref) => AiService());

// ──── Theme ────
final isDarkModeProvider = NotifierProvider<DarkModeNotifier, bool>(
  DarkModeNotifier.new,
);

class DarkModeNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(databaseServiceProvider).isDarkMode();

  void toggle() {
    state = !state;
    ref.read(databaseServiceProvider).setDarkMode(state);
  }
}

// ──── Exercises ────
final exercisesProvider = NotifierProvider<ExercisesNotifier, List<Exercise>>(
  ExercisesNotifier.new,
);

class ExercisesNotifier extends Notifier<List<Exercise>> {
  @override
  List<Exercise> build() {
    final db = ref.watch(databaseServiceProvider);
    var exercises = db.getAllExercises();
    if (exercises.isEmpty) {
      exercises = ExerciseData.getAllExercises();
      db.saveAllExercises(exercises);
    }
    return exercises;
  }

  void addExercise(Exercise exercise) {
    ref.read(databaseServiceProvider).saveExercise(exercise);
    state = [...state, exercise];
  }

  void deleteExercise(String id) {
    ref.read(databaseServiceProvider).deleteExercise(id);
    state = state.where((e) => e.id != id).toList();
  }
}

// ──── Exercise Filters ────
final exerciseSearchProvider = NotifierProvider<ExerciseSearchNotifier, String>(
  ExerciseSearchNotifier.new,
);

class ExerciseSearchNotifier extends Notifier<String> {
  @override
  String build() => '';
  void set(String val) => state = val;
}

final exerciseMuscleFilterProvider =
    NotifierProvider<ExerciseMuscleFilterNotifier, String?>(
      ExerciseMuscleFilterNotifier.new,
    );

class ExerciseMuscleFilterNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? val) => state = val;
}

final exerciseEquipmentFilterProvider =
    NotifierProvider<ExerciseEquipmentFilterNotifier, String?>(
      ExerciseEquipmentFilterNotifier.new,
    );

class ExerciseEquipmentFilterNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? val) => state = val;
}

final exerciseDifficultyFilterProvider =
    NotifierProvider<ExerciseDifficultyFilterNotifier, String?>(
      ExerciseDifficultyFilterNotifier.new,
    );

class ExerciseDifficultyFilterNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? val) => state = val;
}

final filteredExercisesProvider = Provider<List<Exercise>>((ref) {
  final exercises = ref.watch(exercisesProvider);
  final search = ref.watch(exerciseSearchProvider).toLowerCase();
  final muscle = ref.watch(exerciseMuscleFilterProvider);
  final equipment = ref.watch(exerciseEquipmentFilterProvider);
  final difficulty = ref.watch(exerciseDifficultyFilterProvider);

  return exercises.where((e) {
    if (search.isNotEmpty && !e.name.toLowerCase().contains(search)) {
      return false;
    }
    if (muscle != null && e.muscleGroup != muscle) return false;
    if (equipment != null && e.equipment != equipment) return false;
    if (difficulty != null && e.difficulty != difficulty) return false;
    return true;
  }).toList();
});

// ──── Workouts ────
final workoutsProvider = NotifierProvider<WorkoutsNotifier, List<Workout>>(
  WorkoutsNotifier.new,
);

class WorkoutsNotifier extends Notifier<List<Workout>> {
  @override
  List<Workout> build() {
    final db = ref.watch(databaseServiceProvider);
    var workouts = db.getAllWorkouts();
    if (!db.isWorkoutsSeeded) {
      final prebuilt = WorkoutData.getPrebuiltWorkouts();
      for (final w in prebuilt) {
        db.saveWorkout(w);
      }
      workouts = [...workouts, ...prebuilt];
    }
    return workouts;
  }

  void addWorkout(Workout workout) {
    ref.read(databaseServiceProvider).saveWorkout(workout);
    state = [...state, workout];
  }

  void updateWorkout(Workout workout) {
    ref.read(databaseServiceProvider).saveWorkout(workout);
    state = state.map((w) => w.id == workout.id ? workout : w).toList();
  }

  void deleteWorkout(String id) {
    ref.read(databaseServiceProvider).deleteWorkout(id);
    state = state.where((w) => w.id != id).toList();
  }
}

// ──── Workout Sessions ────
final sessionsProvider =
    NotifierProvider<SessionsNotifier, List<WorkoutSession>>(
      SessionsNotifier.new,
    );

class SessionsNotifier extends Notifier<List<WorkoutSession>> {
  @override
  List<WorkoutSession> build() =>
      ref.watch(databaseServiceProvider).getAllSessions();

  void addSession(WorkoutSession session) {
    ref.read(databaseServiceProvider).saveSession(session);
    state = [session, ...state];
  }

  void updateSession(WorkoutSession session) {
    ref.read(databaseServiceProvider).saveSession(session);
    state = state.map((s) => s.id == session.id ? session : s).toList();
  }
}

// ──── Body Metrics ────
final bodyMetricsProvider =
    NotifierProvider<BodyMetricsNotifier, List<BodyMetrics>>(
      BodyMetricsNotifier.new,
    );

class BodyMetricsNotifier extends Notifier<List<BodyMetrics>> {
  @override
  List<BodyMetrics> build() =>
      ref.watch(databaseServiceProvider).getAllBodyMetrics();

  void add(BodyMetrics metrics) {
    ref.read(databaseServiceProvider).saveBodyMetrics(metrics);
    state = [metrics, ...state];
  }

  void delete(String id) {
    ref.read(databaseServiceProvider).deleteBodyMetrics(id);
    state = state.where((m) => m.id != id).toList();
  }
}

// ──── Food Entries ────
final selectedDateProvider = NotifierProvider<SelectedDateNotifier, DateTime>(
  SelectedDateNotifier.new,
);

class SelectedDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => DateTime.now();
  void set(DateTime val) => state = val;
}

final foodEntriesProvider =
    NotifierProvider<FoodEntriesNotifier, List<FoodEntry>>(
      FoodEntriesNotifier.new,
    );

class FoodEntriesNotifier extends Notifier<List<FoodEntry>> {
  @override
  List<FoodEntry> build() =>
      ref.watch(databaseServiceProvider).getAllFoodEntries();

  void add(FoodEntry entry) {
    ref.read(databaseServiceProvider).saveFoodEntry(entry);
    state = [entry, ...state];
  }

  void delete(String id) {
    ref.read(databaseServiceProvider).deleteFoodEntry(id);
    state = state.where((e) => e.id != id).toList();
  }

  List<FoodEntry> forDate(DateTime date) {
    return state
        .where(
          (e) =>
              e.date.year == date.year &&
              e.date.month == date.month &&
              e.date.day == date.day,
        )
        .toList();
  }
}

// ──── Water Intake ────
final waterIntakeProvider = NotifierProvider<WaterIntakeNotifier, double>(
  WaterIntakeNotifier.new,
);

class WaterIntakeNotifier extends Notifier<double> {
  @override
  double build() =>
      ref.watch(databaseServiceProvider).getWaterIntakeForDate(DateTime.now());

  void add(double ml) {
    ref.read(databaseServiceProvider).addWaterIntake(WaterIntake(amountMl: ml));
    state = state + ml;
  }
}

// ──── User Profile ────
final profileProvider = NotifierProvider<ProfileNotifier, UserProfile>(
  ProfileNotifier.new,
);

class ProfileNotifier extends Notifier<UserProfile> {
  @override
  UserProfile build() => ref.watch(databaseServiceProvider).getProfile();

  void update(UserProfile profile) {
    ref.read(databaseServiceProvider).saveProfile(profile);
    state = profile;
  }
}

// ──── Chat Messages ────
final chatMessagesProvider =
    NotifierProvider<ChatMessagesNotifier, List<ChatMessage>>(
      ChatMessagesNotifier.new,
    );

class ChatMessagesNotifier extends Notifier<List<ChatMessage>> {
  @override
  List<ChatMessage> build() =>
      ref.watch(databaseServiceProvider).getChatMessages();

  void add(ChatMessage message) {
    ref.read(databaseServiceProvider).saveChatMessage(message);
    state = [...state, message];
  }

  void clear() {
    ref.read(databaseServiceProvider).clearChat();
    state = [];
  }
}

// ──── AI Loading State ────
final aiLoadingProvider = NotifierProvider<AiLoadingNotifier, bool>(
  AiLoadingNotifier.new,
);

class AiLoadingNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool val) => state = val;
}
