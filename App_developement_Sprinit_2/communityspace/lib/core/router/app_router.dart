import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/models.dart';
import '../../providers/providers.dart';
import '../../ui/screens/screens.dart';

GoRouter createAppRouter({
  required AuthProvider authProvider,
  required GlobalKey<NavigatorState> navigatorKey,
}) {
  return GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: '/splash',
    refreshListenable: authProvider,
    redirect: (context, state) {
      final loc = state.matchedLocation;

      final isLoggedIn = authProvider.currentUser != null;
      final isAuthRoute = loc.startsWith('/auth');
      if (!isLoggedIn && !isAuthRoute) return '/auth/login';

      if (loc == '/admin') {
        final isAdmin = authProvider.currentUser?.role == UserRole.admin;
        if (!isAdmin) return '/home';
      }
      if (loc.startsWith('/admin/')) {
        final isAdmin = authProvider.currentUser?.role == UserRole.admin;
        if (!isAdmin) return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/auth/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/register',
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (_, __) => const HomeScreen(),
      ),
      GoRoute(
        path: '/space/:id',
        builder: (context, state) =>
            SpaceDetailScreen(spaceId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/booking/:id',
        builder: (context, state) =>
            BookingScreen(spaceId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/my-bookings',
        builder: (_, __) => const MyBookingsScreen(),
      ),
      GoRoute(
        path: '/checkin/:id',
        builder: (context, state) =>
            CheckinScreen(spaceId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/admin',
        builder: (_, __) => const AdminDashboard(),
      ),
      GoRoute(
        path: '/admin/spaces',
        builder: (_, __) => const ManageSpacesScreen(),
      ),
      GoRoute(
        path: '/admin/spaces/add',
        builder: (_, __) => const AddEditSpaceScreen(spaceId: null),
      ),
      GoRoute(
        path: '/admin/spaces/:spaceId',
        builder: (context, state) => AddEditSpaceScreen(
          spaceId: state.pathParameters['spaceId'],
        ),
      ),
    ],
  );
}

