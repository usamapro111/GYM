import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/home_screen.dart';
import '../../features/workouts/workouts_screen.dart';
import '../../features/workouts/workout_detail_screen.dart';
import '../../features/workouts/create_workout_screen.dart';
import '../../features/workouts/live_workout_screen.dart';
import '../../features/exercises/exercises_screen.dart';
import '../../features/exercises/exercise_detail_screen.dart';
import '../../features/progress/progress_screen.dart';
import '../../features/progress/body_metrics_screen.dart';
import '../../features/progress/nutrition_screen.dart';
import '../../features/ai_coach/ai_coach_screen.dart';
import '../../features/profile/profile_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/home',
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) => ScaffoldWithNavBar(child: child),
      routes: [
        GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
        GoRoute(
          path: '/workouts',
          builder: (context, state) => const WorkoutsScreen(),
          routes: [
            GoRoute(
              path: 'detail/:id',
              parentNavigatorKey: _rootNavigatorKey,
              builder: (context, state) =>
                  WorkoutDetailScreen(workoutId: state.pathParameters['id']!),
            ),
            GoRoute(
              path: 'create',
              parentNavigatorKey: _rootNavigatorKey,
              builder: (context, state) => const CreateWorkoutScreen(),
            ),
            GoRoute(
              path: 'live/:id',
              parentNavigatorKey: _rootNavigatorKey,
              builder: (context, state) =>
                  LiveWorkoutScreen(workoutId: state.pathParameters['id']!),
            ),
          ],
        ),
        GoRoute(
          path: '/progress',
          builder: (context, state) => const ProgressScreen(),
          routes: [
            GoRoute(
              path: 'body',
              parentNavigatorKey: _rootNavigatorKey,
              builder: (context, state) => const BodyMetricsScreen(),
            ),
            GoRoute(
              path: 'nutrition',
              parentNavigatorKey: _rootNavigatorKey,
              builder: (context, state) => const NutritionScreen(),
            ),
          ],
        ),
        GoRoute(
          path: '/ai-coach',
          builder: (context, state) => const AiCoachScreen(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/exercises',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ExercisesScreen(),
      routes: [
        GoRoute(
          path: 'detail/:id',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) =>
              ExerciseDetailScreen(exerciseId: state.pathParameters['id']!),
        ),
      ],
    ),
  ],
);

class ScaffoldWithNavBar extends StatelessWidget {
  final Widget child;
  const ScaffoldWithNavBar({super.key, required this.child});

  static int _getIndex(String location) {
    if (location.startsWith('/home')) return 0;
    if (location.startsWith('/workouts')) return 1;
    if (location.startsWith('/progress')) return 2;
    if (location.startsWith('/ai-coach')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final index = _getIndex(location);
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) {
          switch (i) {
            case 0:
              context.go('/home');
            case 1:
              context.go('/workouts');
            case 2:
              context.go('/progress');
            case 3:
              context.go('/ai-coach');
            case 4:
              context.go('/profile');
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center),
            label: 'Workouts',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart_outlined),
            selectedIcon: Icon(Icons.show_chart),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.smart_toy_outlined),
            selectedIcon: Icon(Icons.smart_toy),
            label: 'AI Coach',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
