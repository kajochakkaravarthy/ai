import 'package:go_router/go_router.dart';
import '../screens/screens.dart';
import '../widgets/app_shell.dart';

/// Declarative router matching React Router hierarchy
class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) {
          final isSwitch = state.uri.queryParameters['switch'] == 'true';
          return LoginScreen(initialSwitchMode: isSwitch);
        },
      ),
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(
            currentPath: state.uri.path,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/',
            name: 'dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/risk-map',
            name: 'risk-map',
            builder: (context, state) => const RiskMapScreen(),
          ),
          GoRoute(
            path: '/ai-prediction',
            name: 'ai-prediction',
            builder: (context, state) => const AiPredictionScreen(),
          ),
          GoRoute(
            path: '/alerts',
            name: 'alerts',
            builder: (context, state) => const AlertsScreen(),
          ),
          GoRoute(
            path: '/reports',
            name: 'reports',
            builder: (context, state) => const ReportsScreen(),
          ),
          GoRoute(
            path: '/analytics',
            name: 'analytics',
            builder: (context, state) => const AnalyticsScreen(),
          ),
          GoRoute(
            path: '/about',
            name: 'about',
            builder: (context, state) => const AboutScreen(),
          ),
        ],
      ),
    ],
  );
}
