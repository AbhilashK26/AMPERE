import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/power_monitoring/presentation/screens/dashboard_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/onboarding/presentation/screens/splash_screen.dart';
import '../features/alerts/presentation/screens/alerts_screen.dart';
import '../features/analytics/presentation/screens/analytics_screen.dart';
import '../features/appliance_detail/presentation/screens/appliance_detail_screen.dart';
import '../shared/widgets/ampere_bottom_nav.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/onboarding',
    routes: [
      // ── Standalone screens (no bottom nav) ────────────────────────────
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/appliance/:id',
        builder: (context, state) => ApplianceDetailScreen(
          applianceId: state.pathParameters['id'] ?? '',
        ),
      ),

      // ── Shell: screens with persistent bottom nav ──────────────────────
      ShellRoute(
        builder: (context, state, child) => AmpereShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/analytics',
            builder: (context, state) => const AnalyticsScreen(),
          ),
          GoRoute(
            path: '/alerts',
            builder: (context, state) => const AlertsScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );
});
