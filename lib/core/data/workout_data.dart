import '../../models/exercise.dart';
import '../../models/workout.dart';

class WorkoutData {
  static List<Workout> getPrebuiltWorkouts() {
    return [
      // ──── PUSH/PULL/LEGS ────
      Workout(
        id: 'ppl_push',
        name: 'PPL - Push Day',
        description: 'Chest, Shoulders, and Triceps',
        split: 'Push/Pull/Legs',
        difficulty: 'Intermediate',
        isPrebuilt: true,
        exercises: [
          WorkoutExercise(
            exerciseId: 'c001',
            exerciseName: 'Barbell Bench Press',
            muscleGroup: 'Chest',
            sets: _sets(4, 8, 80),
            restSeconds: 120,
          ),
          WorkoutExercise(
            exerciseId: 'c002',
            exerciseName: 'Incline Dumbbell Press',
            muscleGroup: 'Chest',
            sets: _sets(3, 10, 30),
            restSeconds: 90,
          ),
          WorkoutExercise(
            exerciseId: 's001',
            exerciseName: 'Overhead Press',
            muscleGroup: 'Shoulders',
            sets: _sets(4, 8, 50),
            restSeconds: 120,
          ),
          WorkoutExercise(
            exerciseId: 's003',
            exerciseName: 'Lateral Raises',
            muscleGroup: 'Shoulders',
            sets: _sets(3, 15, 10),
            restSeconds: 60,
          ),
          WorkoutExercise(
            exerciseId: 'tri001',
            exerciseName: 'Tricep Pushdown',
            muscleGroup: 'Triceps',
            sets: _sets(3, 12, 25),
            restSeconds: 60,
          ),
          WorkoutExercise(
            exerciseId: 'tri002',
            exerciseName: 'Skull Crushers',
            muscleGroup: 'Triceps',
            sets: _sets(3, 10, 25),
            restSeconds: 60,
          ),
        ],
      ),
      Workout(
        id: 'ppl_pull',
        name: 'PPL - Pull Day',
        description: 'Back and Biceps',
        split: 'Push/Pull/Legs',
        difficulty: 'Intermediate',
        isPrebuilt: true,
        exercises: [
          WorkoutExercise(
            exerciseId: 'b001',
            exerciseName: 'Deadlift',
            muscleGroup: 'Back',
            sets: _sets(4, 5, 100),
            restSeconds: 180,
          ),
          WorkoutExercise(
            exerciseId: 'b003',
            exerciseName: 'Barbell Bent-Over Row',
            muscleGroup: 'Back',
            sets: _sets(4, 8, 60),
            restSeconds: 90,
          ),
          WorkoutExercise(
            exerciseId: 'b004',
            exerciseName: 'Lat Pulldown',
            muscleGroup: 'Back',
            sets: _sets(3, 10, 50),
            restSeconds: 90,
          ),
          WorkoutExercise(
            exerciseId: 'b009',
            exerciseName: 'Face Pulls',
            muscleGroup: 'Back',
            sets: _sets(3, 15, 15),
            restSeconds: 60,
          ),
          WorkoutExercise(
            exerciseId: 'bi001',
            exerciseName: 'Barbell Curl',
            muscleGroup: 'Biceps',
            sets: _sets(3, 10, 30),
            restSeconds: 60,
          ),
          WorkoutExercise(
            exerciseId: 'bi003',
            exerciseName: 'Hammer Curl',
            muscleGroup: 'Biceps',
            sets: _sets(3, 12, 14),
            restSeconds: 60,
          ),
        ],
      ),
      Workout(
        id: 'ppl_legs',
        name: 'PPL - Leg Day',
        description: 'Quads, Hamstrings, Glutes, Calves',
        split: 'Push/Pull/Legs',
        difficulty: 'Intermediate',
        isPrebuilt: true,
        exercises: [
          WorkoutExercise(
            exerciseId: 'q001',
            exerciseName: 'Barbell Back Squat',
            muscleGroup: 'Quads',
            sets: _sets(4, 8, 80),
            restSeconds: 180,
          ),
          WorkoutExercise(
            exerciseId: 'h001',
            exerciseName: 'Romanian Deadlift',
            muscleGroup: 'Hamstrings',
            sets: _sets(3, 10, 60),
            restSeconds: 120,
          ),
          WorkoutExercise(
            exerciseId: 'q003',
            exerciseName: 'Leg Press',
            muscleGroup: 'Quads',
            sets: _sets(3, 12, 120),
            restSeconds: 90,
          ),
          WorkoutExercise(
            exerciseId: 'h002',
            exerciseName: 'Lying Leg Curl',
            muscleGroup: 'Hamstrings',
            sets: _sets(3, 12, 30),
            restSeconds: 60,
          ),
          WorkoutExercise(
            exerciseId: 'ca001',
            exerciseName: 'Standing Calf Raise',
            muscleGroup: 'Calves',
            sets: _sets(4, 15, 40),
            restSeconds: 60,
          ),
          WorkoutExercise(
            exerciseId: 'g001',
            exerciseName: 'Hip Thrust',
            muscleGroup: 'Glutes',
            sets: _sets(3, 10, 60),
            restSeconds: 90,
          ),
        ],
      ),
      // ──── UPPER/LOWER ────
      Workout(
        id: 'ul_upper',
        name: 'Upper Body',
        description: 'Complete upper body workout',
        split: 'Upper/Lower',
        difficulty: 'Intermediate',
        isPrebuilt: true,
        exercises: [
          WorkoutExercise(
            exerciseId: 'c001',
            exerciseName: 'Barbell Bench Press',
            muscleGroup: 'Chest',
            sets: _sets(4, 8, 80),
            restSeconds: 120,
          ),
          WorkoutExercise(
            exerciseId: 'b003',
            exerciseName: 'Barbell Bent-Over Row',
            muscleGroup: 'Back',
            sets: _sets(4, 8, 60),
            restSeconds: 120,
          ),
          WorkoutExercise(
            exerciseId: 's002',
            exerciseName: 'Dumbbell Shoulder Press',
            muscleGroup: 'Shoulders',
            sets: _sets(3, 10, 22),
            restSeconds: 90,
          ),
          WorkoutExercise(
            exerciseId: 'b004',
            exerciseName: 'Lat Pulldown',
            muscleGroup: 'Back',
            sets: _sets(3, 10, 50),
            restSeconds: 90,
          ),
          WorkoutExercise(
            exerciseId: 'bi002',
            exerciseName: 'Dumbbell Curl',
            muscleGroup: 'Biceps',
            sets: _sets(3, 12, 14),
            restSeconds: 60,
          ),
          WorkoutExercise(
            exerciseId: 'tri001',
            exerciseName: 'Tricep Pushdown',
            muscleGroup: 'Triceps',
            sets: _sets(3, 12, 25),
            restSeconds: 60,
          ),
        ],
      ),
      Workout(
        id: 'ul_lower',
        name: 'Lower Body',
        description: 'Complete lower body workout',
        split: 'Upper/Lower',
        difficulty: 'Intermediate',
        isPrebuilt: true,
        exercises: [
          WorkoutExercise(
            exerciseId: 'q001',
            exerciseName: 'Barbell Back Squat',
            muscleGroup: 'Quads',
            sets: _sets(4, 8, 80),
            restSeconds: 180,
          ),
          WorkoutExercise(
            exerciseId: 'h001',
            exerciseName: 'Romanian Deadlift',
            muscleGroup: 'Hamstrings',
            sets: _sets(4, 8, 70),
            restSeconds: 120,
          ),
          WorkoutExercise(
            exerciseId: 'q005',
            exerciseName: 'Bulgarian Split Squat',
            muscleGroup: 'Quads',
            sets: _sets(3, 10, 20),
            restSeconds: 90,
          ),
          WorkoutExercise(
            exerciseId: 'g001',
            exerciseName: 'Hip Thrust',
            muscleGroup: 'Glutes',
            sets: _sets(3, 10, 60),
            restSeconds: 90,
          ),
          WorkoutExercise(
            exerciseId: 'q004',
            exerciseName: 'Leg Extension',
            muscleGroup: 'Quads',
            sets: _sets(3, 12, 40),
            restSeconds: 60,
          ),
          WorkoutExercise(
            exerciseId: 'ca001',
            exerciseName: 'Standing Calf Raise',
            muscleGroup: 'Calves',
            sets: _sets(4, 15, 40),
            restSeconds: 60,
          ),
        ],
      ),
      // ──── FULL BODY (Beginner) ────
      Workout(
        id: 'fb_beginner',
        name: 'Full Body Beginner',
        description: 'Perfect for beginners, 3x per week',
        split: 'Full Body',
        difficulty: 'Beginner',
        isPrebuilt: true,
        exercises: [
          WorkoutExercise(
            exerciseId: 'q008',
            exerciseName: 'Goblet Squat',
            muscleGroup: 'Quads',
            sets: _sets(3, 12, 16),
            restSeconds: 90,
          ),
          WorkoutExercise(
            exerciseId: 'c008',
            exerciseName: 'Machine Chest Press',
            muscleGroup: 'Chest',
            sets: _sets(3, 12, 30),
            restSeconds: 90,
          ),
          WorkoutExercise(
            exerciseId: 'b004',
            exerciseName: 'Lat Pulldown',
            muscleGroup: 'Back',
            sets: _sets(3, 12, 40),
            restSeconds: 90,
          ),
          WorkoutExercise(
            exerciseId: 's002',
            exerciseName: 'Dumbbell Shoulder Press',
            muscleGroup: 'Shoulders',
            sets: _sets(3, 12, 10),
            restSeconds: 60,
          ),
          WorkoutExercise(
            exerciseId: 'co001',
            exerciseName: 'Plank',
            muscleGroup: 'Core',
            sets: _timeSets(3, 30),
            restSeconds: 60,
          ),
        ],
      ),
      // ──── BRO SPLIT ────
      Workout(
        id: 'bro_chest',
        name: 'Bro Split - Chest',
        description: 'Chest day',
        split: 'Bro Split',
        difficulty: 'Intermediate',
        isPrebuilt: true,
        exercises: [
          WorkoutExercise(
            exerciseId: 'c001',
            exerciseName: 'Barbell Bench Press',
            muscleGroup: 'Chest',
            sets: _sets(4, 8, 80),
            restSeconds: 120,
          ),
          WorkoutExercise(
            exerciseId: 'c002',
            exerciseName: 'Incline Dumbbell Press',
            muscleGroup: 'Chest',
            sets: _sets(4, 10, 30),
            restSeconds: 90,
          ),
          WorkoutExercise(
            exerciseId: 'c005',
            exerciseName: 'Cable Crossover',
            muscleGroup: 'Chest',
            sets: _sets(3, 12, 15),
            restSeconds: 60,
          ),
          WorkoutExercise(
            exerciseId: 'c004',
            exerciseName: 'Dumbbell Flyes',
            muscleGroup: 'Chest',
            sets: _sets(3, 12, 16),
            restSeconds: 60,
          ),
          WorkoutExercise(
            exerciseId: 'c006',
            exerciseName: 'Push-Ups',
            muscleGroup: 'Chest',
            sets: _sets(3, 15, 0),
            restSeconds: 60,
          ),
        ],
      ),
      Workout(
        id: 'bro_back',
        name: 'Bro Split - Back',
        description: 'Back day',
        split: 'Bro Split',
        difficulty: 'Intermediate',
        isPrebuilt: true,
        exercises: [
          WorkoutExercise(
            exerciseId: 'b001',
            exerciseName: 'Deadlift',
            muscleGroup: 'Back',
            sets: _sets(4, 5, 100),
            restSeconds: 180,
          ),
          WorkoutExercise(
            exerciseId: 'b002',
            exerciseName: 'Pull-Ups',
            muscleGroup: 'Back',
            sets: _sets(4, 8, 0),
            restSeconds: 120,
          ),
          WorkoutExercise(
            exerciseId: 'b005',
            exerciseName: 'Seated Cable Row',
            muscleGroup: 'Back',
            sets: _sets(3, 10, 50),
            restSeconds: 90,
          ),
          WorkoutExercise(
            exerciseId: 'b007',
            exerciseName: 'Dumbbell Single-Arm Row',
            muscleGroup: 'Back',
            sets: _sets(3, 10, 30),
            restSeconds: 60,
          ),
          WorkoutExercise(
            exerciseId: 'b013',
            exerciseName: 'Straight-Arm Pulldown',
            muscleGroup: 'Back',
            sets: _sets(3, 12, 20),
            restSeconds: 60,
          ),
        ],
      ),
    ];
  }

  static List<ExerciseSet> _sets(int count, int reps, double weight) {
    return List.generate(
      count,
      (i) => ExerciseSet(setNumber: i + 1, reps: reps, weight: weight),
    );
  }

  static List<ExerciseSet> _timeSets(int count, int seconds) {
    return List.generate(
      count,
      (i) => ExerciseSet(setNumber: i + 1, reps: seconds, weight: 0),
    );
  }
}
