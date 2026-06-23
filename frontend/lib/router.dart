import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'providers.dart';
import 'screens/auth_screens.dart';
import 'screens/home_screen.dart';
import 'screens/events_screens.dart';
import 'screens/vendors_screens.dart';
import 'screens/forms_screens.dart';
import 'screens/payments_due_screen.dart';
import 'screens/reports_screen.dart';
import 'test_widgets_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final loggedIn = authState is AuthAuthenticated;
      final loggingIn = state.matchedLocation == '/login' || state.matchedLocation == '/register';
      if (state.matchedLocation == '/test') return null;
      if (!loggedIn && !loggingIn) {
        return '/login';
      }
      if (loggedIn && loggingIn) {
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      
       GoRoute(
         path: '/test',
         builder: (context, state) => TestWidgetsScreen(),
     ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/events',
        builder: (context, state) => const EventsListScreen(),
      ),
      GoRoute(
        path: '/events/:id',
        builder: (context, state) {
          final eventId = state.pathParameters['id']!;
          return EventDetailsScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: '/events/:id/vendors',
        builder: (context, state) {
          final eventId = state.pathParameters['id']!;
          return VendorsListScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: '/events/:id/vendors/add',
        builder: (context, state) {
          final eventId = state.pathParameters['id']!;
          return AddVendorScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: '/vendors/:id',
        builder: (context, state) {
          final vendorId = state.pathParameters['id']!;
          return VendorDetailsScreen(vendorId: vendorId);
        },
      ),
      GoRoute(
        path: '/vendors/:id/record-payment',
        builder: (context, state) {
          final vendorId = state.pathParameters['id']!;
          return RecordPaymentScreen(vendorId: vendorId);
        },
      ),
      GoRoute(
        path: '/payments-due',
        builder: (context, state) => const PaymentsDueScreen(),
      ),
      GoRoute(
        path: '/reports',
        builder: (context, state) => const ReportsScreen(),
      ),
    ],
  );
});
