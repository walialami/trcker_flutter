import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tracker_flutter/application/notifiers/auth_notifier.dart';
import 'package:tracker_flutter/presentation/screens/add_fuel_screen.dart';
import 'package:tracker_flutter/presentation/screens/add_maintenance_screen.dart';
import 'package:tracker_flutter/presentation/screens/add_vehicle_screen.dart';
import 'package:tracker_flutter/presentation/screens/dashboard_screen.dart';
import 'package:tracker_flutter/presentation/screens/login_screen.dart';
import 'package:tracker_flutter/presentation/screens/register_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final loggedIn = authState.value != null;
      final loggingIn = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';

      if (!loggedIn && !loggingIn) return '/login';
      if (loggedIn && loggingIn) return '/';

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const DashboardScreen(),
        routes: [
          GoRoute(
            path: 'add-vehicle',
            builder: (context, state) => const AddVehicleScreen(),
          ),
          GoRoute(
            path: 'add-fuel',
            builder: (context, state) => const AddFuelScreen(),
          ),
          GoRoute(
            path: 'add-maintenance',
            builder: (context, state) => const AddMaintenanceScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
    ],
  );
});
