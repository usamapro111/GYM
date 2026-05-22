class AppConstants {
  static const String appName = 'GymPro AI';
  static const String appTagline = 'Smart Gym Companion';

  // Hive box names
  static const String exercisesBox = 'exercises';
  static const String workoutsBox = 'workouts';
  static const String sessionsBox = 'sessions';
  static const String bodyMetricsBox = 'body_metrics';
  static const String foodEntriesBox = 'food_entries';
  static const String profileBox = 'profile';
  static const String chatMessagesBox = 'chat_messages';
  static const String settingsBox = 'settings';

  // Gemini API
  static const String geminiApiKey = 'AIzaSyB2DzyNpz_DA_LgXiABHBx_3Ci8q1H8qPI';
  static const String geminiModel = 'gemini-2.0-flash';

  // Muscle Groups
  static const List<String> muscleGroups = [
    'Chest',
    'Back',
    'Shoulders',
    'Biceps',
    'Triceps',
    'Forearms',
    'Core',
    'Quads',
    'Hamstrings',
    'Glutes',
    'Calves',
    'Full Body',
    'Cardio',
  ];

  // Equipment Types
  static const List<String> equipmentTypes = [
    'Barbell',
    'Dumbbell',
    'Cable',
    'Machine',
    'Bodyweight',
    'Kettlebell',
    'Resistance Band',
    'EZ Bar',
    'Smith Machine',
    'Pull-up Bar',
    'Bench',
    'None',
  ];

  // Difficulty Levels
  static const List<String> difficultyLevels = [
    'Beginner',
    'Intermediate',
    'Advanced',
  ];

  // Workout Splits
  static const List<String> workoutSplits = [
    'Push/Pull/Legs',
    'Bro Split',
    'Upper/Lower',
    'Full Body',
    'Push/Pull',
    'Arnold Split',
  ];

  // Icons for muscle groups
  static const Map<String, String> muscleGroupEmojis = {
    'Chest': '🫁',
    'Back': '🔙',
    'Shoulders': '💪',
    'Biceps': '💪',
    'Triceps': '💪',
    'Forearms': '🤲',
    'Core': '🎯',
    'Quads': '🦵',
    'Hamstrings': '🦵',
    'Glutes': '🍑',
    'Calves': '🦶',
    'Full Body': '🏋️',
    'Cardio': '❤️',
  };
}
