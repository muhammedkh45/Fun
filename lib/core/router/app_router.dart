import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import '../../pages/home/home_page.dart';
import '../../pages/workout/workout_session_page.dart';
import '../../pages/workout/select_exercise_page.dart';
import '../../pages/workout/exercise_detail_page.dart';
import '../../pages/workout/workout_summary_page.dart';
import '../../pages/history/history_page.dart';
import '../../pages/profile/profile_page.dart';
import '../../widgets/navigation/bottom_nav_bar.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        final path = state.uri.path;
        final hideBottomNav = path.contains('/workout/exercise') ||
            path.contains('/workout/select-exercise') ||
            path.contains('/workout/summary');

        return Scaffold(
          body: child,
          bottomNavigationBar: hideBottomNav ? null : const BottomNavBar(),
        );
      },
      routes: [
        GoRoute(
          path: '/',
          name: 'home',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: HomePage(),
          ),
        ),
        GoRoute(
          path: '/workout',
          name: 'workout',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: WorkoutSessionPage(),
          ),
        ),
        GoRoute(
          path: '/workout/select-exercise',
          name: 'select-exercise',
          pageBuilder: (context, state) => const MaterialPage(
            child: SelectExercisePage(),
          ),
        ),
        GoRoute(
          path: '/workout/exercise/:id',
          name: 'exercise-detail',
          pageBuilder: (context, state) {
            final exerciseId = state.pathParameters['id']!;
            return MaterialPage(
              child: ExerciseDetailPage(exerciseId: exerciseId),
            );
          },
        ),
        GoRoute(
          path: '/workout/summary',
          name: 'workout-summary',
          pageBuilder: (context, state) => const MaterialPage(
            child: WorkoutSummaryPage(),
          ),
        ),
        GoRoute(
          path: '/history',
          name: 'history',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: HistoryPage(),
          ),
        ),
        GoRoute(
          path: '/profile',
          name: 'profile',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: ProfilePage(),
          ),
        ),
      ],
    ),
  ],
);

